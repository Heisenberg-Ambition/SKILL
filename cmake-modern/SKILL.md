---
name: cmake-modern
description: >
  For WorkBuddy: Generate or update target-based CMake projects, discover sources by directory
  and extension, and write short build.sh and run.sh scripts. Use for C or C++
  targets, compile_commands.json, or a matching Windows build.ps1.
metadata:
  version: "1.4.0"
  tags: "cmake, cpp, build, run, bash, powershell"
---

# CMake 构建与运行

先看项目的 CMake 下限、目标、源码目录、presets 和 CI. 在已有项目里沿用这些设置. 新建工程时选择所需命令支持的版本. 语言标准由目标或本次任务指定.

## CMakeLists.txt

- 每个目标在自己的源码目录内按扩展名匹配. 多个可执行程序、库、测试或平台实现分开收集. 第三方和构建输出目录放在匹配范围之外. 生成的源文件用生成规则的输出直接关联到目标.
- 使用 `target_sources`, `target_include_directories`, `target_link_libraries` 和目标属性表达依赖. 实现细节用 `PRIVATE`, 消费者需要的依赖用 `PUBLIC` 或 `INTERFACE`. 第三方包优先使用 `find_package` 提供的导入目标.
- 下面是单个 C++ 可执行目标的完整模板. 将 `app` 和 `src` 换成实际目标和目录. C 项目使用 `LANGUAGES C` 和 `*.c`; 混合项目启用两种语言, 分别设置标准. 仅生成库时省去运行入口.
- `CONFIGURE_DEPENDS` 在支持的生成器上会在构建时重新检查匹配结果. 构建脚本也会先重新配置. 维护低于 3.12 的既有项目时去掉该选项, 文件增删后重新配置. [CMake file 文档](https://cmake.org/cmake/help/latest/command/file.html#glob-recurse)

```cmake
cmake_minimum_required(VERSION 3.13)
project(MyProject LANGUAGES CXX)

if(NOT CMAKE_CXX_STANDARD)
  message(FATAL_ERROR "Set CMAKE_CXX_STANDARD for this project or pass build.sh -s STANDARD.")
endif()

set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(source_dir "${CMAKE_CURRENT_SOURCE_DIR}/src")
file(GLOB_RECURSE app_sources CONFIGURE_DEPENDS
  "${source_dir}/*.cc"
  "${source_dir}/*.cpp"
  "${source_dir}/*.cxx"
)
if(NOT app_sources)
  message(FATAL_ERROR "No C++ sources found under ${source_dir}")
endif()

add_executable(app)
target_sources(app PRIVATE ${app_sources})
target_include_directories(app PRIVATE "${source_dir}")
set_target_properties(app PROPERTIES
  CXX_STANDARD_REQUIRED YES
  CXX_EXTENSIONS NO
  RUNTIME_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/bin/$<CONFIG>"
)

if(MSVC)
  target_compile_options(app PRIVATE "$<$<CONFIG:Debug>:/W4;/permissive->")
elseif(CMAKE_CXX_COMPILER_ID MATCHES "^(GNU|Clang|AppleClang)$")
  target_compile_options(app PRIVATE "$<$<CONFIG:Debug>:-Wall;-Wextra;-Wpedantic>")
endif()

file(GENERATE OUTPUT "${CMAKE_BINARY_DIR}/run-$<CONFIG>.path"
  CONTENT "$<TARGET_FILE:app>\n"
)
```

模板和脚本使用 CMake 3.13+. 设置 C++23 等标准值时还需要能识别该值的 CMake 和相应编译器. Debug 警告仅作用于当前目标. Ninja 和 Makefile 生成器支持导出编译数据库.

## build.sh

脚本放在项目根目录, 只解析构建参数并调用 CMake. `-b` 选择配置, `-s` 设置项目需要的 C++ 标准, `-j` 限制并发, `-t` 选择构建目标. 已配置的项目可复用缓存中的标准. 默认并发交给构建工具.

```bash
#!/usr/bin/env bash
set -euo pipefail

config=Debug
configure=()
jobs=()
target=()
usage() { echo "Usage: build.sh [-b CONFIG] [-s STANDARD] [-j JOBS] [-t TARGET]"; }

while getopts 'b:s:j:t:h' opt; do
    case "$opt" in
        b) config=$OPTARG ;;
        s) configure+=("-DCMAKE_CXX_STANDARD=$OPTARG") ;;
        j) [[ $OPTARG =~ ^[1-9][0-9]*$ ]] || { echo "Invalid job count: $OPTARG" >&2; exit 2; }
           jobs=("$OPTARG") ;;
        t) target=(--target "$OPTARG") ;;
        h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
shift $((OPTIND - 1))
(( $# == 0 )) || { usage >&2; exit 2; }
case "$config" in
    Debug|Release|RelWithDebInfo|MinSizeRel) ;;
    *) echo "Invalid configuration: $config" >&2; exit 2 ;;
esac

cd -- "$(dirname -- "$0")"
cmake -S . -B build "-DCMAKE_BUILD_TYPE=$config" -DCMAKE_EXPORT_COMPILE_COMMANDS=ON "${configure[@]}"
cmake --build build --config "$config" --parallel "${jobs[@]}" "${target[@]}"
```

## run.sh

运行入口使用 CMake 为当前配置写出的目标路径. 修改目标的 `OUTPUT_NAME` 或输出目录后仍可使用. 多个可执行目标由项目明确选定默认启动目标. 业务参数原样传递, 程序在调用者的当前目录运行.

```bash
#!/usr/bin/env bash
set -euo pipefail

config=Debug
if [[ ${1:-} == -b ]]; then
    config=${2:?Usage: run.sh [-b CONFIG] [--] [ARG ...]}
    shift 2
fi
if [[ ${1:-} == -- ]]; then shift; fi
path_file="$(dirname -- "$0")/build/run-$config.path"
[[ -f $path_file ]] || { echo "Build $config first." >&2; exit 1; }
IFS= read -r program < "$path_file"
[[ -x $program ]] || { echo "Executable missing: $program" >&2; exit 1; }
exec "$program" "$@"
```

例如项目要求 C++17, 从首次构建到传参运行可执行:

```bash
./build.sh -s 17 -b Release
./run.sh -b Release -- "input file.txt"
```

## Windows build.ps1

在项目根目录执行. 例如 `.\build.ps1 -BuildType Release -CxxStandard 17`.

```powershell
[CmdletBinding()]
param(
    [ValidateSet("Debug", "Release", "RelWithDebInfo", "MinSizeRel")]
    [string]$BuildType = "Debug",

    [string]$CxxStandard = "",

    [int]$Jobs = [Environment]::ProcessorCount,

    [string]$Target = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$SourceDir = (Get-Location).Path
$BuildDir = Join-Path $SourceDir "build"

if (-not (Test-Path (Join-Path $SourceDir "CMakeLists.txt"))) {
    throw "CMakeLists.txt not found in $SourceDir"
}

if (-not (Get-Command cmake -ErrorAction SilentlyContinue)) {
    throw "cmake not found"
}

if ($Jobs -lt 1) {
    throw "Jobs must be a positive integer"
}

$cmakeArgs = @(
    "-S", $SourceDir,
    "-B", $BuildDir,
    "-DCMAKE_BUILD_TYPE=$BuildType",
    "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
)

if ($CxxStandard) {
    $cmakeArgs += "-DCMAKE_CXX_STANDARD=$CxxStandard"
}

& cmake @cmakeArgs
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

$buildArgs = @("--build", $BuildDir, "--config", $BuildType, "--parallel", "$Jobs")
if ($Target) {
    $buildArgs += @("--target", $Target)
}

& cmake @buildArgs
exit $LASTEXITCODE
```

## 验证

在目标工具链下配置并构建, 增删一个匹配的源码后重建. 运行可执行目标时检查所选配置、带空格的参数和程序退出码. 交付 Bash 脚本时保留 LF 换行和可执行权限.

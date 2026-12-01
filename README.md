# SKILL

> 一套写给 AI 编程助手用的代码规范技能集: 让生成的 C++ 代码在标准, 命名, 注释, 静态检查和构建上保持一致.

![skills](https://img.shields.io/badge/skills-8-blue)
![C++](https://img.shields.io/badge/C%2B%2B-11%20%7C%2017%20%7C%2023-00599C)
![clang--tidy](https://img.shields.io/badge/clang--tidy-18%2B-green)
![CMake](https://img.shields.io/badge/CMake-3.13%2B-064F8C)

AI 写 C++ 的问题不是不会写, 而是每次写的都不一样: 这个文件用 `CamelCase`, 那个文件用 `snake_case`; 明明项目是 C++11, 它给你来一段 `if constexpr`; 注释要么不写, 要么每行都来一句"递增 i".

这套技能把这些约定拆成 7 个专项技能和 1 个全局技能, 每个都能单独装, 单独用. 项目是什么标准, 它就按什么标准写; 项目什么风格, 它就跟着什么风格.

## 目录

- [特性](#特性)
- [快速开始](#快速开始)
- [技能清单](#技能清单)
- [规则怎么配合](#规则怎么配合)
- [目录结构](#目录结构)
- [配置文件](#配置文件)
- [VS Code 配置](#vs-code-配置)
- [设计原则](#设计原则)
- [常见用法](#常见用法)
- [维护约定](#维护约定)
- [贡献](#贡献)
- [许可](#许可)

## 特性

- **不硬编码语言标准**. 技能里没有 `-std=c++17`. 用 C++11 还是 C++23, 由项目的 `CMakeLists.txt`, `compile_commands.json`, CI 和现有代码决定.
- **三套静态检查配置**. C++11 / C++17 / C++23 各一份 `.clang-tidy`, 用 modernize 白名单控制, 不会为了消警告把代码升到更高标准.
- **跨语言命名和注释**. C++, Python, Shell, PowerShell, Lua, JS/TS, C#, Java, Go, Rust 都有对应规则, 且以各语言官方约定为准, 不把 C++ 风格生搬硬套.
- **只报告, 不自动改**. clang-tidy 配置不启用 `--fix`, 每条建议由人判断.
- **自包含**. 每个技能不引用其他技能, 不写相对路径, 单独复制走也能用.
- **构建脚本按平台分开**. Linux 用 `build.sh` 构建、`run.sh` 运行, Windows 用 `build.ps1`, 不在一个脚本里堆平台判断.

## 快速开始

在仓库根目录运行以下命令, 将 8 个技能复制到 Codex 的用户级技能目录. 默认位置是 `~/.codex/skills`. 设置了 `CODEX_HOME` 时使用该目录下的 `skills`.

> 环境要求: clang-tidy 18+, C++23 配置需要 20+; 附带的模板和构建脚本需要 CMake 3.13+, 实际项目还须满足所选语言标准的工具链要求.

Windows (PowerShell):

```powershell
$codexDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE '.codex' }
$dest = Join-Path $codexDir 'skills'
New-Item -ItemType Directory -Force $dest | Out-Null
$skills = 'cpp-style-guide', 'naming-conventions', 'comment-conventions', 'clang-tidy-cpp11', 'clang-tidy-cpp17', 'clang-tidy-cpp23', 'cmake-modern', 'codex-global'
Copy-Item -Path $skills -Destination $dest -Recurse -Force
```

macOS / Linux:

```bash
dest="${CODEX_HOME:-$HOME/.codex}/skills"
mkdir -p "$dest"
cp -R cpp-style-guide naming-conventions comment-conventions clang-tidy-cpp11 clang-tidy-cpp17 clang-tidy-cpp23 cmake-modern codex-global "$dest/"
```

在新的 Codex 会话中, 技能按各自 `description` 里的场景自动匹配. 也可以直接点名使用, 例如"按 cpp-style-guide 检查这段代码".

只想用静态检查的话, 装一个 `clang-tidy-cpp17` 就够了, 它自己带完整配置, 不依赖 `cpp-style-guide`.

## 技能清单

| 技能 | 管什么 | 适用场景 |
| --- | --- | --- |
| [`cpp-style-guide`](cpp-style-guide/SKILL.md) | C++ 代码规则主体: 所有权, RAII, 类设计, 并发, 错误处理, 注释, 格式 | 写, 改, 审任何 C++ 代码 |
| [`naming-conventions`](naming-conventions/SKILL.md) | 文件, 类型, 变量, 函数, 常量, 测试的命名 | 起名, 改名, 统一风格 |
| [`comment-conventions`](comment-conventions/SKILL.md) | 注释写什么, 写在哪, 用什么标记, 文档注释格式 | 加注释, 清理噪声注释 |
| [`clang-tidy-cpp11`](clang-tidy-cpp11/SKILL.md) | C++11 的 `.clang-tidy` 基线, 禁止 C++14 及以上建议 | 老项目, 嵌入式, 旧工具链 |
| [`clang-tidy-cpp17`](clang-tidy-cpp17/SKILL.md) | C++17 的 `.clang-tidy` 基线, 禁止 C++20 及以上建议 | 主流现代 C++ 项目 |
| [`clang-tidy-cpp23`](clang-tidy-cpp23/SKILL.md) | C++23 的 `.clang-tidy` 基线, 不假设 C++26 | 新项目, 新工具链 |
| [`cmake-modern`](cmake-modern/SKILL.md) | CMake 写法, 源文件自动发现, `compile_commands.json`, 构建脚本 | 新建或整理构建系统 |

第八个技能是 [`codex-global/SKILL.md`](codex-global/SKILL.md), 是跨语言的行为约定: 版本以项目为准, 半角标点, 联网核对时效信息, 最小改动, 验证纪律. 它面向所有任务, 不属于 C++ 专用规则.

## 规则怎么配合

每个技能可单独复制和使用. 写代码、起名、写注释、静态检查和构建各有对应的技能, 可以按任务组合.

冲突时的顺序:

1. 安全约束
2. 用户明确指令
3. 项目现有配置和代码风格
4. 语言官方约定
5. 本套技能

技能内部的规则也带标记: `必须` / `推荐` / `避免` / `版本相关` / `项目约定` / `可选`. 看到 `版本相关`, 说明要先确认项目标准再用.

## 目录结构

```
SKILL/
├── .clang-format
├── .clang-tidy
├── .clangd
├── CPPLINT.cfg
├── .vscode/                     当前仓库的工作区配置
├── vscode_config_linux/          Linux 工作区配置模板
├── vscode_config_win/            Windows 工作区配置模板
├── codex-global/
│   └── SKILL.md
├── cpp-style-guide/
│   └── SKILL.md
├── naming-conventions/
│   └── SKILL.md
├── comment-conventions/
│   └── SKILL.md
├── More Effective C++.md         C++ 学习笔记
├── More Effective C++/          配套资料
├── clang-tidy-cpp11/
│   └── SKILL.md
├── clang-tidy-cpp17/
│   └── SKILL.md
├── clang-tidy-cpp23/
│   └── SKILL.md
└── cmake-modern/
    ├── SKILL.md
    ├── build.sh
    ├── run.sh
    ├── build.ps1
    └── templates/
        └── CMakeLists.txt
```

每个 `SKILL.md` 都是完整可读的正文, 不靠外部文件补全. `cmake-modern` 下那几个脚本是 `SKILL.md` 内嵌内容的可直接复制副本.

## 配置文件

仓库根目录放了四份工具配置, 内容和技能里的规则一致, 可以直接复制到 C++ 项目里用.

| 文件 | 作用 | 要点 |
| --- | --- | --- |
| `.clang-format` | 项目代码格式 | 控制头文件分类与排序, 缩进和换行 |
| `.clang-tidy` | 默认静态检查配置 | 逐字同步自 C++11 技能的 YAML 配置块 |
| `.clangd` | clangd 语言服务 | 只指向 `build/compile_commands.json`, 标准, 宏和 include 路径都由构建决定 |
| `CPPLINT.cfg` | cpplint 设置 | 可选的 180 列检查, 关掉与注释标记和布局冲突的检查 |

根目录 `.clang-tidy` 使用 C++11 技能基线. 实际语言标准由目标编译命令指定. C++17 和 C++23 项目可直接选用相应技能中的完整配置. 文件和标识符命名由项目命名规范管理.

`.clang-tidy` 的 `FormatStyle: file` 会读取根目录的 `.clang-format`. 用之前确认这个文件存在, 没有时会退回 LLVM 默认风格.

`CPPLINT.cfg` 故意关掉了 `whitespace/comments` 和几条布局检查. `//*`, `//~` 这类标记会被 cpplint 判成注释缺空格, 而缩进和大括号换行由 `.clang-format` 统一管, 不该让 linter 再判一遍.

`HeaderFilterRegex` 默认只覆盖 `src`, `include`, `tests`. 项目目录结构不同时按实际路径改, 否则头文件不会被检查.

## VS Code 配置

按 VS Code 工作区的运行环境选择 [Linux 模板](vscode_config_linux/) 或 [Windows 模板](vscode_config_win/). 通过 WSL 打开的远程工作区使用 Linux 模板.

- `settings.json` 包含编辑器和扩展设置. 两份模板都默认插入 Tab, 显示宽度为 4 列. 将所需设置合并到目标项目的 `.vscode/settings.json`, 并按本机安装位置调整外部工具路径.
- `tasks.json` 和 `launch.json` 提供项目任务和调试示例. 使用前核对目标程序路径和启动脚本. Windows 模板中的示例仍调用 Bash 脚本并设置 `LD_LIBRARY_PATH`, 用于原生 Windows 项目时需替换为项目实际使用的命令和 DLL 搜索路径.

## 设计原则

**标准跟着项目走.** 不确定版本时, 用项目现有代码已经在用的语法, 并在结果里说明假设. 不为了展示新语法引入项目没开的东西.

**检查集用手写白名单.** `modernize-*` 只逐项启用, 不用整套. 整套一开, clang-tidy 会建议 `make_unique`, `string_view`, `ranges`, 而项目可能还在 C++11.

**命名规则独立维护.** 文件和标识符的命名集中在 `naming-conventions`. 单独使用 C++ 风格指南或静态检查技能时, 直接沿用目标项目已有的命名.

**不给警告开绿灯.** 高噪声检查显式关闭, 而不是靠满屏 `// NOLINT` 压下去.

**只报不改.** clang-tidy 只输出问题清单, 每条附检查名, 原因和最小修复方案, 是否修改由人决定.

## 常见用法

审一段 C++:

```
按 cpp-style-guide 审这段代码, 按错误/风险/建议分组
```

建静态检查基线:

```
这是 C++17 项目, 生成 .clang-tidy, 并验证能加载
```

改名:

```
按 naming-conventions 把 UserManager 改成符合项目风格的命名, 同步所有引用
```

整理构建:

```
用 cmake-modern 重写 CMakeLists, 不写死源文件名, Debug 开警告
```

验证 clang-tidy 配置是否可用:

```bash
clang-tidy --version
clang-tidy --verify-config --config-file=.clang-tidy
```

跑检查:

```bash
clang-tidy -p build --config-file=.clang-tidy src/ApplicationLifecycle.cc
```

构建:

```bash
./build.sh -b Release -s 17 -j 8
./run.sh -b Release
```

```powershell
.\build.ps1 -BuildType Release -CxxStandard 17 -Jobs 8
```

## 维护约定

- 新增技能放在独立目录, 一个目录一个 `SKILL.md`, frontmatter 至少包含 `name` 和 `description`.
- `description` 写清"做什么"和"什么时候用", 这是技能被自动选中的唯一依据.
- 技能之间不写相对路径, 不点名其他技能. 要表达"项目已有规范优先", 就写"项目现有规范优先".
- 命名规则由 `naming-conventions` 独立维护. 更新 C++11 技能的 YAML 基线时, 将该配置块同步到根目录 `.clang-tidy`.
- 改 clang-tidy 检查集后跑一遍 `--verify-config`, 再用一段样例代码确认告警符合预期.
- 文档统一用半角标点, 标点后留一个空格.

## 贡献

提 issue 说清三件事: 哪个技能, 什么场景下不对, 期望的行为. 带一段最小复现代码最好.

改规则时保持最小改动, 不要顺手重排无关段落.

## 许可

仓库暂未声明许可证. 在补充许可证之前, 默认保留所有权利; 如需引用或二次分发, 请先联系作者.

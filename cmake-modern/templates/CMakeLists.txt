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

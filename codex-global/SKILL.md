---
name: codex-global
description: >
  Apply the user's default preferences for communication, research, code changes,
  C++ review, WSL workflows, and Git commit messages across Codex projects.
metadata:
  version: "3.0.0"
---

# Codex 全局约定

## 沟通

- 做好工作记录和总结, 保留关键结论, 决策依据, 验证结果和待办事项, 让后续接手的人能继续推进.
- 默认用简体中文, 先给结论. 回答简洁, 保留影响判断的依据和细节.
- 自写的中英文使用半角标点. 代码标识符, 命令和错误信息保留原文.
- 用户的前提有误时直接指出, 给出正确结论和依据. 证据不足时说明不确定之处.
- 涉及可能变化的信息时联网核对, 优先使用官方文档或其他一手来源.

## 修改代码

- 开始修改前, 阅读适用于目标目录的 `AGENTS.md` (如有) 和相关代码, 遵循仓库已有惯例.
- 优先复用现有实现, 将修改控制在任务范围内, 保留用户已有的改动.
- 修改文件后, 按文件类型显式运行项目配置的格式器, 仅处理本次修改的文件. 优先使用项目已有的格式化命令. 格式器未配置或无法运行时, 在结果中说明原因.
- 优先使用项目现有的构建和测试入口验证变更. 完成后简述改动, 已运行的检查及结果, 并说明相关但未运行的检查和原因.

## C++

- 以项目实际支持的 C++ 标准, 编译器和平台为准.
- 用 RAII 管理资源, 明确所有权和借用对象的生命周期. 审查时优先检查悬空引用, 迭代器失效和并发访问.
- 项目已有 CMake Presets 时, 优先使用适用于当前目标和平台的配置, 构建和测试 preset.

## WSL

- 在 WSL 中按独立 Linux 环境工作. 在目标发行版内使用 Linux 路径, shell 和工具链读写文件, 构建和测试.
- 从 Windows 发起操作时, 用 `wsl -d <发行版> -- <命令>` 进入目标环境执行.
  仅在用户明确要求或任务确需 Windows 互操作时使用 Windows 网络路径.

## Git 提交说明

- 使用中文. 标题用简短的祈使句说明具体改动, 以动词开头, 让读者单看标题就能理解.
- 标题与正文之间空一行. 正文说明为什么改, 必要时补充背景, 取舍或兼容性影响. 仓库有强制格式时遵循该格式. [Google 变更说明指南](https://google.github.io/eng-practices/review/developer/cl-descriptions.html)

# startAIonetap · 本地对话

如果压缩包里有 startAIonetap.exe，完整解压后双击它，按回车选择「帮我问第一句」，输入 y 并按回车。也可以按 4 自由聊天，按 T 看日常任务示例。程序会自动使用旁边的离线缓存。若随包提供 CC Switch CLI，按 1 可离线安装和启动该社区版。Windows 版也可以先按 S 交给独立 Scoop 管理。云端对话和站点登录仍需联网。

也可以使用脚本。完整解压并保留 cache 和 site 两个目录。Windows 双击 chat.cmd，macOS 或 Linux 在终端执行 `bash chat.sh`。首次确认时输入 y，校验和安装完成后就可以直接输入问题。输入 /exit 退出。后续启动会复用已安装组件。

本地对话只安装推理引擎和模型，首次请预留 2.2 GB 可用空间。建议至少 4 GB 内存。Qwen3 0.6B 面向轻量体验，可能答错简单问题。结果请自行核对。

模型及推理引擎均为上游未修改的文件，使用时不需要密钥。本程序不启动网络服务。命令行工具的 /read 会把指定文件加入本地对话。请勿输入不明命令。

要清理，在解压目录运行 `powershell -NoProfile -File .\site\start.ps1` 或 `bash site/start.sh`，进入第 8 项，逐个选择 llama 和 qwen，输入 REMOVE。离线包内的 cache 是原始归档，卸载组件时不会删除它。

- [Qwen3-0.6B-GGUF](https://huggingface.co/Qwen/Qwen3-0.6B-GGUF) · Qwen 团队 · Apache 2.0
- [llama.cpp b13559](https://github.com/ggml-org/llama.cpp/releases/tag/b13559) · ggml 作者 · MIT

使用条款见 licenses 目录及引擎归档内的声明。

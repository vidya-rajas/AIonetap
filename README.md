# startAIonetap 2.6

## 项目许可

本项目原创内容采用 [MITNC-1.0](LICENSE)，全名为 MIT + NO CLAUDE。该许可保留 MIT 式授权，并明确排除 Anthropic 及许可文本定义的相关实体。MITNC 是定制的 source-available 许可，不是 OSI 批准的开源许可证。第三方组件和数据各自遵循原许可，请同时阅读随附声明，例如 [CC Switch 预设许可](CC-Switch-LICENSE.txt)和 [依赖许可目录](licenses/)。

## 先用 AI

Windows 用户打开网页，点一次「下载启动器」。下载好以后，从浏览器下载列表或「下载」文件夹打开 EXE。首页现在用卡片显示「帮我问第一句」「帮我写代码」等常用操作，不要求看懂命令。默认绿色卡片能直接按回车，或鼠标单击开始。下载模型前会先显示大致体积和所需空间。

**最短路线是 下载 → 打开 EXE → 选绿色卡片 → 按回车 → 按提示确认。** 首次本机体验需要下载约 668 MB 的模型资源。模型装好后，示范对话在本机运行，无需账号。若电脑没有 GPU，仍可先尝试本地 CPU 模型，但响应速度和能力有限。拒绝操作或退出都可以随时返回。

新电脑第一次使用 AI，先选任务，启动器会查找已有工具、列出缺少的组件和下载体积。确认后才会安装。直接运行脚本不要求电脑预装 Node.js、Python 或第三方包管理器。

## Windows x64 双击启动

直接双击 `site/startAIonetap.exe`。单独复制这个文件到另一台电脑也能运行。界面使用 Rust、Ratatui 和 Crossterm，打开后会显示一个控制台窗口。无需手动输入启动命令，无需安装 Rust。程序内嵌模块清单、站点预设和 PowerShell 脚本。Windows 端依赖系统 Windows PowerShell 5.1，部分组件需要 tar.exe。发布的 EXE 没有代码签名，请核对可信来源和随包提供的 SHA-256。组织管理的设备可能限制运行本地脚本。

打开后默认选中「帮我问第一句」。按回车查看安装计划，首次确认输入 y 再按回车。程序会把一条口语改写成群通知，可追问「再简短一点」。这条示例由本机模型实际生成，生成质量有限，注意检查时间和地点。输入 /exit 回到菜单。再次使用按 4 自由聊天，或按 T 选择日常示例。

用完整离线包时请先完整解压，再双击包内的程序。它自动识别旁边的 cache 目录，并校验模型及运行时。只有发现匹配平台的两个文件、且未指定 STARTAI_CACHE 时才会自动使用该缓存。其他功能仍可能需要联网。

| 操作 | 用法 |
| --- | --- |
| ↑ ↓ 或 J K | 移动选项，Home / End 跳到首尾 |
| Enter / → | 进入选中项，运行模块前查看说明 |
| Tab | 在新机向导与全部工具间切换 |
| 1 到 9 | 首页快捷键，和脚本菜单编号一致 |
| T | 6 个本机示范，含完整提问和追问建议 |
| S | 打开独立 Scoop，查看状态、安装或移除工具（脚本菜单 10） |
| M | 设置本次优先使用的 Gitee 发行附件目录或其他 HTTPS 文件目录 |
| / | 按站名、域名或关键词筛选，回车进入结果 |
| Esc | 清空筛选、返回上层，在工作台退出 |
| PgUp / PgDn | 滚动选项说明 |
| ? / Q | 帮助 / 退出 |
| 鼠标 | 滚轮选择、单击选中、再次点击进入，取决于终端支持 |

建议至少 80 列、24 行。窄窗口改为上下布局。按 2 进入中转站目录，选中站点后可打开登录页、查看预设提供的模型页面或接口。在服务商网站自行登录和创建密钥。通过支持的兼容接口查询实际模型需要服务商授权。预设列表不构成信任背书。

确认安装、执行诊断、运行聊天和启动第三方工具时，界面会暂时让出当前窗口。按任务提示操作，结束后按回车回到之前的选择。密钥仅在云端客户端的隐藏输入提示中填写。启动器不会从浏览器读取凭据。启动器在临时目录写入内嵌脚本，正常结束后清理。Windows 子进程使用进程范围的 RemoteSigned，不修改用户或系统执行策略。

## 国内镜像与本地缓存

安装器优先复用已装版本，随后检查缓存、指定镜像、内置下载源。每个副本都按预先锁定的 SHA-256 或 SHA-512 验证。在线镜像失败或内容不匹配会尝试下一项，已提供的离线文件校验失败会停止。启动器下载组件时不直连 GitHub，也会检查每一跳重定向。默认来源如下。

| 组件 | 优先来源 | 其他下载来源 |
| --- | --- | --- |
| Codex、Claude Code | npmmirror | 南京大学 npm、npm 官方仓库 |
| Node.js | npmmirror | 清华大学、Node.js 官方站 |
| Qwen3 | 魔搭 ModelScope | hf-mirror、Hugging Face |
| DeepSeek Harness | 清华大学 PyPI | 北京外国语大学、PyPI 文件站 |
| Pi、Oh My Pi、CC Switch CLI、Scoop 核心 | ghproxy.net | gh-proxy.com |
| llama.cpp | gh-proxy.com | ghproxy.net |

后两种代理服务可能在服务端向 GitHub 取回原文件。轻量 CLI 包预置 Scoop 核心和 CC Switch CLI，便携包另含 llama.cpp，完整解压后不依赖这两个代理。所有来源均按同一组发布摘要检查。第三方客户端启动后的联网、浏览器登录和 API 地址由相应应用与用户选择决定。构建时可用本地发行元数据更新 CLI 锁文件。

### 使用 Gitee 或自建下载站

按 M，输入公开的 HTTPS 目录地址，按回车保存。该设置只在本次运行中生效，再按 M 清空地址可恢复。程序会自动追加原文件名。Gitee 发行附件目录形如 https://gitee.com/组织名/仓库名/releases/download/标签名 ，使用时请替换为实际 ASCII 路径。需要先在对应发行版放入原始附件。仓库首页、源码压缩包或标签页面不能代替二进制附件。大文件可使用独立对象存储。请勿在地址中包含密钥或查询参数。

批量部署可以在 sources.json 的 mirror 字段填写相同地址，再运行 python -B build_windows.py。也可在启动前设置以下环境变量。

| 变量 | 效果 |
| --- | --- |
| STARTAI_MIRROR | 优先使用指定 HTTPS 目录，覆盖打包时的目录 |
| STARTAI_MIRROR_ONLY=1 | 禁用内置镜像和官方站回退，只用本地缓存与指定目录，仍允许该目录的非 GitHub HTTPS 下载跳转 |
| STARTAI_CACHE | 归档目录，未指定时双击版自动检查 EXE 同级 cache |
| STARTAI_OFFLINE=1 | 安装 CC Switch 和托管组件时只使用缓存。不会限制另行打开的站点或云端对话 |

缓存文件要保留原始文件名。Windows x64 的 CLI 归档为 cc-switch-cli-windows-x64.zip，Scoop 核心为 scoop-v0.6.0.zip。其他附件见 tools.lock.json 的 url 最后一段。sources.json 控制实际下载顺序，锁文件中的原始网址也用于确定归档名称。Codex 改用 npm 平台包，已装过旧版官方同版本包的电脑可继续复用。

## 开发和发布 Rust 界面

Windows x64 开发机需安装 Python 3.9+、Rust stable 及对应链接器。运行 `python -B build_windows.py` 重新生成脚本、收集许可证、运行 Rust 测试并发布 `site/startAIonetap.exe`。重启 Node 服务后，网页提供同名下载按钮。替换程序后应重新生成发布校验值。也可以单独调试与验证。

```powershell
python -B build.py
cargo test --locked --manifest-path tui/Cargo.toml
cargo run --locked --manifest-path tui/Cargo.toml -- --preview
.\site\startAIonetap.exe --preview --run local
.\site\startAIonetap.exe --run doctor
python -B offline.py win-x64 --cli-kit
python -B offline.py win-x64 --portable
python -B offline.py win-x64 --tui site/startAIonetap.exe --include-switch
```

可用 `--help` 查看模块 ID，`--licenses` 查看项目 MITNC-1.0 正文及随包的第三方声明。程序发布前应独立审查清单与脚本。Rust 源码保留非 Windows 系统的 Bash 分支，本版只编译和实测了 Windows x64。使用其他平台请优先选用原有脚本。

## 脚本与短命令

直接打开解压后的 `site/index.html` 时，页面会根据本地路径生成启动命令，在任意工作目录都能使用。Windows 也可以直接双击上一级目录的 `start.cmd`。不要运行 `irm file:// | iex`，它没有指定脚本文件。在线短命令需要先运行本项目的服务端。

- Windows 解压项目后双击 `start.cmd`，也可在项目目录运行 `.\start.cmd`。
- macOS 或 Linux 在终端执行 `bash site/start.sh`。在线安装需要 curl、tar 和 sha256sum / shasum。macOS 请用 Bash，Linux 发行版需兼容相应的预编译程序。
- 脚本菜单按回车进入新机向导，或者输入菜单编号。确认安装输入 `y`，取消按回车，菜单输入 `0` 返回或退出。
- 只想看看会发生什么，在 PowerShell 运行 `$env:STARTAI_PREVIEW='1'; .\start.cmd; Remove-Item Env:STARTAI_PREVIEW`，在 Bash 运行 `STARTAI_PREVIEW=1 bash site/start.sh`。

| 想完成的事 | 菜单 | 接下来会发生什么 |
| --- | --- | --- |
| 直接和本地模型聊天 | 4 | 仅安装 llama.cpp 与 Qwen3 0.6B，自动进入对话 |
| 用 AI 写代码 | 5 | 比较五款助手，检测版本，确认工作目录后启动 |
| 已有 API Key，想直接试用 | 6 | 输入站名或 API 根地址，核对域名，选择模型并对话 |
| 管理多个编程工具的服务商 | 1 和 2 | 安装 CC Switch CLI，在浏览器获取服务商密钥和模型 |
| 修改下载源 | 3 | 检测工具，验证目标镜像，永久设置或恢复默认源 |
| 排查安装问题 | 7 | 查看系统架构、内存、磁盘、常见工具和组件状态 |
| 清理下载的独立组件 | 8 | 选择要移除的托管组件，核对目录后输入 REMOVE |
| 使用 Scoop 管理工具 | S 或脚本菜单 10 | 独立目录，查看状态、安装或移除指定包 |
| 第一次使用 | 9 | TUI 回到新机向导，脚本选择用途 |
| 日常任务示例 | T 或脚本菜单 11 | 群通知、感谢短信、购物清单、知识问答、邮件翻译、出行准备 |

Windows 首页会显示可用磁盘、物理内存和本机聊天还需下载的估算体积。缓存命中只检查文件是否存在，安装时才校验内容。已安装状态通过安装记录及文件判断。预留空间按待安装归档体积的三倍加 100 MiB 估算。重新进入某个模块时仍会复核。运行本机示例时采用低随机性设置，按 4 自由聊天使用模型默认参数。

本地聊天、示例、编程助手、云端客户端和 CC Switch 的子进程异常退出时，按回车返回后可以重试、换镜像或检查电脑。若明确提示缓存损坏，需要先替换指定文件。云端 HTTP 拒绝、手动取消等由模块自行处理。首选镜像仅对当前会话有效。

更多设计取舍和六个项目的原文入口见 [开源项目对照](RESEARCH.md)。

## 三条新机路线

### 4　无需账号的本地对话

首装约 660–670 MB，建议至少 4 GB 内存并预留 2.2 GB 可用空间。使用 CPU 版本或 Apple Silicon 版本的 llama.cpp b13559，Qwen3 0.6B Q8_0，4096 个 token 上下文。终端出现输入提示后即可提问。输入 `/clear` 清除当前对话，`/exit` 退出。全程本机推理，不启动监听服务。这个小模型适合体验，简单推理也可能答错，请自行核实重要结果。

预编译包覆盖 Windows x64 / ARM64、Apple Silicon macOS、兼容 Ubuntu 二进制的 Linux x64 / ARM64。Intel Mac 可用编程助手或云端对话。本地模型默认从魔搭下载。保留 STARTAI_MODEL_MIRROR=1 以优先使用 hf-mirror.com。全部候选使用相同的文件校验值。

### 5　编程助手

按 5，用 ↑ ↓ 浏览五款编程助手。右侧会随选择显示特点和启动方式。版本和体积按 Windows x64 的下载包计算，其他架构请查看 tools.lock.json。编程助手按需获取，现有三个便携及离线套件均未预置这五款工具。

| 助手及命令 | 更适合的需求 | 主要区别 | Windows x64 |
| --- | --- | --- | --- |
| Codex CLI · codex | 用 OpenAI 模型审查修改、修复测试 | 可接入 ChatGPT 账号或 API，适合已有 OpenAI 工作流 | 0.179.0 · 172 MB |
| Claude Code · claude | 跨文件修改和项目重构 | 用 CLAUDE.md 提供项目规则，依赖 Claude 服务，Windows 部分功能需要 Git | 2.1.353 · 168 MB |
| Pi · pi | 自选模型、搭建精简工作流 | 基础工具少，技能和扩展按需添加。需要计划模式或子代理时可另装扩展 | 1.10.0 · 63 MB |
| Oh My Pi · omp | 直接使用多任务协作和代码导航 | Pi 的独立分支，集成子代理、语言服务器接口和编辑工具，不需要另装 Pi | 18.0.11 · 159 MB |
| DeepSeek Harness · dsh web | 在浏览器里管理会话和插件 | 在本机开启网页工作台，模型服务可能联网。按 Ctrl+C 停止 | 0.3.0-rc.2 · 92 MB |

Pi 和 Oh My Pi 使用预编译程序。Windows x64 选用较小、与本机 Scoop 已装版本一致的 Oh My Pi 18.0.11，其他目标使用 19.8.6。Pi 执行 Bash 工具需要 Bash。Oh My Pi 的代码导航可能需要项目对应的语言服务器。

DeepSeek Harness 使用 PyPI 的 deepseek-harness-runtime-bin 原生运行包，包含命令行程序、Node 运行环境和搜索辅助程序。使用候选版，启动参数为 dsh web --host 127.0.0.1 --port 0，端口由系统分配。服务只监听回环地址，保留启动终端，不要分享登录链接。默认 DSH_HOME 为 Windows 的 %LOCALAPPDATA%\startAIonetap\dsh 或 Unix 的 $XDG_DATA_HOME/startAIonetap/dsh（默认在 ~/.local/share 下），已有 DSH_HOME 时沿用。按需下载的文档工具不包含在内。Linux 需要 glibc 2.28 及以上，macOS 需要 14 及以上，Unix 需 unzip。Windows ARM64 可复用系统 dsh，没有本版原生安装包。

来源见 [Pi 发行说明](https://github.com/earendil-works/pi/releases/tag/v1.10.0)、[Oh My Pi 发行说明](https://github.com/can1357/oh-my-pi/releases/tag/v18.0.11) 和 [DeepSeek Harness 运行包](https://pypi.org/project/deepseek-harness-runtime-bin/0.3.0rc2/)。安装器检查发行摘要。系统里已有的同名命令也能被发现，请先核对来源和工作目录。

Windows 可在启动前选择新建练习目录、粘贴已有项目路径或使用当前目录。练习目录保存在 %LOCALAPPDATA%\startAIonetap\projects 下，关闭后仍可找到文件。启动器拒绝直接把盘符根目录、Windows 系统目录或目录链接当成项目。这个选择仅决定工作目录，无法限制助手访问其他位置。macOS 和 Linux 请先进入可信项目目录。初次使用可以在工具内按提示登录，也可先通过 CC Switch 设置服务商。Windows 部分 Claude Code 功能可能需要 Git for Windows。登录、联网、文件修改和费用遵循相应工具及账号设置。首次安装只运行版本检查，启动助手另行确认。

### 6　云端对话

使用 OpenAI 兼容的 Chat Completions 协议。可输入 `?` 打开站点目录，输入 `openrouter` 等名称搜索，或提供服务商给出的 HTTPS API 根地址（例如 `https://api.example.org/v1`）。预设接口沿用 CC Switch 的 Codex 地址，其中部分仅支持 Responses API，需自行核实协议。无需启动 CC Switch。

确认地址后只在隐藏输入提示中填写密钥。客户端直接向所选地址请求 `/models` 和 `/chat/completions`，拒绝重定向。查询成功后按编号选择，输入 `/关键词` 过滤，或直接输入完整模型 ID。列出模型不表示账号拥有调用权限。发送消息可能产生费用。

云端模块复用 Node.js 20+，缺失时单独安装 Node.js 24.24.0。客户端只在进程内保留密钥和最近几轮上下文，脚本临时文件不含密钥。对话不会发给启动器服务器。服务商可以看到密钥与内容，请自行评估数据政策。禁止在站名、网址或普通输入框中粘贴密钥。可输入 `/clear` 清除上下文，`/exit` 返回。

## 离线版与批量准备

Windows x64 离线 ZIP 需要完整解压。双击 `chat.cmd`，首次输入 `y` 后直接对话，无需联网。可将同一压缩包带到多台电脑上。压缩包里的 `cache` 和 `site` 需要一起保留。安装后也可以用轻量版菜单 4 复用已装组件。

维护者在联网电脑上安装 Python 3.9+ 和 curl 后，可以按目标平台生成本地对话离线包。

```bash
python offline.py win-x64
python offline.py darwin-arm64 --model-mirror
python offline.py linux-x64 --cache ./cache --cache-only
```

同样支持 `win-arm64`、`linux-arm64`。不会覆盖已有输出，站点和工具版本以构建时配置为准。默认离线包预置本地对话。可用 --include-switch 加入适配平台的 CC Switch CLI，Windows x64 还会包含 Scoop 核心，Windows ARM64 暂无原生 CLI 包。--tui site/startAIonetap.exe 加入 Windows x64 启动器。

## 安装策略与清理

下载并校验哈希后才解包到临时目录。安装完成后按工具、版本和架构归档，失败时保留先前已完成的组件。再次运行会跳过完整的已安装目录，重新下载失败的组件。默认目录是 Windows 的 `%LOCALAPPDATA%\startAIonetap\tools` 或 Unix 的 `${XDG_DATA_HOME:-$HOME/.local/share}/startAIonetap/tools`。

菜单 8 管理当前版本的独立安装，包括 CC Switch CLI 和单独安装的 Scoop 核心。移除核心后仍可使用已安装的工具，下次管理时需重新获取核心。请勿把其他文件存放在组件目录。系统工具及账号配置不在清理范围内。镜像恢复请用菜单 3。

## Scoop 轻量包管理

在 Windows x64 启动器按 S，或在脚本菜单选 10。新电脑无需预装 Scoop 或 Git。选择「查看包状态」不会下载文件。选择一个包并输入 y 后，首次会先安装锁定的 Scoop v0.6.0（压缩包约 1.3 MB），再用它安装选中的工具。

| Scoop 中的包 | 安装后从哪里使用 |
| --- | --- |
| CC Switch CLI | 工作台按 1，按提示启动交互界面 |
| Codex CLI、Claude Code、Pi、Oh My Pi、DeepSeek Harness | 按 5 选择编程助手 |
| Node.js | 按 6 进行云端对话 |

Scoop 只管理启动器列出的包，使用独立目录 %LOCALAPPDATA%\startAIonetap\scoop。启动器先校验缓存或镜像文件，生成只指向本机文件的临时清单。Scoop 再次校验并用系统 tar 解包，跳过自更新和依赖下载。不会添加 bucket 或将工具注册到全局 PATH。系统原有 Scoop 安装、软件与配置保持独立。菜单 3 的永久换源只覆盖下文列出的工具。

主菜单按顺序查找对应版本的 Scoop 包、独立组件，最后查找系统里的编程助手或 Node。CC Switch CLI 仅使用这两种受管安装，避免误启动同名桌面程序。通过启动器打开 CLI 时，已托管的 Codex、Claude、Pi、Oh My Pi 和 Node 会加入该子进程的搜索路径。已有独立安装时，选择 Scoop 安装会另外占用空间。

再次选中已装的包，核对目录，输入 REMOVE 才会卸载。换到新锁定版本时先从 S 移除旧包，再选择安装。此流程不会自动更新其他包。Scoop 安装失败且目录不完整时，菜单会提示检查相关路径。保留自己的配置备份。

## 基础模块

### 1　CC Switch CLI

提供 [SaladDay/cc-switch-cli v5.13.0](https://github.com/SaladDay/cc-switch-cli/releases/tag/v5.13.0) 社区分支，许可见 [MIT 声明](licenses/CC-Switch-CLI-MIT.txt)。它能独立运行。Windows x64 归档中只有 cc-switch.exe。macOS 支持 Intel 和 Apple Silicon，Linux 使用 x64 或 ARM64 的 musl 归档。本次只在 Windows x64 真机环境测试了可执行文件。

直接按 1 可用内置安装器独立安装，无需 Scoop。安装后再确认才会启动 CLI。服务商设置可能影响已有工具，建议事先备份配置，不保证能直接复用桌面版全部数据。启动器不迁移或删除旧桌面应用。第三方程序的更新和服务请求不受启动器镜像设置控制。

### 2　查找中转站和模型

直接输入站名片段，例如 `packy` 或 `openrouter`，也可以按 1 浏览第三方中转，按 2 浏览聚合平台，按 3 手动输入域名或 HTTPS 网址。自定义网址支持路径和端口，不接受账号、查询参数或片段。

选中站点后会打开密钥管理页、登录页或官网。有独立模型目录的站点还会打开目录。其余站点请在控制台的「令牌管理」「模型列表」或「定价」中查找。终端显示的接口与模型示例来自预设，账号实际可用模型取决于套餐和权限。核对域名及服务条款后，在浏览器登录并创建密钥，复制到 CC Switch 对应供应商配置。本目录模块不需要密钥。要直接对话可另选菜单 6。

`catalog.json` 收录 [CC Switch v4.0.59 的预设](https://github.com/farion1231/cc-switch/tree/v4.0.59/src/config)，按名称合并，共 22 个第三方中转条目、70 个聚合条目。去掉邀请及跟踪参数，筛除部分直连官方或账号授权条目。不同地区和套餐可能分列。保留上游 [MIT 授权](CC-Switch-LICENSE.txt)。收录不代表对第三方可用性、价格或可信度的保证。

### 3　永久换源与恢复

先检测本机工具，再选择一个支持的包管理器和镜像。镜像地址取自 [MirrorZ 目录](https://mirrorz.org/static/json/legacy-pack.json)，随发布版本内置。确认后会检查镜像能否返回测试包信息，在当前用户范围写入默认源，再读回核对。失败时会显示原因。恢复旧地址不需要联网。

| 工具 | 选项 | 写入范围 |
| --- | --- | --- |
| npm | 南京大学、重庆大学 | npm 用户配置 registry |
| pnpm | 南京大学、重庆大学 | pnpm 全局配置 registry |
| pip 或 pip3 | 清华大学、北京外国语大学 | pip 用户配置 global.index-url |
| 系统 Scoop（Windows） | 南京大学 | 核心更新配置 SCOOP_REPO 和已安装官方 bucket 的 Git origin |

#### 系统 Scoop 换源

工作台按 3 → scoop → 南京大学。需安装系统 Scoop 和 Git。先展示将修改的地址，确认后逐项验证 Git 服务。任一检查失败则不写入。写入时保留原有仓库、本地历史和自定义来源，失败时尝试回滚。原地址保存在 %LOCALAPPDATA%\startAIonetap\scoop-remotes.json。按 3 → scoop → 恢复原配置，可离线恢复。若地址在换源后被其他工具改动，会停止并保留备份。

[MirrorZ 的 Scoop 帮助](https://help.mirrorz.org/scoop/) 覆盖核心仓库和官方 bucket。换源在下次 scoop update 时生效，启动器不会自动执行更新。各软件包的下载地址由 bucket 中的清单指定，仍可能连接 GitHub。独立 Scoop 模块使用本地清单，不同步这些仓库。可按 M 设置程序包的优先下载目录，或使用本地缓存。

其他工具仅显示检测结果。项目级配置、环境变量、专用 scope 和附加索引可能覆盖默认源。pnpm 也可能继承 npm 地址。写入前如果旧源含账号信息、参数或非标准字符，程序会停止。切换镜像会影响该工具后续下载的来源。

恢复时再次进入第 3 项，选择同一工具，选「恢复首次换源前的配置」。重复换源保留首次修改前的地址。npm 和 pnpm 恢复原来读取到的地址，包括原先继承的默认地址。pip 原本未设用户索引时会移除这项设置。恢复只针对源地址。备份保存在 Windows 的 `%LOCALAPPDATA%\startAIonetap` 或 Unix 的 `$XDG_STATE_HOME/startAIonetap`（默认 `~/.local/state/startAIonetap`）。恢复成功后删除对应备份。

## 部署短命令

`ai.example` 仅代表待绑定的域名。发布前将域名解析至服务器，并确保能通过 HTTPS 访问。启动页自动采用当前域名，无需改脚本。只执行可信域名下的代码，可先在浏览器访问 `/win` 或 `/sh` 审阅。

**Windows PowerShell**

```powershell
irm https://ai.example | iex
```

**macOS / Linux**

```bash
curl -fsSL https://ai.example | bash
```

项目提供零第三方 npm 依赖的 Node 服务和 Caddy 反向代理示例。将 `site/`、`server.mjs` 和 `Caddyfile` 放在服务器的同一项目目录。在该目录中启动以下两个进程，生产部署时使用进程管理器保持运行。

```bash
# 进程 1，默认只监听 127.0.0.1:8787
node server.mjs

# 进程 2，将 ai.example 换成真实域名，开放 80/443
STARTAI_DOMAIN=ai.example caddy run --config Caddyfile --adapter caddyfile
```

根路径按 User-Agent 返回网页、PowerShell 或 Bash。CDN 请保留 User-Agent 并禁用根路径缓存。代理重写请求头时可用显式路径 `/win`、`/sh`。若只在本机测试，可运行 `node server.mjs`，浏览器打开 `http://127.0.0.1:8787`，PowerShell 可用 `irm http://127.0.0.1:8787 | iex`。仅在本机回环测试时用 HTTP。

## 维护和验证

可直接在域名后加模块名，例如 `/scoop`、`/switch`、`/local`、`/code`、`/cloud`、`/doctor`、`/quick`。显式指定解释器时可用 `/win/local` 或 `/sh/local`。本地脚本也支持用环境变量 `STARTAI_RUN` 传模块 ID。可在浏览器切换用途和操作系统复制对应命令。

脚本模板位于 `src/`。修改 `catalog.json` 后使用 Python 3.9+ 重新生成 `site/start.ps1` 和 `site/start.sh`，重新启动 Node 服务即可。更新安装包版本与更新供应商名单是两项独立操作。

```bash
python build.py                 # 离线构建
python build.py --check-mirrors # 在线核对 MirrorZ 收录情况并构建
python build.py --refresh release.json  # 读取经核对的 SaladDay/cc-switch-cli 发行 JSON
python tests/smoke.py           # Node、本机 PowerShell / Bash、短命令路由
bash tests/menu.sh              # 模拟架构、开页、切换、恢复、异常安装包
node tests/chat.cjs             # 离线模拟模型目录、对话、鉴权与脱敏
python -B tests/sources.py      # 测试镜像失败、重定向限制与离线模式
python -B tests/modules.py      # 验证增加模块和构建错误处理
python -B tests/scoop_mirror.py ./cache  # 需 Scoop 核心压缩包，临时仓库内切换与回滚
python -B tests/assistants.py ./cache    # 需 Scoop 核心及三个新助手的 Windows x64 包
```

另可在 Windows x64 运行 python -B tests/scoop.py <本地缓存目录>，在临时目录内真实测试离线安装、复用和卸载。发布前应审阅锁文件和预设变更，并在目标系统核验安装流程。

## 模块与依赖

见 [模块开发说明](MODULES.md)。模块清单位于 `modules.json`。构建脚本会生成两个可独立运行的终端脚本和服务端路由表。开始运行时无需再下载模块代码。维护者可以审阅变更后发布。

- [llama.cpp](https://github.com/ggml-org/llama.cpp/releases/tag/b13559) 与 [Qwen3](https://huggingface.co/Qwen/Qwen3-0.6B-GGUF) 分别使用 MIT 和 Apache 2.0，授权文本在 licenses 下。
- [Codex](https://github.com/openai/codex/releases/tag/rust-v0.179.0)、[Claude Code](https://www.npmjs.com/package/@anthropic-ai/claude-code) 和 [Node](https://nodejs.org/dist/v24.24.0/) 使用各自上游发行物。除 CC Switch 外，更新组件时需同步更新 `tools.lock.json` 中各架构的版本、官方地址与摘要，重新构建并验证。


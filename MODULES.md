# 添加一个模块

运行时使用系统 PowerShell 或 Bash。每个模块对应两份脚本和清单里的一条记录。构建时按清单顺序组合，运行时共享同一套输入、预览和安装逻辑。添加新模块无需修改主菜单、服务端分发或安装其他包。

## 最小例子

在 `modules.json` 数组末尾追加一项。

```json
{"id":"demo","title":"查看帮助","requires":[]}
```

新增 `src/modules/demo.ps1`。

```powershell
function Invoke-ModuleDemo {
    Write-Host '可以从这里开始。'
    if ($preview) { return }
    if ((Read-Choice '打开说明页？[y/N]') -eq 'y') {
        Open-WebPage 'https://example.org'
    }
}
```

新增 `src/modules/demo.sh`。

```bash
module_demo() {
    echo '可以从这里开始。'
    [[ "$preview" != 1 ]] || return 0
    ask '打开说明页？[y/N]'
    if [[ "$answer" == [yY] ]]; then open_url 'https://example.org'; fi
}
```

执行 `python build.py`。新模块会出现在菜单中，也能通过 `STARTAI_RUN=demo bash site/start.sh` 或 PowerShell 的 `$env:STARTAI_RUN='demo'; .\start.cmd` 直达。重新启动 Node 服务后提供 `/demo`、`/sh/demo` 和 `/win/demo`。

## 约定

- id 由小写英文字母和数字组成，以字母开头。PowerShell 入口为 Invoke-Module 加首字母大写的 id，Bash 入口为 module_ 加 id。勿使用路由保留字 win 和 sh。
- requires 声明需要一起打包的模块，构建时检查是否存在，不会自动运行。保留 quick 时它作为默认入口。清单顺序决定菜单编号，已发布的编号宜保持稳定。
- 模块只定义函数，避免载入即执行。只加入审阅过的本地模块，构建器不会从网站加载插件。新模块与启动器权限相同。
- 共享逻辑位于 src/core 和 src/runtime 两组脚本。PowerShell 的 Select-MenuItem 返回零起始下标，返回菜单时为 -1。Bash 的 choose 设置 index，返回时为非零。
- 通过 Resolve-Tools 或 resolve_tools 声明依赖，安装由 tools.lock.json 提供版本、平台与 SHA-256 或 SHA-512。引入全新组件时核对子目录和二进制名，补充托管、卸载与验证逻辑。下载包应来自可信发布方。
- 文件写入或运行外部工具前提供清晰的确认，在 STARTAI_PREVIEW=1 时跳过。将用户输入作为参数传递。不得拼接成命令执行，不记录密钥或环境变量值。
- 运行 README 所列测试。tests/modules.py 会在临时目录模拟加装一个新模块。站点的启动方式按钮是面向普通用户的精选入口，扩展模块不需要在网页中逐个注册。

## Rust 界面

清单中的 label、tag、summary、note 和 section 均为可选中文展示字段，分别对应短标题、标签、说明、提示和分组标题。新模块默认使用 title，通过模块 ID 运行内嵌脚本。保留 quick 时排在首项，数字快捷键始终对应清单编号。清单、脚本或站点目录发生变化后，需要重新执行 `python -B build_windows.py`，再分发 EXE。

- `tui/src/app.rs` 负责选择、搜索、页面栈和模块分派，`view.rs` 负责宽窄布局和鼠标定位。
- `engine.rs` 校验外部地址、发现离线缓存、准备受限参数并运行脚本。`main.rs` 管理终端恢复与事件循环。
- 预选编程助手、API 根地址和镜像时，用子进程环境变量 STARTAI_ASSISTANT、STARTAI_ENDPOINT、STARTAI_MANAGER、STARTAI_SOURCE 传递公开选项。脚本端再次验证输入，且保留写入前的交互确认。严禁将密钥放进这些变量。
- 添加脚本型模块通常无需修改 Rust。需要原生子菜单时在 App::dispatch 中按模块 ID 扩展，并在 tests.rs 里加入按键和预览测试。请勿在渲染过程中执行安装、联网或写文件。

## 新增组件来源

将平台、版本、文件名和可信摘要加入 tools.lock.json，在 sources.json 增加同名下载源列表。可用占位符 {name}、{version}、{path} 分别表示归档文件名、版本和原始网址中域名之后的相对路径。不同来源必须返回完全相同的归档。维护者应单独验证来源和平台包内容。更换打包格式时更新摘要，并按需要保留同版本 previous_digest 以识别已有安装。修改后重新构建、运行 tests/sources.py 并测试实际安装。

## 编程助手

五款助手的标题、命令、特点和说明共用 assistants.json，由 build.py 嵌入 PowerShell 和 Bash，Rust 页面编译时读取相同数据。修改后运行 python -B build_windows.py。新增工具还需同步维护 tools.lock.json、sources.json、各平台的解包方式、启动参数、清理及 Scoop 清单。系统 Scoop 换源逻辑在 src/scoop_mirror.ps1，独立包管理在 src/modules/scoop.ps1。

## 在新机向导中加入入口

在模块记录上添加可选字段。下例把已有 demo 模块放在「检查这台电脑」之后，并允许在两个首页按 D 启动。

    {"id":"demo","title":"查看帮助","requires":[],"shortcut":"D","guide":{"rank":70,"label":"查看使用帮助"}}

- guide.rank 是 1 到 999 的唯一整数，按从小到大排序。guide.label 是新手看到的名称。省略 guide 时仍会出现在全部工具中。保留 quick 时依赖 ideas、local、cloud 和 code。
- shortcut 使用不重复的大写英文字母，避开 Q、J、K、M。数字快捷键保留给清单前九项。脚本菜单仍使用编号。字母快捷键仅用于 Rust 首页。
- 编辑 starters.json 就能为 TUI、PowerShell 和 Bash 同时添加本地示例。首项 hello 用作新机第一次示范。每项提供 id、title、prompt 和 followup。示例是公开静态文本，作为参数传给本机模型，请勿放入真实个人数据或密钥。构建器拒绝重复 ID、控制字符、竖线、反斜杠和英文双引号。
- Windows 的 tui/src/plan.rs 只读检查组件与硬件，安装脚本执行最终检查。安装目录结构变化时同步更新识别逻辑。预览不启动外部模型。
- 依次运行 python -B build_windows.py、python -B tests/modules.py 和 python -B tests/onboarding.py。测试新增菜单、依赖环、重复快捷键、示例内容、损坏缓存、取消安装和工作目录选择。

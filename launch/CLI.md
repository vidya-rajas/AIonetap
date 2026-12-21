# startAIonetap · Windows x64 轻量包

完整解压，保留启动器旁的 cache 目录。双击 startAIonetap.exe，任选一种方式。

- 想用 Scoop 管理，请按 S，选 CC Switch CLI，再按回车。输入 y 安装，返回工作台后按 1 启动。
- 只想使用 CLI，直接按 1，确认后独立安装。已经用 Scoop 安装的版本会自动复用。

这里提供 SaladDay/cc-switch-cli v5.13.0 社区版和 Scoop v0.6.0。安装两者可完全离线。启动器会验证归档，程序放入当前用户的 %LOCALAPPDATA%\startAIonetap 目录。请先备份已有的服务商配置。程序本身没有代码签名。

按 2 查看站点，登录后在服务商控制台创建密钥，按 5 安装编程助手。工具、模型、账号登录与云服务可能需要联网。使用第三方服务前请自行核实域名和费用。

Scoop 使用独立目录，不修改原有 Scoop 和系统 PATH。再次在 S 中选中已安装的包并输入 REMOVE 即可卸载。独立安装的程序通过菜单 8 移除。卸载不会删除服务商配置。许可见 licenses。

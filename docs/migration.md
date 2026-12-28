# CashSolo 全新安装、升级与恢复

## 从旧名称预发布包切换

本次只支持全新安装。Windows 的 AppId 沿用原 GUID，先卸载旧包才能避免安装器沿用旧安装目录。以下旧标识仅用于确认卸载结果。

1. 在维护窗口记录配置。若需要历史数据，先停止两个旧服务，用旧版工具冷备份，或将已停用的旧目录私下归档。备份含凭据和密钥，不上传，也不导入 CashSolo。
2. Windows 使用旧版卸载程序，询问是否删除数据时选择“否”。确认 BCHMiningCore、BCHMiningWeb 和 BCHMiningStack-LAN 已移除。Debian 用包管理器移除旧包 bitcoincash-mining-stack，保留所需数据。确认旧服务已退出，所用端口已释放。
3. 按 [README](readme/README.zh-CN.md#安装与初始化) 安装 CashSolo。管理员 PowerShell 运行 `& "$env:ProgramFiles\CashSolo\cashsolo.exe" admin setup-token`，Debian 运行 `sudo cashsolo admin setup-token`。重新设置管理员、节点与矿机参数，核对网络和收款地址。验证通过后再决定是否处理旧归档。

## 从独立代理首次切换

1. 记录当前代理提交、Python 环境、实际 BCHN 网络和版本、RPC 连接参数、监听地址、矿机用户名及固件、难度和防火墙。把旧目录和凭据离线保管。不要复制正在使用的数据库文件。
2. 保留已验证部署，先在隔离主机或其他端口测试。不要让两台服务抢同一端口。旧版每个连接的 JSON 没有可靠的网络和持久身份，不能自动变成历史统计。第一版从空历史开始。
3. 新版不读取源码常量、环境中的默认 payout 或旧代理密码。逐台确认地址和网络，原来依赖回退的设备必须改成有效的地址。旧版主脚本难度 2048，新产品向导初始 4096、最低 1024，可在灰度时填入原值对照。
4. 先在 Regtest / Chipnet 检查 coinbase、有效与无效 Share、断线重连和重组。然后停止旧脚本，改一台设备的地址做灰度。观察配置 revision、状态、拒绝率和端口，记录回退方案。主网切换前完成全部硬件及目标版本验收。
5. v1 的生产入口统一为 cashsolo。Public 旧 plugin 查询、actions、logs、WebSocket 与 runtime_status.json 的接口不再使用。改用 /api/v1/pool、/api/v1/address/{address}。地址分页每页 1–100，游标绑定网络和地址，在线次序或历史更新时翻页可能看到移动的数据，刷新从首页重新取。Web 离线时健康的矿工不受影响。

## 目录与服务

| 用途 | Debian | Windows |
|---|---|---|
| 只读程序 | /opt/cashsolo | %ProgramFiles%\CashSolo |
| 数据根 | /var/lib/cashsolo | %ProgramData%\CashSolo |
| bootstrap.toml | /etc/cashsolo | 数据根下 shared |
| control.key | 数据根下 shared | 数据根下 shared |
| runtime_status.json | /run/cashsolo | 数据根下 runtime |

Debian 的 /usr/bin/cashsolo 指向 /opt/cashsolo/cashsolo，许可位于 /usr/share/doc/cashsolo/。cashsolo-core.service 和 cashsolo-web.service 分别使用 cashsolo-core 和 cashsolo-web 账户，IPC 组为 cashsolo-ipc。Windows 服务为 CashSoloCore、CashSoloWeb。

两个账户分别拥有 core 和 web。秘密仅管理员和服务身份可读。SQLite 必须位于本地文件系统。不要把 shared 变成 Web 静态目录。仅在两服务停止后由管理员修改 bootstrap.toml，两项 host 必须是 127.0.0.1，端口不得重复。改变默认端口后更新快捷方式和 SSH 转发。

## CashSolo 同名升级、备份与回滚

以下操作只适用于已经安装 CashSolo 的系统及其对应版本的备份。

记录版本、网络、revision、期望运行状态、管理员登录、最高难度与区块数。Linux 执行 `sudo systemctl stop cashsolo-web cashsolo-core`，Windows 从提升的 PowerShell 执行 `Stop-Service CashSoloWeb,CashSoloCore`。仅停止 Engine 无法进行冷备。避免同时执行密码维护。

用管理员权限执行 `cashsolo backup --out PATH`，Windows 以安装目录下的 exe 绝对路径调用。指定尚不存在的目录，父目录应只允许管理员写入。生成 manifest.json、core.db、stats.db、web.db、bootstrap.toml 与 control.key。确认退出码 0、五个文件大小和 SHA256，保存到受控的加密介质。缺少完整清单的目录不能恢复。建议先在一次性 VM 演练。

使用新 DEB 覆盖安装或运行新 Windows Setup。不要卸载后清理数据。保留被禁用的服务策略，按原策略启动。检查 status、systemd 日志或 SCM 日志、Admin 访问、账户、配置、旧 Worker、区块记录及端口。IBD 和主动 Stop 均可能是预期状态。遇到 NEWER_SCHEMA 不要强行打开。

恢复必须离线，允许损失备份后的增量前先保留新数据的独立备份。选配套的 CashSolo 安装包和同名产品备份，在隔离环境安装对应版本并停两服务。检查备份为本机可信目录，只允许上述固定文件，拒绝符号链接、重解析点、硬链接和外部路径。以清单逐一核对摘要、schema 版本、SQLite integrity_check 和 foreign_key_check。将原数据库连同 -wal/-shm 移到单独受限目录；备份中的三个独立数据库不应复用旧 WAL。将每个文件先复制到其目标目录的临时名称，恢复原属主和 ACL，再在同一卷原子重命名。全部文件就绪前保持两服务停止。Linux DB 模式 0600，core、stats 归 cashsolo-core，web 归 cashsolo-web，bootstrap 和 key 为 root:cashsolo-ipc 0640。Windows 恢复安装器分配的独立服务目录 ACL，core 目录对应 NT SERVICE\CashSoloCore，web 目录对应 NT SERVICE\CashSoloWeb，禁止普通用户读取。若任一步失败，恢复刚移出的整套数据。启动后对照升级前记录并轮换管理密码。退到无数据库的旧脚本只恢复最初保存的旧环境和矿机配置，不能用旧程序读取新 DB。

退出码 0 成功、2 参数、3 权限或配置、4 服务或端口、5 操作失败。密码丢失使用提升权限的交互式 admin reset-password，PENDING 身份随后继续设置。

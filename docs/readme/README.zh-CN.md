<p align="center">
  <img src="../../docs/assets/cashsolo.png" width="512" alt="CashSolo">
</p>

<p align="center">
  <a href="../../README.md"><kbd>&nbsp;English&nbsp;</kbd></a>
  <a href="README.fr.md"><kbd>&nbsp;Français&nbsp;</kbd></a>
  <a href="README.de.md"><kbd>&nbsp;Deutsch&nbsp;</kbd></a>
  <a href="README.ja.md"><kbd>&nbsp;日本語&nbsp;</kbd></a>
  <strong>简体中文</strong>
</p>

# CashSolo v1.0.0 · PRE-RELEASE

在可信局域网内搭建自己的 **Bitcoin Cash 独立挖矿服务器**。CashSolo 从你的 Bitcoin Cash Node（BCHN）获取区块模板，通过 Stratum V1 向 ASIC 矿机分发任务，并向节点提交候选区块。矿机填写的 BCH 地址决定区块收益归属，无需向 CashSolo 提供钱包或私钥。

[下载安装](#安装与初始化) · [首次设置](#首次设置) · [连接矿机](#连接-asic-矿机) · [服务排查](#服务排查) · [卸载](#卸载) · [源码构建](#从源码构建)

> **预发布版本。** [三平台自动化验收](https://github.com/wenzongzhi/cashsolo/actions/runs/52137050783)已通过。维护者也已在本地 Windows 电脑安装，并确认 ASIC 连接、RPC 和 Stratum 通信正常。Chipnet 和 72 小时硬件测试仍待验收。不要覆盖现有主网部署。

## 安装与初始化

**已安装旧名称的预发布包？** 请先按[全新安装指南](../migration.md)操作。两个 Windows 安装器共用 AppId。按需将旧数据私下归档，用旧版卸载程序移除旧服务，确认端口已释放，再安装并重新初始化。CashSolo 不会导入或删除旧数据。

1. 单独安装并同步 [BCHN](https://bitcoincashnode.org/en/download)。在节点启用 server，只允许 CashSolo 主机访问 RPC。RPC 和 Stratum V1 采用明文传输，仅用于回环、可信私网或加密隧道。
2. 打开一次受信任且成功的 [Package pre-release 运行记录](https://github.com/wenzongzhi/cashsolo/actions/workflows/release.yml)。在 **Artifacts** 下下载对应平台的 ZIP 并解压。必要时先登录 GitHub。若产物已过期，可[从源码构建](#从源码构建)。
3. 对照可信构建记录中的 SHA256 校验解压后的安装包。ZIP 本身的哈希不同。保留同批次的安装包、`.sha256` 和 `.json`。

| 平台 | 下载项 | 安装包 |
|---|---|---|
| Windows x64 | `windows` | `cashsolo_1.0.0_windows_x64.exe` |
| Debian 12 x86-64 | `amd64` | `cashsolo_1.0.0_amd64.deb` |
| Debian 12 ARM64 | `arm64` | `cashsolo_1.0.0_arm64.deb` |

### Windows x64

在解压目录打开 Windows PowerShell，执行以下命令。两份哈希应一致，忽略大小写。

```powershell
Get-FileHash .\cashsolo_1.0.0_windows_x64.exe -Algorithm SHA256
Get-Content .\cashsolo_1.0.0_windows_x64.sha256
```

从文件资源管理器以管理员身份运行安装包。当前 EXE 未签名，SmartScreen 可能提示警告。可选 LAN 规则只允许专用网络中本地子网的设备访问 TCP 3333、8000。更改端口后请手动调整规则。不要把管理或控制端口映射到公网。

以**管理员身份**打开 Windows PowerShell，生成一次性初始化代码。

```powershell
& "$env:ProgramFiles\CashSolo\cashsolo.exe" admin setup-token
```

### Debian 12

在解压目录运行。使用与 `dpkg --print-architecture` 输出一致的安装包。Debian 13 和 Raspberry Pi OS 仍需单独实测。

```sh
arch=$(dpkg --print-architecture)
sha256sum --check "cashsolo_1.0.0_${arch}.sha256" &&
  sudo apt install "./cashsolo_1.0.0_${arch}.deb"
```

安装成功后在服务器上生成初始化代码。

```sh
sudo cashsolo admin setup-token
```

若服务器在远端，在操作员电脑上建立 SSH 隧道并保持窗口打开。替换 `user@server`。如果自定义了管理端口，同时调整两端端口。

```sh
ssh -N -L 8001:127.0.0.1:8001 user@server
```

## 首次设置

1. 在本机或通过隧道打开[管理页](http://127.0.0.1:8001/)。首次访问进入 `/admin/setup`。在 15 分钟内填写上一步生成的 **Setup Code**，设置 12–256 个字符的密码。重新生成会使旧代码失效，已有管理员不能用此代码覆盖。
2. 选择网络，填写 BCHN 主机名或 IPv4、RPC 端口及凭据。点击 **Test connection** 检查实际链和区块模板。若节点明确处于初始区块下载阶段，可完成初始化后等待同步。其他错误请先排除。
3. 设置 Stratum 监听地址、连接上限和公开页端口。展示地址填矿机能访问的地址，如 `miner.lan:3333`。只向可信设备开放公开页和 Stratum 端口。
4. 点击 **Create administrator and apply**。如果创建账户后中断，登录即可继续。修改挖矿或节点设置会中断矿机连接，单独修改展示地址不会。手动停止后重启仍保持停止，点击 **Start** 恢复。

| 网络 | RPC | Stratum | CashAddr 前缀 |
|---|---:|---:|---|
| mainnet | 8332 | 3333 | `bitcoincash` |
| testnet4 | 28332 | 3334 | `bchtest` |
| scalenet | 38332 | 3335 | `bchtest` |
| chipnet | 48332 | 3336 | `bchtest` |
| regtest | 18443 | 3337 | `bchreg` |

## 连接 ASIC 矿机

把以下示例中的主机、端口和地址换成实际值。收款地址必须与所选网络匹配。

| 矿机设置 | 示例 |
|---|---|
| 矿池 URL | `stratum+tcp://miner.lan:3333` |
| 用户名 | `<BCH-address>.NerdQaxe-01` |
| 密码 | `x` |

地址决定 Coinbase 收益。没有默认收款地址，无需注册矿工账户，非法地址会被拒绝。Worker 后缀可省略，填写时限 1–64 个 ASCII 字母、数字、点、连字符或下划线。

打开[本机公开页](http://127.0.0.1:8000/)，或在局域网访问 `http://miner.lan:8000`。知道地址的人无需登录即可查询对应矿机。支持完整 CashAddr、无前缀 CashAddr 和等价的 Legacy 地址。同一地址下的同名 Worker 会合并统计。

页面每 2 秒刷新。实时算力按在线会话的有效 Share 分配难度和滚动窗口估算。离线时实时信息标为未知，历史记录不能证明私钥归属。

## 服务排查

若管理页无法打开，先确认[本机地址](http://127.0.0.1:8001/)、服务状态和端口占用。Windows 两个服务都应显示 `Running`。也可以从开始菜单选择 **CashSolo → Admin Console**。

```powershell
Get-Service CashSoloCore,CashSoloWeb
& "$env:ProgramFiles\CashSolo\cashsolo.exe" status
```

查看 `%ProgramFiles%\CashSolo\service-install.log` 和 `%ProgramData%\CashSolo\logs`。Debian 用以下命令检查服务和日志。

```sh
sudo systemctl status cashsolo-core cashsolo-web
sudo journalctl -u cashsolo-core -u cashsolo-web -n 100
sudo cashsolo status
```

### 运维与备份

`--help` · `--version` · `status` · `core` · `web` · `self-test` · `admin setup-token` · `admin reset-password` · `backup --out PATH`

维护命令需要管理员权限。Windows 使用上文的 `cashsolo.exe` 完整路径。`admin reset-password` 会交互式重置密码并撤销所有会话。管理页可查看近期审计记录。

今后进行 **CashSolo 同名升级**时，先停止两个服务，执行 `cashsolo backup --out PATH`。在产品数据目录之外、访问受限的目录中指定尚不存在的新路径。备份含密钥和明文 RPC 凭据，禁止上传。同名升级保留数据，详见[备份与恢复](../migration.md)。

### 卸载

- **Windows** — 进入“设置 → 应用 → 已安装的应用 → CashSolo → 卸载”，或从开始菜单选择 **Uninstall CashSolo**，也可运行 `%ProgramFiles%\CashSolo\unins000.exe`。询问是否删除数据时选“否”保留。选“是”会永久删除 `%ProgramData%\CashSolo` 及其中的备份。静默卸载默认保留数据。
- **Debian** — `sudo apt remove cashsolo` 保留数据。`sudo apt purge cashsolo` 永久删除产品数据、配置和产品目录内的备份。

## 从源码构建

### Windows 本地构建

准备 Git、带 `py` 启动器的 **64 位 Python 3.12**，用普通用户打开 64 位 Windows PowerShell 5.1。首次构建需要联网，无需预装 WinSW、Inno Setup、PyInstaller 或 BCHN。

**1. 获取源码。** 如果当前目录已有 `packaging` 和 `requirements.lock`，直接进行第 2 步。若默认分支尚无 Windows 构建脚本，下面的命令会切换至产品开发分支。

```powershell
git clone https://github.com/wenzongzhi/cashsolo.git
Set-Location .\cashsolo
if (-not (Test-Path .\packaging\build_windows.ps1)) {
    git switch codex/product-v1
}
```

**2. 在同一窗口构建。** 同名产物会被覆盖，需要保留旧包时请用新目录。脚本校验锁定的核心、安装依赖、运行回归测试、生成程序并自检，不会安装或启动系统服务。

```powershell
py -3.12 -m venv .venv
if ($LASTEXITCODE -ne 0) { throw "Python 3.12 venv failed" }
$env:Path = "$PWD\.venv\Scripts;$env:Path"
$env:PYTEST_DEBUG_TEMPROOT = "$PWD\.work"
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\packaging\build_windows.ps1
if ($LASTEXITCODE -ne 0) { throw "Windows build failed" }
```

虚拟环境仅对当前窗口和子进程生效。pytest 使用 `.work` 保存临时文件，执行策略仅对本次构建进程生效。后续可以复用 `.venv` 和 `.work`。

**3. 使用 `dist\cashsolo_1.0.0_windows_x64.exe`。** 在 `dist` 目录按[上文](#windows-x64)校验哈希。`dist\cashsolo\` 内的 EXE 依赖整个目录，不可单独分发。`start.bat` 是开发入口。`packaging\test_windows.ps1` 会实际安装和卸载服务，仅可在可丢弃的干净虚拟机运行。

<details>
<summary>找不到 py 或需要提前准备构建工具</summary>

运行 `python --version` 和 `python -c "import struct; print(struct.calcsize('P') * 8)"`。如果是 64 位 Python 3.12，可改用 `python -m venv .venv`。

[构建脚本](../../packaging/build_windows.ps1)会自动下载并校验以下工具。需要预下载时，按表中路径保存原文件。将 NuGet 包直接改名，无需手动解压。脚本会解压并验证编译器签名。

| 下载文件 | 相对于仓库根目录的路径 |
|---|---|
| [WinSW 2.12.0 x64](https://github.com/winsw/winsw/releases/download/v2.12.0/WinSW-x64.exe) | `.work\WinSW-x64.exe` |
| [Tools.InnoSetup 6.4.3](https://api.nuget.org/v3-flatcontainer/tools.innosetup/6.4.3/tools.innosetup.6.4.3.nupkg) | `.work\inno.zip` |

若提示 `Dependency checksum mismatch`，移走损坏的缓存后重试，不要跳过校验。若 pip 失败，请另行检查网络和软件包索引。

</details>

### Debian 构建

在目标架构的 Debian 12 原生环境中准备 Python 3.12、venv、dpkg、Git、file 和 binutils。在仓库根目录执行以下命令。

```sh
python3.12 -m venv .venv
. .venv/bin/activate
bash packaging/build_linux.sh --arch auto
```

在 `dist/` 中取得对应架构的 DEB 和校验文件。安装后无需系统 Python。两个原生构建环境见[打包工作流](../../.github/workflows/release.yml)。

## 架构与文档

| 进程 | 默认端点 | 数据 |
|---|---|---|
| Core | Stratum `0.0.0.0:3333` · 控制 `127.0.0.1:17333` | `core.db`、`stats.db`、原子快照 |
| Web | 管理 `127.0.0.1:8001` · 公开页 `:8000` | `web.db`、通过认证访问 Core API |

独立 Stratum 引擎处理连接、任务、Share 和候选区块提交。SQLite 仅用于产品集成层。停止 Web 不会停止 Core。管理页不能代理任意命令、文件路径或 RPC。随附的 `python-service-dashboard` 只用于读取旧版状态文件，须保持私有并与生产公开页分开。

[开发和 OpenAPI](../development.md) · [设计调整](../design-adjustments.md) · [历史测试报告](../test-report.md) · [硬件验收](../hardware.md)

[Apache-2.0](../../LICENSE) · 发行清单包含核心提交、依赖摘要和第三方声明。

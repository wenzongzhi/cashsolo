# CashSolo 源码开发与测试

如果只需要生成 Windows 安装包，直接按 [README 的 Windows 本地构建步骤](readme/README.zh-CN.md#windows-本地构建) 操作。构建脚本会自动执行依赖安装、核心和产品回归、冻结程序自检。

## 准备源码环境

在仓库根目录使用独立的 CPython 3.12 虚拟环境，CI 使用 3.12.10。Windows 可复用构建时创建的环境。在每个新的 PowerShell 窗口执行以下命令，首次创建后可跳过首行。

```powershell
py -3.12 -m venv .venv
$env:Path = "$PWD\.venv\Scripts;$env:Path"
$env:PYTHONPATH = "$PWD\src;$PWD\.work\core;$PWD\.work\core\test"
$env:PYTEST_DEBUG_TEMPROOT = "$PWD\.work"
```

Linux 使用以下命令。

```sh
python3.12 -m venv .venv
. .venv/bin/activate
export PYTHONPATH="$PWD/src:$PWD/.work/core:$PWD/.work/core/test"
```

仓库附带[核心源码归档](../vendor/bch-stratum-core.zip)和[锁文件](../vendor/core.lock)。以下命令校验核心提交和 SHA256，解压到 `.work/core`，再安装锁定的依赖。无需另行克隆代理或 Dashboard 仓库。

```sh
python scripts/core.py
python -m pip install --only-binary=:all: --require-hashes -r requirements.lock
python -m pip check
```

如果 `.work/core` 与锁定版本不同，先保留本地修改并把该目录移到其他位置，再执行 `python scripts/core.py`。需要在独立环境中编辑核心包时可用 `python -m pip install --no-build-isolation -e .work/core`。

## 回归与接口

```sh
python -m cashsolo --version
python -m cashsolo --help
python -m unittest discover -s .work/core/test -v
python -m pytest -q
python scripts/openapi.py
```

静态检查使用与 CI 相同的 Ruff 和 mypy。

```sh
python -m pip install ruff==0.14.10 mypy==1.18.2
ruff check src scripts tests
mypy --follow-imports=skip --ignore-missing-imports src/cashsolo
```

调试用的 OpenAPI 文件位于 `build/openapi`。另在 `python-service-dashboard` 目录运行 `python -m pytest -q` 可单独验证旧状态文件适配器。

## 从源码运行

开发进程使用独立目录 `.work/dev`。不要指向生产数据目录。已有安装版占用默认端口时，请在独立环境调试。先从根目录运行一次初始化。

```sh
python -m cashsolo --dev-dir .work/dev initialize
```

使用两个已准备好上述环境的终端，分别运行一条命令。按 Ctrl+C 可结束对应进程。

```sh
python -m cashsolo --dev-dir .work/dev core
python -m cashsolo --dev-dir .work/dev web
```

首次配置时在第三个终端执行 `python -m cashsolo --dev-dir .work/dev admin setup-token`。一次性代码仅供本机输入，请勿写入日志。

Windows 的 `start.bat` 和 `start.ps1` 可在开发环境准备好后启动两个后台进程并打印 PID。仅使用本仓库随附的启动脚本。

## 其他验证与发布

* 安装 Chrome 和 Playwright 1.56.0 后，执行 `python tests/browser_e2e.py`。
* 已有独立 BCHN 二进制时执行 `python tests/regtest.py /path/to/bitcoind --latency`，脚本只启动临时 Regtest 节点。
* Windows 安装验收脚本 `packaging/test_windows.ps1` 会实际安装、重启和卸载服务，仅限干净的一次性虚拟机。另在干净的 Windows VM 中以管理员身份运行 `.\packaging\test_windows.ps1 -TestLan`，可检查首次安装默认不开放 LAN、第二轮显式选择 LAN 后的规则范围与卸载清理。
* 所有 PR 在创建、更新提交或重新打开时运行 [CI](../.github/workflows/ci.yml)。普通开发分支和普通标签的 push 也运行 CI。直接推送到 `main` 或 `master` 不触发工作流。
* 向 `codex/product-v1` 推送或推送匹配 `v*.*.*` 的标签时，由[打包工作流](../.github/workflows/release.yml)调用一次 CI，再在 Windows x64、Debian amd64 和 arm64 构建并测试安装包。普通 CI 不重复处理这些 push。PR 更新和分支推送是两个独立事件。
* 打包工作流进入默认分支后，也可从 Actions 手动运行。只有受保护的版本标签匹配项目版本，且三组构建、安装和产物校验通过时，才会创建预发布草稿。未完成硬件验收前不正式发布。

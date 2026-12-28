<p align="center">
  <img src="docs/assets/cashsolo.png" width="512" alt="CashSolo">
</p>

<p align="center">
  <strong>English</strong>
  <a href="docs/readme/README.fr.md"><kbd>&nbsp;Français&nbsp;</kbd></a>
  <a href="docs/readme/README.de.md"><kbd>&nbsp;Deutsch&nbsp;</kbd></a>
  <a href="docs/readme/README.ja.md"><kbd>&nbsp;日本語&nbsp;</kbd></a>
  <a href="docs/readme/README.zh-CN.md"><kbd>&nbsp;简体中文&nbsp;</kbd></a>
</p>

# CashSolo v1.0.0 · PRE-RELEASE

Run a **Bitcoin Cash solo mining server** on a trusted LAN. CashSolo gets block templates from your Bitcoin Cash Node (BCHN), serves jobs to ASICs over Stratum V1 and submits candidate blocks. Each miner's BCH address determines its block payout. CashSolo needs no wallet or private key.

[Install](#install) · [Set up](#first-setup) · [Connect an ASIC](#connect-an-asic) · [Troubleshoot](#service-checks) · [Uninstall](#uninstall) · [Build from source](#build-from-source)

> **Pre-release.** [Three-platform CI](https://github.com/wenzongzhi/cashsolo/actions/runs/52137050783) passed. The maintainer also installed the Windows build on a PC and confirmed ASIC connectivity, RPC and Stratum communication. Chipnet and the 72-hour hardware test remain open. Keep your current mainnet deployment intact.

## Install

**Coming from a package with the old product name?** Follow the [clean install guide](docs/migration.md) first. The Windows installers share an AppId. Archive old data privately if needed, use the old uninstaller, and check that the old services and ports are free. Start fresh. CashSolo does not import or delete old data.

1. Install and sync [BCHN](https://bitcoincashnode.org/en/download) separately. Enable server mode and restrict RPC access to the CashSolo host. RPC and Stratum V1 carry plaintext. Use loopback, a trusted private network or an encrypted tunnel.
2. Open a **successful**, trusted [Package pre-release run](https://github.com/wenzongzhi/cashsolo/actions/workflows/release.yml). Under **Artifacts**, download and extract the ZIP for your platform. Sign in to GitHub if prompted. If the artifact expired, [build locally](#build-from-source).
3. Check the extracted installer against the SHA256 from the trusted run. The ZIP has a different digest. Keep the package, `.sha256` and `.json` from the same build together.

| Platform | Artifact | Installer |
|---|---|---|
| Windows x64 | `windows` | `cashsolo_1.0.0_windows_x64.exe` |
| Debian 12 x86-64 | `amd64` | `cashsolo_1.0.0_amd64.deb` |
| Debian 12 ARM64 | `arm64` | `cashsolo_1.0.0_arm64.deb` |

### Windows x64

In the extracted folder, run these commands in Windows PowerShell. The hashes must match, ignoring case.

```powershell
Get-FileHash .\cashsolo_1.0.0_windows_x64.exe -Algorithm SHA256
Get-Content .\cashsolo_1.0.0_windows_x64.sha256
```

Open the EXE from File Explorer as administrator. The installer is unsigned and SmartScreen may warn you. The optional LAN rule allows TCP 3333 and 8000 only on Private networks from the local subnet. Adjust the rule manually if you change ports. Keep admin and control ports private.

In an **elevated Windows PowerShell** window, generate the setup code.

```powershell
& "$env:ProgramFiles\CashSolo\cashsolo.exe" admin setup-token
```

### Debian 12

Run in the extracted folder. Use the package matching `dpkg --print-architecture`. Debian 13 and Raspberry Pi OS still need separate validation.

```sh
arch=$(dpkg --print-architecture)
sha256sum --check "cashsolo_1.0.0_${arch}.sha256" &&
  sudo apt install "./cashsolo_1.0.0_${arch}.deb"
```

After installation, generate the code on the server.

```sh
sudo cashsolo admin setup-token
```

For a remote server, run this tunnel on your workstation and leave it open. Replace `user@server` and adjust both ports if you changed the admin port.

```sh
ssh -N -L 8001:127.0.0.1:8001 user@server
```

## First setup

1. Open [Admin Console](http://127.0.0.1:8001/) on the host or through the tunnel. The first visit opens `/admin/setup`. Enter the one-time **Setup Code** within 15 minutes and choose a 12–256 character password. A new code invalidates the previous one. An existing administrator cannot be replaced with a setup code.
2. Choose the network. Enter the BCHN hostname or IPv4 address, RPC port and credentials. **Test connection** checks the chain and block template. If BCHN reports initial block download, you can finish setup and wait for sync. Correct any other errors before proceeding.
3. Set the Stratum listener, connection limit and public dashboard port. Advertise an address the ASIC can reach, such as `miner.lan:3333`. Allow only trusted devices to reach the public and Stratum ports.
4. Select **Create administrator and apply**. If interrupted after the account is created, sign in and continue. Applying mining or node settings disconnects miners. Changing just the advertised address does not. A manual stop persists across restarts until you choose **Start**.

| Network | RPC | Stratum | CashAddr prefix |
|---|---:|---:|---|
| mainnet | 8332 | 3333 | `bitcoincash` |
| testnet4 | 28332 | 3334 | `bchtest` |
| scalenet | 38332 | 3335 | `bchtest` |
| chipnet | 48332 | 3336 | `bchtest` |
| regtest | 18443 | 3337 | `bchreg` |

## Connect an ASIC

Replace the host, port and address with your own. Use a valid payout address for the selected network.

| ASIC field | Example |
|---|---|
| Pool URL | `stratum+tcp://miner.lan:3333` |
| Username | `<BCH-address>.NerdQaxe-01` |
| Password | `x` |

The address selects the coinbase payout. There is no fallback address or miner registration. Invalid addresses are rejected. The optional worker suffix accepts 1–64 ASCII letters, digits, dots, hyphens or underscores.

Open the [local dashboard](http://127.0.0.1:8000/) or `http://miner.lan:8000` from the LAN. Anyone who knows the address can look up workers without signing in. Enter a full CashAddr, a CashAddr without its prefix or the equivalent legacy address. Workers with the same name under that address are grouped.

The dashboard refreshes every two seconds. Live hashrate uses the assigned difficulty of valid shares from online sessions over a rolling window. Offline values are unknown. History does not prove ownership of a private key.

## Service checks

If the admin page will not open, check [the local URL](http://127.0.0.1:8001/), service status and port conflicts. On Windows both services should show `Running`. The Start menu also has **CashSolo → Admin Console**.

```powershell
Get-Service CashSoloCore,CashSoloWeb
& "$env:ProgramFiles\CashSolo\cashsolo.exe" status
```

Check `%ProgramFiles%\CashSolo\service-install.log` and `%ProgramData%\CashSolo\logs`. On Debian use the journal.

```sh
sudo systemctl status cashsolo-core cashsolo-web
sudo journalctl -u cashsolo-core -u cashsolo-web -n 100
sudo cashsolo status
```

### Maintenance and backups

`--help` · `--version` · `status` · `core` · `web` · `self-test` · `admin setup-token` · `admin reset-password` · `backup --out PATH`

Run maintenance commands with administrator privileges. On Windows use the full path to `cashsolo.exe` shown above. `admin reset-password` prompts for a password and revokes all sessions. The console shows recent audit events.

For **CashSolo-to-CashSolo upgrades**, stop both services and run `cashsolo backup --out PATH` with a new destination in a restricted directory. Keep it outside the product data directory. Backups contain keys and plaintext RPC credentials. Never upload them. Same-name upgrades preserve data. See [backup and restore](docs/migration.md).

### Uninstall

- **Windows** — Choose **Settings → Apps → Installed apps → CashSolo → Uninstall**, use **Uninstall CashSolo** in the Start menu or run `%ProgramFiles%\CashSolo\unins000.exe`. Choose **No** to keep data. **Yes** permanently deletes `%ProgramData%\CashSolo` including backups inside it. Silent uninstall retains data.
- **Debian** — `sudo apt remove cashsolo` retains data. `sudo apt purge cashsolo` permanently removes product data, configuration and any backups inside the product directories.

## Build from source

### Windows build

Use Git, **64-bit Python 3.12** with the `py` launcher and 64-bit Windows PowerShell 5.1. A normal user account is enough. The first build needs the internet. WinSW, Inno Setup, PyInstaller and BCHN require no manual installation for this build.

**1. Get the source.** Skip this step if your checkout already contains `packaging` and `requirements.lock`. The fallback selects the product branch if the default branch still lacks the Windows builder.

```powershell
git clone https://github.com/wenzongzhi/cashsolo.git
Set-Location .\cashsolo
if (-not (Test-Path .\packaging\build_windows.ps1)) {
    git switch codex/product-v1
}
```

**2. Build** in the same window. Use a fresh directory to keep older packages. The script checks the pinned core, installs locked dependencies, runs tests, builds the executable and checks it. It does not install or start services.

```powershell
py -3.12 -m venv .venv
if ($LASTEXITCODE -ne 0) { throw "Python 3.12 venv failed" }
$env:Path = "$PWD\.venv\Scripts;$env:Path"
$env:PYTEST_DEBUG_TEMPROOT = "$PWD\.work"
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\packaging\build_windows.ps1
if ($LASTEXITCODE -ne 0) { throw "Windows build failed" }
```

The environment applies to this shell and its children. Pytest uses `.work` for temporary files. The execution policy applies only to the build process. You can reuse `.venv` and `.work`.

**3. Use `dist\cashsolo_1.0.0_windows_x64.exe`** and verify its hash from `dist` as described [above](#windows-x64). The EXE inside `dist\cashsolo\` needs its bundled files. `start.bat` is for development. Run `packaging\test_windows.ps1` only in a clean, disposable VM because it installs and removes services.

<details>
<summary>Missing Python launcher or build tools</summary>

If `py` is missing, check `python --version` and `python -c "import struct; print(struct.calcsize('P') * 8)"`. For 64-bit Python 3.12, use `python -m venv .venv` instead.

The [build script](packaging/build_windows.ps1) downloads and verifies these tools. To prefetch them, save the original files at the paths below. Rename the NuGet file without unpacking it. The script extracts it and verifies the compiler signature.

| Download | Path relative to repository root |
|---|---|
| [WinSW 2.12.0 x64](https://github.com/winsw/winsw/releases/download/v2.12.0/WinSW-x64.exe) | `.work\WinSW-x64.exe` |
| [Tools.InnoSetup 6.4.3](https://api.nuget.org/v3-flatcontainer/tools.innosetup/6.4.3/tools.innosetup.6.4.3.nupkg) | `.work\inno.zip` |

On `Dependency checksum mismatch`, set the damaged cache file aside and retry. Keep verification enabled. If pip fails, check network and package index access separately.

</details>

### Debian build

Build natively for each target on Debian 12 with Python 3.12, venv, dpkg, Git, file and binutils. From the repository root run the following commands.

```sh
python3.12 -m venv .venv
. .venv/bin/activate
bash packaging/build_linux.sh --arch auto
```

Find the matching DEB and digest in `dist/`. The installed application does not require system Python. See the [packaging workflow](.github/workflows/release.yml) for the two native environments.

## Architecture and documentation

| Process | Default endpoints | State |
|---|---|---|
| Core | Stratum `0.0.0.0:3333` · control `127.0.0.1:17333` | `core.db`, `stats.db`, atomic snapshot |
| Web | Admin `127.0.0.1:8001` · dashboard `:8000` | `web.db`, authenticated Core API |

The independent Stratum engine handles connections, jobs, shares and block submissions. SQLite belongs to the product integration layer. Stopping Web leaves Core running. Admin cannot proxy arbitrary commands, file paths or RPC calls. The bundled `python-service-dashboard` only reads older status files. Keep it private and separate from the production dashboard.

The following engineering notes are in Simplified Chinese. [Development and OpenAPI](docs/development.md) · [Design decisions](docs/design-adjustments.md) · [Test history](docs/test-report.md) · [Hardware validation](docs/hardware.md).

[Apache-2.0](LICENSE) · The distribution includes the core revision, dependency digest and third-party notices.

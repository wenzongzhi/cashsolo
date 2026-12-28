<p align="center">
  <img src="../../docs/assets/cashsolo.png" width="512" alt="CashSolo">
</p>

<p align="center">
  <a href="../../README.md"><kbd>&nbsp;English&nbsp;</kbd></a>
  <a href="README.fr.md"><kbd>&nbsp;Français&nbsp;</kbd></a>
  <a href="README.de.md"><kbd>&nbsp;Deutsch&nbsp;</kbd></a>
  <strong>日本語</strong>
  <a href="README.zh-CN.md"><kbd>&nbsp;简体中文&nbsp;</kbd></a>
</p>

# CashSolo v1.0.0 · PRE-RELEASE

信頼できる LAN で **Bitcoin Cash のソロマイニングサーバー**を運用できます。CashSolo は手元の Bitcoin Cash Node（BCHN）からブロックテンプレートを取得し、Stratum V1 で ASIC にジョブを配信して、候補ブロックをノードに提出します。報酬の受取先は各マイナーが指定した BCH アドレスです。CashSolo にウォレットや秘密鍵を渡す必要はありません。

[インストール](#インストール) · [初期設定](#初期設定) · [ASIC の接続](#asic-の接続) · [動作確認](#サービスの確認) · [アンインストール](#アンインストール) · [ビルド](#ソースからビルドする)

> **プレリリース版です。** [3 プラットフォームの自動テスト](https://github.com/wenzongzhi/cashsolo/actions/runs/52137050783)に合格しました。メンテナーは Windows PC へのインストール、ASIC の接続、RPC と Stratum の通信も確認しています。Chipnet と実機での 72 時間連続試験は未実施です。稼働中のメインネット環境には上書きしないでください。

## インストール

**旧製品名のプレリリース版をお使いの場合**は、先に[クリーンインストール手順](../migration.md)を確認してください。Windows 版は新旧で同じ AppId を使用します。必要なデータを非公開の場所に保管し、旧版のアンインストーラーで削除して、旧サービスがなくなりポートが空いたことを確認します。新しい環境で初期設定をやり直してください。CashSolo は旧データの取り込みや削除を行いません。

1. [BCHN](https://bitcoincashnode.org/en/download) を別途インストールして同期します。サーバーモードを有効にし、RPC への接続を CashSolo ホストに限定します。RPC と Stratum V1 は平文で通信するため、ループバック、信頼できるプライベートネットワーク、暗号化したトンネルのいずれかを使用してください。
2. 信頼できる [Package pre-release の実行結果](https://github.com/wenzongzhi/cashsolo/actions/workflows/release.yml)から、成功した実行を開きます。**Artifacts** で対象環境の ZIP をダウンロードして展開します。必要に応じて GitHub にログインしてください。保存期限を過ぎた場合は[自分でビルド](#ソースからビルドする)できます。
3. 展開したインストーラーの SHA256 を信頼できる実行ログの値と照合します。ZIP 自体のハッシュは異なります。同じビルドのパッケージ、`.sha256`、`.json` をまとめて保管してください。

| 環境 | ダウンロード項目 | インストーラー |
|---|---|---|
| Windows x64 | `windows` | `cashsolo_1.0.0_windows_x64.exe` |
| Debian 12 x86-64 | `amd64` | `cashsolo_1.0.0_amd64.deb` |
| Debian 12 ARM64 | `arm64` | `cashsolo_1.0.0_arm64.deb` |

### Windows x64

展開したフォルダーで Windows PowerShell を開きます。次の 2 つのハッシュが大文字と小文字の違いを除いて一致することを確認します。

```powershell
Get-FileHash .\cashsolo_1.0.0_windows_x64.exe -Algorithm SHA256
Get-Content .\cashsolo_1.0.0_windows_x64.sha256
```

エクスプローラーから EXE を管理者として実行します。インストーラーは未署名のため SmartScreen が警告する場合があります。オプションの LAN ルールは、プライベートネットワーク上のローカルサブネットから TCP 3333 と 8000 へのアクセスだけを許可します。ポートを変更した場合はルールも手動で調整してください。管理用と制御用のポートはインターネットに公開しないでください。

**管理者として起動した Windows PowerShell** で初期設定コードを発行します。

```powershell
& "$env:ProgramFiles\CashSolo\cashsolo.exe" admin setup-token
```

### Debian 12

展開先で実行します。`dpkg --print-architecture` の結果に合ったパッケージを使用してください。Debian 13 と Raspberry Pi OS での動作は別途検証が必要です。

```sh
arch=$(dpkg --print-architecture)
sha256sum --check "cashsolo_1.0.0_${arch}.sha256" &&
  sudo apt install "./cashsolo_1.0.0_${arch}.deb"
```

インストール後、サーバー上でコードを発行します。

```sh
sudo cashsolo admin setup-token
```

リモートサーバーを使う場合は、操作する PC で次のトンネルを開いたままにします。`user@server` を置き換え、管理ポートを変更した場合は両方のポート指定を合わせてください。

```sh
ssh -N -L 8001:127.0.0.1:8001 user@server
```

## 初期設定

1. サーバー上またはトンネル経由で[管理画面](http://127.0.0.1:8001/)を開きます。初回は `/admin/setup` に移動します。先ほど発行した使い捨ての **Setup Code** を 15 分以内に入力し、12～256 文字のパスワードを設定します。再発行すると前のコードは失効します。このコードで既存の管理者を置き換えることはできません。
2. ネットワークを選び、BCHN のホスト名または IPv4 アドレス、RPC ポート、認証情報を入力します。**Test connection** でチェーンとブロックテンプレートを確認します。BCHN が初期ブロックダウンロード中の場合は設定を完了して同期を待てます。それ以外のエラーは先に解消してください。
3. Stratum の待ち受けアドレス、最大接続数、公開ダッシュボードのポートを設定します。表示する接続先には `miner.lan:3333` など ASIC から到達できる値を指定します。公開ポートと Stratum ポートへの接続は信頼できる機器に限定してください。
4. **Create administrator and apply** を選択します。アカウント作成後に中断した場合はログインして続行できます。マイニング設定やノード設定を変更するとマイナーの接続が切れます。表示用アドレスだけの変更では切れません。手動停止した場合は再起動後も停止したままです。**Start** で再開します。

| ネットワーク | RPC | Stratum | CashAddr 接頭辞 |
|---|---:|---:|---|
| mainnet | 8332 | 3333 | `bitcoincash` |
| testnet4 | 28332 | 3334 | `bchtest` |
| scalenet | 38332 | 3335 | `bchtest` |
| chipnet | 48332 | 3336 | `bchtest` |
| regtest | 18443 | 3337 | `bchreg` |

## ASIC の接続

ホスト、ポート、アドレスを実際の値に置き換えてください。報酬の受取先には選択したネットワークで有効なアドレスを使用します。

| ASIC の設定項目 | 入力例 |
|---|---|
| プール URL | `stratum+tcp://miner.lan:3333` |
| ユーザー名 | `<BCH-address>.NerdQaxe-01` |
| パスワード | `x` |

このアドレスがコインベース取引の支払先になります。既定の受取先はなく、マイナーの登録も不要です。無効なアドレスは拒否されます。末尾のワーカー名は省略できます。指定する場合は半角英数字、ピリオド、ハイフン、アンダースコアで 1～64 文字です。

[ローカルダッシュボード](http://127.0.0.1:8000/) または LAN 上の `http://miner.lan:8000` を開きます。アドレスを知っている人ならログインせずにワーカーを検索できます。接頭辞付きまたは接頭辞なしの CashAddr、もしくは同じ宛先の Legacy アドレスを入力してください。同じアドレスで同名のワーカーはまとめて集計されます。

表示は 2 秒ごとに更新されます。現在のハッシュレートは、接続中のセッションが直近の一定期間に提出した有効なシェアの割り当て難易度から推定します。オフライン時の現在値は不明です。履歴は秘密鍵の所有を証明するものではありません。

## サービスの確認

管理画面が開かない場合は、[ローカル URL](http://127.0.0.1:8001/)、サービスの状態、ポートの競合を確認します。Windows では両サービスが `Running` なら正常です。スタートメニューの **CashSolo → Admin Console** からも開けます。

```powershell
Get-Service CashSoloCore,CashSoloWeb
& "$env:ProgramFiles\CashSolo\cashsolo.exe" status
```

`%ProgramFiles%\CashSolo\service-install.log` と `%ProgramData%\CashSolo\logs` を確認します。Debian では次のコマンドでログを確認します。

```sh
sudo systemctl status cashsolo-core cashsolo-web
sudo journalctl -u cashsolo-core -u cashsolo-web -n 100
sudo cashsolo status
```

### 保守とバックアップ

`--help` · `--version` · `status` · `core` · `web` · `self-test` · `admin setup-token` · `admin reset-password` · `backup --out PATH`

保守コマンドは管理者権限で実行してください。Windows では上記の `cashsolo.exe` のフルパスを使います。`admin reset-password` は新しいパスワードの入力を求め、すべてのセッションを失効させます。管理画面には最近の監査記録が表示されます。

今後 **CashSolo を同じ製品名のまま更新する場合**は、両サービスを停止し、`cashsolo backup --out PATH` を実行します。製品のデータディレクトリの外にあるアクセス制限付きの場所に、まだ存在しないパスを指定します。バックアップには鍵と平文の RPC 認証情報が含まれます。アップロードしないでください。同名の更新ではデータが保持されます。[バックアップと復元](../migration.md)も参照してください。

### アンインストール

- **Windows** — 「設定 → アプリ → インストールされているアプリ → CashSolo → アンインストール」を選択します。スタートメニューの **Uninstall CashSolo** または `%ProgramFiles%\CashSolo\unins000.exe` も使用できます。データを残す場合は「いいえ」を選びます。「はい」を選ぶと `%ProgramData%\CashSolo` と配下のバックアップが完全に削除されます。サイレントアンインストールではデータが残ります。
- **Debian** — `sudo apt remove cashsolo` ではデータが残ります。`sudo apt purge cashsolo` はデータ、設定、製品ディレクトリ内のバックアップを完全に削除します。

## ソースからビルドする

### Windows でのビルド

Git、`py` ランチャー付きの **64 ビット版 Python 3.12** と 64 ビット版 Windows PowerShell 5.1 を使用します。一般ユーザー権限で構いません。初回はインターネット接続が必要です。WinSW、Inno Setup、PyInstaller、BCHN を事前にインストールする必要はありません。

**1. ソースを取得します。** 手元のディレクトリに `packaging` と `requirements.lock` があれば手順 2 に進みます。既定ブランチに Windows 用ビルドスクリプトがまだない場合、次のコマンドで製品の開発ブランチに切り替わります。

```powershell
git clone https://github.com/wenzongzhi/cashsolo.git
Set-Location .\cashsolo
if (-not (Test-Path .\packaging\build_windows.ps1)) {
    git switch codex/product-v1
}
```

**2. 同じウィンドウでビルドします。** 同名のファイルは上書きされるため、以前のパッケージを残すには新しいディレクトリを使います。スクリプトは固定されたコアを検証し、指定バージョンの依存パッケージをインストールした上で、テスト、実行ファイルの生成、動作確認を行います。サービスのインストールや起動は行いません。

```powershell
py -3.12 -m venv .venv
if ($LASTEXITCODE -ne 0) { throw "Python 3.12 venv failed" }
$env:Path = "$PWD\.venv\Scripts;$env:Path"
$env:PYTEST_DEBUG_TEMPROOT = "$PWD\.work"
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\packaging\build_windows.ps1
if ($LASTEXITCODE -ne 0) { throw "Windows build failed" }
```

環境設定は現在のウィンドウと子プロセスだけに適用されます。pytest の一時ファイルは `.work` に置かれます。実行ポリシーの変更はビルドプロセスだけに適用されます。次回から `.venv` と `.work` を再利用できます。

**3. `dist\cashsolo_1.0.0_windows_x64.exe` を使用します。** `dist` に移動し、[前述の方法](#windows-x64)でハッシュを確認してください。`dist\cashsolo\` の中の EXE は同梱ファイルが必要なため単独で配布できません。`start.bat` は開発用です。`packaging\test_windows.ps1` はサービスを実際にインストールして削除するため、使い捨てのクリーンな仮想マシンだけで実行します。

<details>
<summary>py が見つからない場合や、ツールを事前に用意する場合</summary>

`py` が見つからない場合、`python --version` と `python -c "import struct; print(struct.calcsize('P') * 8)"` を確認します。64 ビット版の Python 3.12 なら `python -m venv .venv` を使用できます。

[ビルドスクリプト](../../packaging/build_windows.ps1)が以下のツールをダウンロードして検証します。事前に用意する場合は元のファイルを表の場所に保存します。NuGet パッケージは展開せず名前だけ変更します。スクリプトが展開し、コンパイラーの署名を検証します。

| ダウンロード | リポジトリのルートからの相対パス |
|---|---|
| [WinSW 2.12.0 x64](https://github.com/winsw/winsw/releases/download/v2.12.0/WinSW-x64.exe) | `.work\WinSW-x64.exe` |
| [Tools.InnoSetup 6.4.3](https://api.nuget.org/v3-flatcontainer/tools.innosetup/6.4.3/tools.innosetup.6.4.3.nupkg) | `.work\inno.zip` |

`Dependency checksum mismatch` が表示されたら、破損したキャッシュを別の場所に移して再試行します。検証は無効にしないでください。pip で失敗した場合はネットワークとパッケージインデックスへの接続を別途確認してください。

</details>

### Debian でのビルド

対象の CPU アーキテクチャごとに、Debian 12 で Python 3.12、venv、dpkg、Git、file、binutils を用意します。リポジトリのルートで次のコマンドを実行します。

```sh
python3.12 -m venv .venv
. .venv/bin/activate
bash packaging/build_linux.sh --arch auto
```

`dist/` に対象の DEB とチェックサムが生成されます。インストール後の実行にシステムの Python は不要です。両環境の詳細は[パッケージ作成ワークフロー](../../.github/workflows/release.yml)を参照してください。

## 構成とドキュメント

| プロセス | 既定の接続先 | データ |
|---|---|---|
| Core | Stratum `0.0.0.0:3333` · 制御 `127.0.0.1:17333` | `core.db`、`stats.db`、アトミックなスナップショット |
| Web | 管理 `127.0.0.1:8001` · 公開画面 `:8000` | `web.db`、認証付き Core API |

独立した Stratum エンジンが接続、ジョブ、シェア、ブロック提出を処理します。SQLite は製品の統合層だけで使用します。Web を停止しても Core は動作を続けます。管理画面は任意のコマンド、ファイルパス、RPC 呼び出しを中継しません。同梱の `python-service-dashboard` は旧形式の状態ファイルの読み取り専用です。外部には公開せず、本番用のダッシュボードと分けてください。

以下の技術資料は簡体字中国語です。[開発と OpenAPI](../development.md) · [設計の経緯](../design-adjustments.md) · [過去のテスト結果](../test-report.md) · [実機検証](../hardware.md)

[Apache-2.0](../../LICENSE) · 配布物にはコアのリビジョン、依存関係のハッシュ、サードパーティーのライセンス表記を含めます。

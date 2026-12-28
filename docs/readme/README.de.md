<p align="center">
  <img src="../../docs/assets/cashsolo.png" width="512" alt="CashSolo">
</p>

<p align="center">
  <a href="../../README.md"><kbd>&nbsp;English&nbsp;</kbd></a>
  <a href="README.fr.md"><kbd>&nbsp;Français&nbsp;</kbd></a>
  <strong>Deutsch</strong>
  <a href="README.ja.md"><kbd>&nbsp;日本語&nbsp;</kbd></a>
  <a href="README.zh-CN.md"><kbd>&nbsp;简体中文&nbsp;</kbd></a>
</p>

# CashSolo v1.0.0 · PRE-RELEASE

Betreibe deinen eigenen **Solo-Mining-Server für Bitcoin Cash** in einem vertrauenswürdigen LAN. CashSolo holt Blockvorlagen von deinem Bitcoin Cash Node (BCHN), verteilt Aufträge per Stratum V1 an ASICs und übermittelt Blockkandidaten. Die BCH-Adresse des jeweiligen Miners bestimmt, wohin die Blockbelohnung geht. CashSolo benötigt weder Wallet noch private Schlüssel.

[Installieren](#installation) · [Einrichten](#ersteinrichtung) · [ASIC verbinden](#asic-verbinden) · [Dienste prüfen](#dienste-prüfen) · [Deinstallieren](#deinstallation) · [Selbst bauen](#aus-dem-quellcode-bauen)

> **Vorabversion.** Die [CI-Tests auf drei Plattformen](https://github.com/wenzongzhi/cashsolo/actions/runs/52137050783) waren erfolgreich. Der Projektbetreuer hat die Windows-Version zudem auf seinem PC installiert und die ASIC-Verbindung sowie die Kommunikation über RPC und Stratum bestätigt. Die Chipnet-Prüfung und der 72-Stunden-Hardwaretest stehen noch aus. Lass deine bestehende Mainnet-Installation unverändert.

## Installation

**Noch eine Vorabversion unter dem alten Produktnamen installiert?** Lies zuerst die [Anleitung zur Neuinstallation](../migration.md). Beide Windows-Installer verwenden dieselbe AppId. Archiviere benötigte Daten geschützt, entferne die alte Version mit ihrem eigenen Deinstallationsprogramm und prüfe, ob die alten Dienste entfernt und die Ports frei sind. Richte CashSolo neu ein. Alte Daten werden weder importiert noch gelöscht.

1. Installiere und synchronisiere [BCHN](https://bitcoincashnode.org/en/download) separat. Aktiviere den Servermodus und beschränke den RPC-Zugriff auf den CashSolo-Rechner. RPC und Stratum V1 übertragen Daten im Klartext. Nutze Loopback, ein vertrauenswürdiges privates Netz oder einen verschlüsselten Tunnel.
2. Öffne einen erfolgreichen, vertrauenswürdigen [Lauf von Package pre-release](https://github.com/wenzongzhi/cashsolo/actions/workflows/release.yml). Lade unter **Artifacts** das ZIP-Archiv für deine Plattform herunter und entpacke es. Melde dich bei Bedarf bei GitHub an. Ist das Artefakt abgelaufen, kannst du [selbst bauen](#aus-dem-quellcode-bauen).
3. Vergleiche den SHA256-Wert des entpackten Installationspakets mit dem Wert aus dem vertrauenswürdigen Lauf. Das ZIP-Archiv hat eine eigene Prüfsumme. Bewahre das Paket zusammen mit den zugehörigen Dateien `.sha256` und `.json` desselben Builds auf.

| Plattform | Artefakt | Installationspaket |
|---|---|---|
| Windows x64 | `windows` | `cashsolo_1.0.0_windows_x64.exe` |
| Debian 12 x86-64 | `amd64` | `cashsolo_1.0.0_amd64.deb` |
| Debian 12 ARM64 | `arm64` | `cashsolo_1.0.0_arm64.deb` |

### Windows x64

Öffne Windows PowerShell im entpackten Ordner. Die Prüfsummen müssen bis auf Groß- und Kleinschreibung übereinstimmen.

```powershell
Get-FileHash .\cashsolo_1.0.0_windows_x64.exe -Algorithm SHA256
Get-Content .\cashsolo_1.0.0_windows_x64.sha256
```

Starte die EXE im Datei-Explorer als Administrator. Der Installer ist unsigniert, daher kann SmartScreen eine Warnung anzeigen. Die optionale LAN-Regel erlaubt nur TCP 3333 und 8000 aus dem lokalen Subnetz im privaten Netzwerkprofil. Passe die Regel bei Portänderungen manuell an. Gib die Verwaltungs- und Steuerports nie im Internet frei.

Erzeuge den Einrichtungscode in einer **als Administrator gestarteten Windows PowerShell**.

```powershell
& "$env:ProgramFiles\CashSolo\cashsolo.exe" admin setup-token
```

### Debian 12

Führe die Befehle im entpackten Verzeichnis aus. Das Paket muss zu `dpkg --print-architecture` passen. Debian 13 und Raspberry Pi OS müssen noch separat geprüft werden.

```sh
arch=$(dpkg --print-architecture)
sha256sum --check "cashsolo_1.0.0_${arch}.sha256" &&
  sudo apt install "./cashsolo_1.0.0_${arch}.deb"
```

Erzeuge nach der Installation den Code auf dem Server.

```sh
sudo cashsolo admin setup-token
```

Für einen entfernten Server öffnest du diesen Tunnel auf deinem Arbeitsplatzrechner und lässt das Fenster geöffnet. Ersetze `user@server` und passe bei einem anderen Verwaltungsport beide Portangaben an.

```sh
ssh -N -L 8001:127.0.0.1:8001 user@server
```

## Ersteinrichtung

1. Öffne die [Verwaltung](http://127.0.0.1:8001/) direkt auf dem Server oder über den Tunnel. Beim ersten Aufruf erscheint `/admin/setup`. Gib den einmaligen **Setup Code** innerhalb von 15 Minuten ein und wähle ein Passwort mit 12–256 Zeichen. Ein neuer Code macht den alten ungültig. Ein bestehendes Administratorkonto lässt sich damit nicht ersetzen.
2. Wähle das Netzwerk und gib den Hostnamen oder die IPv4-Adresse von BCHN, den RPC-Port und die Zugangsdaten ein. **Test connection** prüft die Blockchain und die Blockvorlage. Meldet BCHN den initialen Blockdownload, kannst du die Einrichtung abschließen und die Synchronisierung abwarten. Behebe andere Fehler vor dem nächsten Schritt.
3. Lege die Stratum-Listenadresse, die maximale Anzahl der Verbindungen und den öffentlichen Dashboard-Port fest. Als angezeigte Adresse dient ein vom ASIC erreichbares Ziel wie `miner.lan:3333`. Erlaube nur vertrauenswürdigen Geräten den Zugriff auf Stratum und das öffentliche Dashboard.
4. Klicke auf **Create administrator and apply**. Bei einer Unterbrechung nach der Kontoerstellung meldest du dich an und fährst fort. Änderungen der Mining- oder Node-Einstellungen trennen die Miner. Eine reine Änderung der angezeigten Adresse unterbricht den Betrieb nicht. Nach einem manuellen Stopp bleibt das Mining auch nach einem Neustart aus, bis du **Start** wählst.

| Netzwerk | RPC | Stratum | CashAddr-Präfix |
|---|---:|---:|---|
| mainnet | 8332 | 3333 | `bitcoincash` |
| testnet4 | 28332 | 3334 | `bchtest` |
| scalenet | 38332 | 3335 | `bchtest` |
| chipnet | 48332 | 3336 | `bchtest` |
| regtest | 18443 | 3337 | `bchreg` |

## ASIC verbinden

Ersetze Host, Port und Adresse durch deine eigenen Werte. Die Auszahlungsadresse muss für das gewählte Netzwerk gültig sein.

| ASIC-Feld | Beispiel |
|---|---|
| Pool-URL | `stratum+tcp://miner.lan:3333` |
| Benutzername | `<BCH-address>.NerdQaxe-01` |
| Passwort | `x` |

Die Adresse bestimmt die Auszahlung der Coinbase-Transaktion. Es gibt keine Ersatzadresse und keine Registrierung für Miner. Ungültige Adressen werden abgewiesen. Der optionale Worker-Name darf aus 1–64 ASCII-Buchstaben, Ziffern, Punkten, Bindestrichen oder Unterstrichen bestehen.

Öffne das [lokale Dashboard](http://127.0.0.1:8000/) oder im LAN `http://miner.lan:8000`. Wer die Adresse kennt, kann die zugehörigen Worker ohne Anmeldung abrufen. Gib eine CashAddr mit oder ohne Präfix oder die entsprechende Legacy-Adresse ein. Gleichnamige Worker derselben Adresse werden zusammengefasst.

Die Seite aktualisiert sich alle zwei Sekunden. Die aktuelle Hashrate wird aus der zugewiesenen Schwierigkeit gültiger Shares aktiver Sitzungen über ein gleitendes Zeitfenster geschätzt. Offline sind die aktuellen Werte unbekannt. Der Verlauf belegt keinen Besitz privater Schlüssel.

## Dienste prüfen

Öffnet sich die Verwaltung nicht, prüfe die [lokale URL](http://127.0.0.1:8001/), die Dienste und mögliche Portkonflikte. Unter Windows sollten beide Dienste `Running` melden. Du findest die Verwaltung auch im Startmenü unter **CashSolo → Admin Console**.

```powershell
Get-Service CashSoloCore,CashSoloWeb
& "$env:ProgramFiles\CashSolo\cashsolo.exe" status
```

Prüfe `%ProgramFiles%\CashSolo\service-install.log` und `%ProgramData%\CashSolo\logs`. Unter Debian hilft das Systemjournal.

```sh
sudo systemctl status cashsolo-core cashsolo-web
sudo journalctl -u cashsolo-core -u cashsolo-web -n 100
sudo cashsolo status
```

### Wartung und Sicherungen

`--help` · `--version` · `status` · `core` · `web` · `self-test` · `admin setup-token` · `admin reset-password` · `backup --out PATH`

Führe Wartungsbefehle mit Administratorrechten aus. Verwende unter Windows den oben gezeigten vollständigen Pfad zu `cashsolo.exe`. `admin reset-password` fragt das neue Passwort ab und beendet alle Sitzungen. Die Verwaltung zeigt aktuelle Audit-Ereignisse an.

Bei **späteren Updates unter dem Namen CashSolo** stoppst du beide Dienste und führst `cashsolo backup --out PATH` aus. Wähle ein neues Ziel in einem zugriffsgeschützten Verzeichnis außerhalb des Datenordners. Sicherungen enthalten Schlüssel und RPC-Zugangsdaten im Klartext. Lade sie nie hoch. Updates unter gleichem Namen erhalten die Daten. Siehe [Sicherung und Wiederherstellung](../migration.md).

### Deinstallation

- **Windows** — Wähle **Einstellungen → Apps → Installierte Apps → CashSolo → Deinstallieren**, im Startmenü **Uninstall CashSolo** oder starte `%ProgramFiles%\CashSolo\unins000.exe`. **Nein** behält die Daten. **Ja** löscht `%ProgramData%\CashSolo` samt den dort gespeicherten Sicherungen unwiderruflich. Die unbeaufsichtigte Deinstallation erhält die Daten.
- **Debian** — `sudo apt remove cashsolo` behält die Daten. `sudo apt purge cashsolo` löscht die Produktdaten, die Konfiguration und die in den Produktverzeichnissen gespeicherten Sicherungen endgültig.

## Aus dem Quellcode bauen

### Windows-Build

Du brauchst Git, **Python 3.12 mit 64 Bit** und dem `py`-Launcher sowie die 64-Bit-Version von Windows PowerShell 5.1. Ein normales Benutzerkonto genügt. Der erste Build benötigt Internetzugang. WinSW, Inno Setup, PyInstaller und BCHN musst du dafür nicht vorab installieren.

**1. Quellcode abrufen.** Beginne direkt mit Schritt 2, wenn dein Arbeitsverzeichnis bereits `packaging` und `requirements.lock` enthält. Fehlt das Windows-Buildskript noch im Standardbranch, wechseln die Befehle zum Entwicklungsbranch des Produkts.

```powershell
git clone https://github.com/wenzongzhi/cashsolo.git
Set-Location .\cashsolo
if (-not (Test-Path .\packaging\build_windows.ps1)) {
    git switch codex/product-v1
}
```

**2. Im selben Fenster bauen.** Um ältere Pakete vor dem Überschreiben zu schützen, verwende ein neues Verzeichnis. Das Skript prüft den festgelegten Core, installiert die gebundenen Abhängigkeiten, führt die Tests aus und erstellt und prüft das Programm. Es installiert und startet keine Dienste.

```powershell
py -3.12 -m venv .venv
if ($LASTEXITCODE -ne 0) { throw "Python 3.12 venv failed" }
$env:Path = "$PWD\.venv\Scripts;$env:Path"
$env:PYTEST_DEBUG_TEMPROOT = "$PWD\.work"
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\packaging\build_windows.ps1
if ($LASTEXITCODE -ne 0) { throw "Windows build failed" }
```

Die Umgebung gilt für dieses Fenster und seine Kindprozesse. Pytest legt temporäre Dateien in `.work` ab. Die Ausführungsrichtlinie gilt nur für den Buildprozess. `.venv` und `.work` kannst du wiederverwenden.

**3. Verwende `dist\cashsolo_1.0.0_windows_x64.exe`** und prüfe die Prüfsumme im Verzeichnis `dist` wie [oben beschrieben](#windows-x64). Die EXE in `dist\cashsolo\` benötigt die mitgelieferten Dateien. `start.bat` dient der Entwicklung. Führe `packaging\test_windows.ps1` nur in einer sauberen, entbehrlichen VM aus, da das Skript Dienste installiert und entfernt.

<details>
<summary>Python-Launcher fehlt oder Buildwerkzeuge vorab herunterladen</summary>

Fehlt `py`, prüfe `python --version` und `python -c "import struct; print(struct.calcsize('P') * 8)"`. Bei 64-Bit-Python 3.12 kannst du `python -m venv .venv` verwenden.

Das [Buildskript](../../packaging/build_windows.ps1) lädt diese Werkzeuge herunter und prüft sie. Zum Vorbereiten speichere die Originaldateien unter den angegebenen Pfaden. Benenne das NuGet-Paket um, ohne es zu entpacken. Das Skript entpackt es und prüft die Signatur des Compilers.

| Download | Pfad ab dem Stammverzeichnis des Repositorys |
|---|---|
| [WinSW 2.12.0 x64](https://github.com/winsw/winsw/releases/download/v2.12.0/WinSW-x64.exe) | `.work\WinSW-x64.exe` |
| [Tools.InnoSetup 6.4.3](https://api.nuget.org/v3-flatcontainer/tools.innosetup/6.4.3/tools.innosetup.6.4.3.nupkg) | `.work\inno.zip` |

Bei `Dependency checksum mismatch` verschiebe die beschädigte Cache-Datei und versuche es erneut. Lass die Prüfung aktiviert. Schlägt pip fehl, prüfe Netzwerk und Paketindex separat.

</details>

### Debian-Build

Baue nativ auf jeder Zielarchitektur unter Debian 12 mit Python 3.12, venv, dpkg, Git, file und binutils. Führe die Befehle im Stammverzeichnis des Repositorys aus.

```sh
python3.12 -m venv .venv
. .venv/bin/activate
bash packaging/build_linux.sh --arch auto
```

Das passende DEB-Paket und die Prüfsumme liegen in `dist/`. Die installierte Anwendung benötigt kein System-Python. Der [Paketierungsworkflow](../../.github/workflows/release.yml) beschreibt beide nativen Umgebungen.

## Architektur und Dokumentation

| Prozess | Standardendpunkte | Daten |
|---|---|---|
| Core | Stratum `0.0.0.0:3333` · Steuerung `127.0.0.1:17333` | `core.db`, `stats.db`, atomare Momentaufnahme |
| Web | Verwaltung `127.0.0.1:8001` · Dashboard `:8000` | `web.db`, authentifizierte Core-API |

Die eigenständige Stratum-Engine verwaltet Verbindungen, Jobs, Shares und Blockübermittlungen. Nur die Integrationsschicht des Produkts nutzt SQLite. Wenn Web stoppt, läuft Core weiter. Die Verwaltung leitet keine beliebigen Befehle, Dateipfade oder RPC-Aufrufe weiter. Das enthaltene `python-service-dashboard` liest nur ältere Statusdateien. Betreibe es privat und getrennt vom produktiven Dashboard.

Technische Hinweise auf vereinfachtem Chinesisch — [Entwicklung und OpenAPI](../development.md) · [Entwurfsentscheidungen](../design-adjustments.md) · [Testprotokoll](../test-report.md) · [Hardwareprüfung](../hardware.md).

[Apache-2.0](../../LICENSE) · Die Distribution enthält die Core-Revision, die Prüfsumme der Abhängigkeiten und Lizenzhinweise zu Drittkomponenten.

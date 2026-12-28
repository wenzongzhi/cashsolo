<p align="center">
  <img src="../../docs/assets/cashsolo.png" width="512" alt="CashSolo">
</p>

<p align="center">
  <a href="../../README.md"><kbd>&nbsp;English&nbsp;</kbd></a>
  <strong>Français</strong>
  <a href="README.de.md"><kbd>&nbsp;Deutsch&nbsp;</kbd></a>
  <a href="README.ja.md"><kbd>&nbsp;日本語&nbsp;</kbd></a>
  <a href="README.zh-CN.md"><kbd>&nbsp;简体中文&nbsp;</kbd></a>
</p>

# CashSolo v1.0.0 · PRE-RELEASE

Hébergez votre **serveur de minage en solo Bitcoin Cash** sur un réseau local de confiance. CashSolo reçoit les modèles de bloc de votre nœud Bitcoin Cash Node (BCHN), distribue le travail aux ASIC via Stratum V1 et soumet les blocs candidats. L’adresse BCH de chaque mineur détermine le destinataire de la récompense. CashSolo n’a besoin ni de portefeuille ni de clé privée.

[Installer](#installation) · [Configurer](#configuration-initiale) · [Connecter un ASIC](#connecter-un-asic) · [Dépanner](#état-des-services) · [Désinstaller](#désinstallation) · [Compiler](#compilation)

> **Préversion.** Les [tests automatisés sur trois plateformes](https://github.com/wenzongzhi/cashsolo/actions/runs/52137050783) ont réussi. Le responsable du projet a également installé la version Windows sur son PC et confirmé la connexion d’un ASIC ainsi que les échanges RPC et Stratum. Les essais sur Chipnet et le test matériel de 72 heures restent à faire. Conservez votre installation actuelle sur le réseau principal.

## Installation

**Une préversion porte encore l’ancien nom ?** Suivez d’abord le [guide de réinstallation](../migration.md). Les deux installateurs Windows partagent le même AppId. Archivez vos données en lieu sûr si nécessaire, utilisez l’ancien programme de désinstallation et vérifiez que les services ont disparu et que les ports sont libres. Recommencez la configuration à zéro. CashSolo n’importe et ne supprime aucune donnée de l’ancien produit.

1. Installez et synchronisez [BCHN](https://bitcoincashnode.org/en/download) séparément. Activez le mode serveur et réservez l’accès RPC à la machine qui héberge CashSolo. RPC et Stratum V1 transmettent les données en clair. Utilisez la boucle locale, un réseau privé de confiance ou un tunnel chiffré.
2. Ouvrez une [exécution de Package pre-release](https://github.com/wenzongzhi/cashsolo/actions/workflows/release.yml) réussie et de confiance. Sous **Artifacts**, téléchargez et décompressez le ZIP de votre plateforme. Connectez-vous à GitHub si nécessaire. Si le fichier a expiré, [compilez le projet](#compilation).
3. Comparez le SHA256 de l’installateur extrait avec celui de l’exécution de confiance. Le ZIP a une empreinte différente. Conservez ensemble le paquet, le `.sha256` et le `.json` issus de la même compilation.

| Plateforme | Archive | Installateur |
|---|---|---|
| Windows x64 | `windows` | `cashsolo_1.0.0_windows_x64.exe` |
| Debian 12 x86-64 | `amd64` | `cashsolo_1.0.0_amd64.deb` |
| Debian 12 ARM64 | `arm64` | `cashsolo_1.0.0_arm64.deb` |

### Windows x64

Ouvrez Windows PowerShell dans le dossier extrait. Les deux empreintes doivent être identiques, à la casse près.

```powershell
Get-FileHash .\cashsolo_1.0.0_windows_x64.exe -Algorithm SHA256
Get-Content .\cashsolo_1.0.0_windows_x64.sha256
```

Depuis l’Explorateur de fichiers, lancez l’EXE en tant qu’administrateur. L’installateur n’est pas signé et SmartScreen peut afficher un avertissement. La règle LAN facultative autorise uniquement les ports TCP 3333 et 8000 depuis le sous-réseau local sur les réseaux privés. Adaptez la règle si vous changez de ports. N’exposez pas les ports d’administration ou de contrôle à Internet.

Dans Windows PowerShell **en tant qu’administrateur**, générez le code de configuration.

```powershell
& "$env:ProgramFiles\CashSolo\cashsolo.exe" admin setup-token
```

### Debian 12

Exécutez ces commandes dans le dossier extrait avec le paquet correspondant à `dpkg --print-architecture`. Debian 13 et Raspberry Pi OS restent à valider séparément.

```sh
arch=$(dpkg --print-architecture)
sha256sum --check "cashsolo_1.0.0_${arch}.sha256" &&
  sudo apt install "./cashsolo_1.0.0_${arch}.deb"
```

Une fois le paquet installé, générez le code sur le serveur.

```sh
sudo cashsolo admin setup-token
```

Pour un accès distant, ouvrez ce tunnel sur votre poste et laissez la fenêtre ouverte. Remplacez `user@server` et adaptez les deux ports si vous avez changé le port d’administration.

```sh
ssh -N -L 8001:127.0.0.1:8001 user@server
```

## Configuration initiale

1. Ouvrez la [console d’administration](http://127.0.0.1:8001/) sur le serveur ou via le tunnel. La première visite ouvre `/admin/setup`. Saisissez le **Setup Code** à usage unique dans les 15 minutes et choisissez un mot de passe de 12 à 256 caractères. Un nouveau code invalide le précédent. Il ne permet pas de remplacer un administrateur existant.
2. Sélectionnez le réseau. Saisissez le nom d’hôte ou l’adresse IPv4 de BCHN, le port RPC et les identifiants. **Test connection** vérifie la chaîne et le modèle de bloc. Si BCHN signale un téléchargement initial des blocs, terminez la configuration puis attendez la synchronisation. Corrigez les autres erreurs avant de continuer.
3. Réglez l’adresse d’écoute Stratum, la limite de connexions et le port du tableau de bord public. Indiquez une adresse accessible aux ASIC, par exemple `miner.lan:3333`. Réservez les ports public et Stratum aux appareils de confiance.
4. Sélectionnez **Create administrator and apply**. En cas d’interruption après la création du compte, reconnectez-vous pour continuer. Modifier les paramètres du nœud ou du minage déconnecte les mineurs. Changer uniquement l’adresse affichée ne les déconnecte pas. Après un arrêt manuel, même un redémarrage laisse le minage à l’arrêt jusqu’au clic sur **Start**.

| Réseau | RPC | Stratum | Préfixe CashAddr |
|---|---:|---:|---|
| mainnet | 8332 | 3333 | `bitcoincash` |
| testnet4 | 28332 | 3334 | `bchtest` |
| scalenet | 38332 | 3335 | `bchtest` |
| chipnet | 48332 | 3336 | `bchtest` |
| regtest | 18443 | 3337 | `bchreg` |

## Connecter un ASIC

Remplacez l’hôte, le port et l’adresse par vos valeurs. Utilisez une adresse de paiement valide sur le réseau choisi.

| Champ de l’ASIC | Exemple |
|---|---|
| URL du pool | `stratum+tcp://miner.lan:3333` |
| Nom d’utilisateur | `<BCH-address>.NerdQaxe-01` |
| Mot de passe | `x` |

L’adresse détermine le paiement de la transaction coinbase. Aucune adresse par défaut, aucune inscription du mineur. Les adresses non valides sont refusées. Le suffixe facultatif du worker accepte de 1 à 64 caractères ASCII parmi les lettres, chiffres, points, traits d’union et traits de soulignement.

Ouvrez le [tableau de bord local](http://127.0.0.1:8000/) ou `http://miner.lan:8000` sur le réseau local. Toute personne qui connaît l’adresse peut consulter les workers sans se connecter. Saisissez une CashAddr avec ou sans préfixe ou l’adresse historique équivalente. Les workers de même nom sont regroupés pour cette adresse.

La page se met à jour toutes les deux secondes. Le taux de hachage est estimé sur une fenêtre glissante à partir de la difficulté attribuée aux parts valides des sessions en ligne. Les valeurs en direct sont inconnues hors ligne. L’historique ne prouve pas la possession de la clé privée.

## État des services

Si la console ne s’ouvre pas, vérifiez [l’URL locale](http://127.0.0.1:8001/), les services et les conflits de ports. Sous Windows, les deux services doivent indiquer `Running`. Le menu Démarrer propose aussi **CashSolo → Admin Console**.

```powershell
Get-Service CashSoloCore,CashSoloWeb
& "$env:ProgramFiles\CashSolo\cashsolo.exe" status
```

Consultez `%ProgramFiles%\CashSolo\service-install.log` et `%ProgramData%\CashSolo\logs`. Sous Debian, vérifiez le journal.

```sh
sudo systemctl status cashsolo-core cashsolo-web
sudo journalctl -u cashsolo-core -u cashsolo-web -n 100
sudo cashsolo status
```

### Maintenance et sauvegardes

`--help` · `--version` · `status` · `core` · `web` · `self-test` · `admin setup-token` · `admin reset-password` · `backup --out PATH`

Utilisez les droits d’administration et, sous Windows, le chemin complet de `cashsolo.exe` indiqué plus haut. `admin reset-password` demande un nouveau mot de passe et révoque toutes les sessions. La console affiche les derniers événements d’audit.

Pour les **mises à jour de CashSolo sous le même nom**, arrêtez les deux services puis lancez `cashsolo backup --out PATH`. Choisissez un nouveau chemin dans un dossier protégé hors du répertoire de données. Les sauvegardes contiennent les clés et les identifiants RPC en clair. Ne les mettez jamais en ligne. Les mises à jour conservent les données. Voir [Sauvegarde et restauration](../migration.md).

### Désinstallation

- **Windows** — Dans **Paramètres → Applications → Applications installées → CashSolo**, choisissez **Désinstaller**. Vous pouvez aussi utiliser **Uninstall CashSolo** dans le menu Démarrer ou lancer `%ProgramFiles%\CashSolo\unins000.exe`. Répondez **Non** pour conserver vos données. **Oui** supprime définitivement `%ProgramData%\CashSolo` et les sauvegardes qui s’y trouvent. La désinstallation silencieuse conserve les données.
- **Debian** — `sudo apt remove cashsolo` conserve les données. `sudo apt purge cashsolo` supprime définitivement données, configuration et sauvegardes stockées dans les répertoires du produit.

## Compilation

### Compiler sous Windows

Utilisez Git, **Python 3.12 64 bits** avec le lanceur `py` et Windows PowerShell 5.1 64 bits, avec un compte ordinaire. La première compilation nécessite Internet. Vous pouvez compiler sans installer au préalable WinSW, Inno Setup, PyInstaller ou BCHN.

**1. Récupérez les sources.** Passez directement à l’étape 2 si votre copie contient déjà `packaging` et `requirements.lock`. Si la branche par défaut ne contient pas encore le script Windows, ces commandes sélectionnent la branche de développement du produit.

```powershell
git clone https://github.com/wenzongzhi/cashsolo.git
Set-Location .\cashsolo
if (-not (Test-Path .\packaging\build_windows.ps1)) {
    git switch codex/product-v1
}
```

**2. Compilez** dans la même fenêtre. Utilisez un nouveau répertoire pour éviter d’écraser les anciens paquets. Le script vérifie le cœur et les dépendances verrouillées, installe ces dépendances, exécute les tests, produit l’exécutable et le vérifie. Il n’installe et ne démarre aucun service.

```powershell
py -3.12 -m venv .venv
if ($LASTEXITCODE -ne 0) { throw "Python 3.12 venv failed" }
$env:Path = "$PWD\.venv\Scripts;$env:Path"
$env:PYTEST_DEBUG_TEMPROOT = "$PWD\.work"
powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File .\packaging\build_windows.ps1
if ($LASTEXITCODE -ne 0) { throw "Windows build failed" }
```

L’environnement s’applique à cette fenêtre et à ses processus enfants. Pytest place ses fichiers temporaires dans `.work`. La stratégie d’exécution ne vaut que pour le processus de compilation. Vous pouvez réutiliser `.venv` et `.work`.

**3. Utilisez `dist\cashsolo_1.0.0_windows_x64.exe`** et vérifiez son empreinte depuis `dist` comme [indiqué plus haut](#windows-x64). L’EXE dans `dist\cashsolo\` dépend des fichiers voisins. `start.bat` sert au développement. Réservez `packaging\test_windows.ps1` à une machine virtuelle propre et jetable car ce script installe et désinstalle des services.

<details>
<summary>Lanceur Python introuvable ou téléchargement préalable des outils</summary>

Si `py` est introuvable, vérifiez `python --version` et `python -c "import struct; print(struct.calcsize('P') * 8)"`. Avec Python 3.12 64 bits, utilisez `python -m venv .venv`.

Le [script de compilation](../../packaging/build_windows.ps1) télécharge et vérifie ces outils. Pour les préparer à l’avance, enregistrez les originaux aux emplacements indiqués. Renommez le paquet NuGet sans le décompresser. Le script l’extrait et vérifie la signature du compilateur.

| Téléchargement | Chemin depuis la racine du dépôt |
|---|---|
| [WinSW 2.12.0 x64](https://github.com/winsw/winsw/releases/download/v2.12.0/WinSW-x64.exe) | `.work\WinSW-x64.exe` |
| [Tools.InnoSetup 6.4.3](https://api.nuget.org/v3-flatcontainer/tools.innosetup/6.4.3/tools.innosetup.6.4.3.nupkg) | `.work\inno.zip` |

En cas de `Dependency checksum mismatch`, déplacez le fichier de cache endommagé et réessayez sans désactiver la vérification. Si pip échoue, vérifiez séparément l’accès au réseau et à l’index des paquets.

</details>

### Compiler sous Debian

Compilez sur chaque architecture cible sous Debian 12 avec Python 3.12, venv, dpkg, Git, file et binutils. Depuis la racine du dépôt, exécutez les commandes suivantes.

```sh
python3.12 -m venv .venv
. .venv/bin/activate
bash packaging/build_linux.sh --arch auto
```

Le DEB et son empreinte se trouvent dans `dist/`. L’application installée fonctionne sans Python système. Les deux environnements natifs sont décrits dans le [workflow de compilation](../../.github/workflows/release.yml).

## Architecture et documentation

| Processus | Points d’accès par défaut | Données |
|---|---|---|
| Core | Stratum `0.0.0.0:3333` · contrôle `127.0.0.1:17333` | `core.db`, `stats.db`, instantané atomique |
| Web | Administration `127.0.0.1:8001` · tableau de bord `:8000` | `web.db`, API Core authentifiée |

Le moteur Stratum indépendant gère les connexions, les tâches, les parts et la soumission des blocs. Seule la couche d’intégration du produit utilise SQLite. Arrêter Web laisse Core en marche. La console ne relaie pas de commandes, de chemins de fichiers ou d’appels RPC arbitraires. Le composant `python-service-dashboard` lit uniquement les anciens fichiers d’état. Gardez-le privé et séparé du tableau de bord de production.

Notes techniques en chinois simplifié — [Développement et OpenAPI](../development.md) · [Choix techniques](../design-adjustments.md) · [Historique des tests](../test-report.md) · [Validation matérielle](../hardware.md).

[Apache-2.0](../../LICENSE) · La distribution inclut la révision du cœur, l’empreinte des dépendances et les mentions des composants tiers.

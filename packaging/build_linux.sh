#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
arch=$(dpkg --print-architecture)
case "$arch/$(uname -m)" in amd64/x86_64|arm64/aarch64) ;; *) exit 2;; esac
if [[ $# -gt 0 ]]; then [[ "$1" == --arch && ("$2" == auto || "$2" == "$arch") ]]; fi
[[ $(cut -d. -f1 /etc/debian_version) == 12 ]]
python scripts/core.py
export PYTHONPATH="$PWD/src:$PWD/.work/core"
python -m pip install --require-hashes --only-binary=:all: -r requirements.lock
python -m pip check
python -m unittest discover -s .work/core/test
python -m pytest -q
python -m PyInstaller --noconfirm packaging/cashsolo.spec
app=dist/cashsolo
version=$(python scripts/artifacts.py version)
[[ $("$app/cashsolo" --version) == "$version" ]]
"$app/cashsolo" --help
"$app/cashsolo" self-test
file "$app/cashsolo"
readelf -h "$app/cashsolo" | grep -E 'Advanced Micro Devices X86-64|AArch64'
ldd "$app/cashsolo"
python scripts/artifacts.py notices
pkg=$(mktemp -d)
mkdir -p "$pkg"/{DEBIAN,opt,usr/bin,lib/systemd/system,usr/lib/tmpfiles.d,usr/share/doc/cashsolo}
cp -a "$app" "$pkg/opt/"
cp dist/THIRD-PARTY-NOTICES.txt "$pkg/usr/share/doc/cashsolo/copyright"
ln -s /opt/cashsolo/cashsolo "$pkg/usr/bin/cashsolo"
for script in preinst postinst prerm postrm; do
    install -m755 "packaging/debian/$script" "$pkg/DEBIAN/$script"
done
cp packaging/debian/*.service "$pkg/lib/systemd/system/"
echo 'd /run/cashsolo 0750 cashsolo-core cashsolo-ipc -' > "$pkg/usr/lib/tmpfiles.d/cashsolo.conf"
cat > "$pkg/DEBIAN/control" <<EOF
Package: cashsolo
Version: $version
Architecture: $arch
Maintainer: CashSolo maintainers <noreply@users.noreply.github.com>
Depends: libc6 (>= 2.36), libgcc-s1, libstdc++6, zlib1g, adduser, init-system-helpers, systemd
Description: Self-hosted BCH solo mining and local administration
EOF
file="dist/cashsolo_${version}_${arch}.deb"
dpkg-deb --root-owner-group --build "$pkg" "$file"
dpkg-deb --info "$file"
python scripts/artifacts.py "$file"

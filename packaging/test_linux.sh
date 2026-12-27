#!/bin/bash
# Only on disposable GitHub-hosted runners.
set -euo pipefail
[[ ! -e /var/lib/cashsolo ]]
pkg=(./dist/cashsolo_*_"$(dpkg --print-architecture)".deb)
[[ ${#pkg[@]} == 1 && -f "${pkg[0]}" ]]
for round in 1 2; do
    apt-get install -y --reinstall "${pkg[0]}"
    systemctl is-active --quiet cashsolo-core
    systemctl is-active --quiet cashsolo-web
    curl -fsS --retry 10 --retry-connrefused --retry-delay 1 http://127.0.0.1:8001/admin/api/v1/setup/status
    curl -fsS --retry 10 --retry-connrefused --retry-delay 1 http://127.0.0.1:8000/healthz
    cashsolo status
    ! runuser -u cashsolo-web -- test -r /var/lib/cashsolo/core/core.db
    ! runuser -u nobody -- test -r /var/lib/cashsolo/shared/control.key
    systemctl restart cashsolo-web
    systemctl is-active --quiet cashsolo-core
done
apt-get remove -y cashsolo
test -e /var/lib/cashsolo/web/web.db
dpkg --purge cashsolo
test ! -e /var/lib/cashsolo
test ! -e /etc/cashsolo
test ! -e /run/cashsolo

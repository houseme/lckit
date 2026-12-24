#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Run only in the disposable systemd container built by Containerfile.install.
set -euo pipefail
[[ -f /run/.containerenv && "$(readlink -f /proc/1/exe)" == */systemd ]] || {
  echo "This installation test requires a disposable Podman systemd container." >&2
  exit 1
}
cd /opt/lckit
diagnose() {
  systemctl --failed --no-pager || true
  if [[ -f /var/log/lckit.log ]]; then
    grep -Ei '^(E:|Err:|Error:|Failed|No match|Problem:|curl:|gpg:|.*\[ERROR\])' /var/log/lckit.log | tail -25 || true
  fi
}
trap diagnose ERR
image="${1:?expected image}"
pg="${2:?expected PostgreSQL major or skip}"
# shellcheck source=/dev/null
source /etc/os-release
echo "Testing $PRETTY_NAME ($image)"
[[ "$ID" == "${image%:*}" ]]
case "$image" in
  debian:forky) [[ "${VERSION_ID:-}" == 14 || "${VERSION_CODENAME:-}" == forky || "$PRETTY_NAME" == *forky* ]] ;;
  almalinux:*) [[ "${VERSION_ID%%.*}" == "${image#*:}" ]] ;;
  *) [[ "$VERSION_ID" == "${image#*:}" ]] ;;
esac
for _ in {1..60}; do
  if systemctl is-active --quiet multi-user.target; then break; fi
  sleep 1
done
systemctl is-active multi-user.target

# Use the checked-out asset even when the branch has not reached main.
export LCKIT_DEFAULT_INDEX_URL="file://$PWD/share/default-site/index.html"
printf '%s\n' 1 y n n n '' | ./lckit setup
cmp lckit /usr/local/bin/lckit
systemctl is-enabled caddy
systemctl is-active caddy
caddy version
curl -fsS --retry 5 --retry-connrefused --max-time 10 http://127.0.0.1/ | cmp - share/default-site/index.html

if [[ "$pg" != skip ]]; then
  case "$pg" in 18|19) ;; *) exit 2 ;; esac
  export PG_MAJOR="$pg"
  lckit db install postgresql
  if [[ "$ID" == almalinux ]]; then
    export PATH="/usr/pgsql-$pg/bin:$PATH"
    unit="postgresql-$pg"
  else
    unit="postgresql@$pg-main"
  fi
  systemctl is-active "$unit"
  secret=/var/lib/lckit/secrets/postgresql_postgres
  [[ "$(stat -c %a "$secret")" == 600 && -s "$secret" ]]
  if grep -Fq -f "$secret" /var/log/lckit.log; then
    echo "Database password found in installer log" >&2
    exit 1
  fi
  export PGHOST=127.0.0.1 PGUSER=postgres PGDATABASE=postgres PGCONNECT_TIMEOUT=5
  if PGPASSWORD=invalid psql -XwAtc 'SELECT 1' >/dev/null 2>&1; then
    echo "Unexpected passwordless access" >&2
    exit 1
  fi
  export PGPASSWORD
  PGPASSWORD=$(cat "$secret")
  [[ "$(psql -XwAtc "SELECT current_setting('server_version_num')::int / 10000")" == "$pg" ]]
  psql -Xw -v ON_ERROR_STOP=1 -c 'CREATE TABLE install_probe (id int PRIMARY KEY); INSERT INTO install_probe VALUES (1);'
  systemctl restart "$unit"
  [[ "$(psql -XwAtc 'SELECT id FROM install_probe')" == 1 ]]
  unset PGPASSWORD
  echo "PostgreSQL $pg login and restart readback passed"
fi
lckit doctor

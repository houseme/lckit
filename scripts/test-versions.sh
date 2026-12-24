#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Exercise the version selectors without touching package managers or services.
set -euo pipefail
cd "$(dirname "$0")/.."
source lib/core.sh
source lib/db.sh
source lib/php.sh
source lib/sites.sh
source lib/ui.sh

[[ "$PG_MAJOR" == 18 ]]
[[ "$(_ask_php_ver <<< '' 2>/dev/null)" == 8.6 ]]
[[ "$(_ask_php_ver <<< 3 2>/dev/null)" == 8.4 ]]
[[ "$(_ask_mariadb_series <<< '' 2>/dev/null)" == 13.1 ]]
[[ "$(_ask_mariadb_series <<< 2 2>/dev/null)" == 11.4 ]]
[[ "$(_ask_mariadb_series <<< 4 2>/dev/null)" == 12.3 ]]

need_root() { :; }
db_install_mariadb() { echo "$1"; }
[[ "$(cmd_db install mariadb)" == 13.1 ]]
[[ "$(cmd_db install mariadb --series 11.8)" == 11.8 ]]
(
  php_install() { echo "$1"; }
  [[ "$(cmd_php install)" == 8.6 ]]
  [[ "$(cmd_php install 8.6)" == 8.6 ]]
  [[ "$(cmd_php install --version 8.4)" == 8.4 ]]
)

os_is_rhel() { return 1; }
[[ "$(php_ext_packages opcache 8.4)" == php8.4-opcache ]]
[[ -z "$(php_ext_packages opcache 8.5)" ]]
[[ -z "$(php_ext_packages opcache 8.6)" ]]
os_is_rhel() { return 0; }
[[ "$(php_ext_packages opcache 8.4)" == php-opcache ]]
[[ -z "$(php_ext_packages opcache 8.6)" ]]

help_text="$(./lckit help)"
[[ "$help_text" == *"--version 8.6"* && "$help_text" == *"--series 13.1"* ]]
[[ "$(./lckit php help)" == *"--version 8.6"* ]]
[[ "$(./lckit db help)" == *"--series 13.1"* ]]
echo "Version selectors and CLI help passed"

if command -v caddy >/dev/null; then
  CADDY_SITES="$(mktemp -d)"
  trap 'rm -f "$CADDY_SITES/test.invalid.caddy"; rmdir "$CADDY_SITES"' EXIT
  # Do not open production access logs during validation.
  _site_log_block() { :; }
  site_write_proxy test.invalid http://127.0.0.1:8080 on
  caddy validate --adapter caddyfile --config "$CADDY_SITES/test.invalid.caddy"
fi

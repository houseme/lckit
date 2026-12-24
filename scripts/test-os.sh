#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail
cd "$(dirname "$0")/.."
source lib/os.sh

os_id() { echo "$distro"; }
os_version_id() { echo "$version"; }
os_codename() { echo "$codename"; }

check() {
  local distro="$1" version="$2" codename="$3" expected="$4" result=reject
  if os_supported; then result=accept; fi
  if [[ "$result" != "$expected" ]]; then
    echo "Expected $expected for $distro $version $codename, got $result" >&2
    exit 1
  fi
}

for release in 11 12 13 14 14.1; do check debian "$release" "" accept; done
check debian "" forky accept
check debian "" sid reject
check debian "" "" reject
check debian 15 "" reject
check debian 10 "" reject
for release in 22.04 24.04 26.04 26.10; do check ubuntu "$release" "" accept; done
check ubuntu 20.04 "" reject
check ubuntu 27.04 "" reject
check ubuntu "" forky reject
for family in rhel rocky almalinux centos ol; do
  for release in 8.10 9 10.1; do check "$family" "$release" "" accept; done
  check "$family" 7 "" reject
  check "$family" 11 "" reject
done
echo "OS detection passed"

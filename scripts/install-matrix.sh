#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
set -euo pipefail

system="${1:-latest}"
postgres="${2:-auto}"
case "$postgres" in auto|skip|18|19) ;; *) exit 2 ;; esac

# Only emit images from this list, even for API-triggered dispatches.
jq -ce --arg system "$system" --arg pg "$postgres" '
  [ .[] | select($system == "all" or $system == .image or ($system == "latest" and .latest))
    | {image, postgres: (if $pg == "auto" then .postgres else $pg end)} ]
  | if length == 0 then error("Unknown system") else {include: .} end
' <<'JSON'
[
  {"image":"ubuntu:26.10", "postgres":"19", "latest":true},
  {"image":"ubuntu:26.04", "postgres":"19", "latest":true},
  {"image":"ubuntu:24.04", "postgres":"18"},
  {"image":"ubuntu:22.04", "postgres":"skip"},
  {"image":"debian:forky", "postgres":"19", "latest":true},
  {"image":"debian:13",    "postgres":"18", "latest":true},
  {"image":"debian:12",    "postgres":"18"},
  {"image":"debian:11",    "postgres":"skip"},
  {"image":"almalinux:10", "postgres":"skip", "latest":true},
  {"image":"almalinux:9",  "postgres":"skip"},
  {"image":"almalinux:8",  "postgres":"skip"}
]
JSON

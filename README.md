# LCKit

**LCKit** (Linux + Caddy Kit) is a modular Bash toolkit: [Caddy](https://caddyserver.com) as reverse proxy / TLS / static front-end, optional MariaDB, PHP-FPM, and PostgreSQL 18, plus app-unit management for Go/Rust/any HTTP backend, and China public mirrors.

- **License**: Apache License 2.0
- **Implementation note**: Independent implementation. Product ideas only; **not** derived from GPL sources.
- **CLI**: `lckit`

Chinese: [README_CN.md](README_CN.md) · Docs: [docs/README.md](docs/README.md) · [docs/zh/README.md](docs/zh/README.md)

## Features

New installs use the Caddy stable channel, MariaDB 13.1 (rolling), PHP-FPM 8.6
and PostgreSQL 18. Package repositories supply the latest available patch
within each series. Use `--series 12.3` for MariaDB LTS. For an existing
PostgreSQL cluster, follow the [same-major update steps](docs/en/db.md).

| Capability | Command |
|------------|---------|
| Interactive stack setup | `lckit setup` |
| Install MariaDB / PostgreSQL **after** setup | `lckit db install mariadb\|postgresql` |
| Install PHP-FPM **after** setup | `lckit php install` |
| PHP extensions | `lckit php ext install ...` |
| Sites (static / php / proxy) | `lckit site add\|list\|show\|rm` |
| Backend systemd units | `lckit app add\|list\|rm\|start\|stop\|restart\|status` |
| Package mirrors | `lckit mirror show\|set\|apply\|list` |
| Environment health check | `lckit doctor` |

After installing Caddy, a default static welcome site is created at `/data/web/default`.

## Supported systems

[`lckit setup`](lib/os.sh) checks the distribution and version in `/etc/os-release`.
Run it as root on a host with Bash, systemd and network access to the package repositories.

| Linux distribution | Versions accepted by setup | Package manager |
| --- | --- | --- |
| Enterprise Linux (RHEL, AlmaLinux, Rocky Linux, Oracle Linux, CentOS Stream) | 8, 9, 10 | DNF |
| Debian | 11, 12, 13, 14 ([Forky](https://www.debian.org/releases/forky/), testing) | APT |
| Ubuntu LTS | 22.04, 24.04, 26.04 | APT |
| Ubuntu interim | 26.10 | APT |

Package availability depends on the distribution, CPU architecture and selected
[mirror](docs/en/mirror.md). Check the upstream repository for each optional component.

**PostgreSQL** defaults to 18. For a fresh installation, set `PG_MAJOR=19` if
the PostgreSQL repository provides version 19 for your platform. PostgreSQL 19
was verified on Debian 13 (amd64). To migrate an existing cluster, follow the
[PostgreSQL major upgrade guide](https://www.postgresql.org/docs/19/pgupgrade.html).
Changing `PG_MAJOR` alone does not migrate data.

### Installation checks

[Verify installation](https://github.com/houseme/lckit/actions/workflows/install.yml)
runs on pushes to `main` and on pull requests. Each job boots a disposable amd64
systemd container, runs `lckit setup` and checks the default Caddy site over HTTP.
Database jobs also verify password authentication, the requested PostgreSQL major
and a write that survives a service restart.

Use **Run workflow** to select one image, `latest` (Ubuntu 26.04 and 26.10,
Debian 13 and Forky, AlmaLinux 10) or `all` (the full [image matrix](scripts/install-matrix.sh)).
The `postgres` input accepts `auto`, `skip`, `18` or `19`. Auto skips PostgreSQL
on older or EL images without a selected package combination. AlmaLinux represents
the EL family. The checks do not cover PHP or MariaDB.

## Install

```bash
# one file
curl -fsSL https://raw.githubusercontent.com/houseme/lckit/main/lckit -o lckit
chmod +x lckit
sudo ./lckit setup

# or clone the repository
git clone https://github.com/houseme/lckit.git
cd lckit
chmod +x lckit
sudo ./lckit setup
```

The CLI is installed to `/usr/local/bin/lckit`.

## Add databases / PHP later

You can skip DB/PHP during first setup:

```bash
sudo lckit db install mariadb
sudo lckit db install postgresql
sudo lckit php install --version 8.6
sudo lckit php ext install common redis imagick

lckit db status
lckit php status
lckit doctor
```

- Omit `--password` to generate a strong random secret under `/var/lib/lckit/secrets/` (`0700`/`0600`)
- Databases listen on `127.0.0.1` only
- Basic memory-based tuning for MariaDB / PostgreSQL / PHP-FPM / opcache

## Quick start

```bash
# Static site (custom docroot)
sudo lckit site add -d example.com -t static -r /data/web/example.com

# Go / Rust reverse proxy
sudo lckit app  add --name api --bin /opt/api/api --port 8080 --workdir /opt/api
sudo lckit site add -d api.example.com -t proxy --upstream http://127.0.0.1:8080

# PHP site
sudo lckit site add -d blog.example.com -t php

# China mirror
sudo lckit mirror set tuna
```

## Repository layout

```
lckit/
├── lckit                 # CLI entry
├── lib/                  # modules
├── share/default-site/   # default static page
├── docs/                 # bilingual usage guides
├── README.md             # this file (English)
├── README_CN.md          # Chinese README
└── LICENSE               # Apache-2.0
```

## Thanks

Thanks to the broader open-source ecosystem — Caddy, MariaDB, PostgreSQL, PHP, and community “web stack installer” ideas.

## License

```
Copyright 2026 LCKit contributors

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
```

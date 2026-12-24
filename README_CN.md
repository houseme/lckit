# LCKit

**LCKit**（Linux + Caddy Kit）是一款模块化 Bash 工具：以 [Caddy](https://caddyserver.com) 为反向代理 / TLS / 静态站前端，可选安装 MariaDB、PHP-FPM、PostgreSQL 18，并提供 Go / Rust 等 HTTP 后端的应用单元与站点管理，支持国内公共镜像。

- **协议**：Apache License 2.0  
- **实现声明**：本仓库为**独立实现**，仅借鉴「Linux + Caddy 栈管理」的产品思想，**不**基于 GPL 源码改写。  
- **主命令**：`lckit`

English: [README.md](README.md) · 文档：[docs/zh/README.md](docs/zh/README.md) · [docs/README.md](docs/README.md)

## 功能

新安装默认使用 Caddy 稳定通道、MariaDB 13.1（滚动稳定版）、PHP-FPM 8.6 和 PostgreSQL 18。
各系列的补丁版本由软件源提供。需要 MariaDB 长期支持版时指定 `--series 12.3`。
已有 PostgreSQL 集群请参考[同大版本更新步骤](docs/zh/db.md)。

| 能力 | 命令 |
|------|------|
| 交互安装栈 | `lckit setup` |
| **安装后补装** MariaDB / PostgreSQL | `lckit db install mariadb\|postgresql` |
| **安装后补装** PHP-FPM | `lckit php install` |
| PHP 扩展 | `lckit php ext install ...` |
| 站点（static / php / proxy） | `lckit site add\|list\|show\|rm` |
| 后端应用 systemd 单元 | `lckit app add\|list\|rm\|start\|stop\|restart\|status` |
| 镜像源 | `lckit mirror show\|set\|apply\|list` |
| 环境体检 | `lckit doctor` |

安装 Caddy 后会自动创建默认静态欢迎站：`/data/web/default`。

## 支持系统

| 系统 | 安装器接受的版本 | 包管理器 |
| --- | --- | --- |
| Enterprise Linux（RHEL、AlmaLinux、Rocky Linux、Oracle Linux、CentOS Stream） | 8、9、10 | DNF |
| Debian | 11、12、13、14（[Forky](https://www.debian.org/releases/forky/)，测试版） | APT |
| Ubuntu LTS | 22.04、24.04、26.04 | APT |
| Ubuntu 非 LTS | 26.10 | APT |

安装需要 root、Bash、systemd 以及可访问的软件源。可选组件的供应情况取决于发行版、架构和镜像源。
PostgreSQL 默认安装 18。全新安装可在软件源支持时指定 `PG_MAJOR=19`，修改变量不会迁移已有数据库。

### 安装验证

[Verify installation](https://github.com/houseme/lckit/actions/workflows/install.yml)
在推送到 `main` 和提交 PR 时自动运行。在 **Run workflow** 中可以选择单个镜像、
`latest`（Ubuntu 26.04、26.10，Debian 13、Forky 和 AlmaLinux 10）或 `all`（[全部镜像](scripts/install-matrix.sh)）。
`postgres` 可选 `auto`、`skip`、`18` 或 `19`，自动模式按镜像选择数据库版本或跳过数据库。

每个安装任务在独立的 amd64 systemd 容器中运行 `lckit setup` 并通过 HTTP 检查 Caddy 默认站点。
数据库任务还会核对密码认证、大版本和重启后的数据。EL 系列以 AlmaLinux 为代表，暂不验证 PHP 和 MariaDB。

## 安装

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

安装结束后 CLI 位于 `/usr/local/bin/lckit`。

## 安装后补装数据库 / PHP

```bash
sudo lckit db install mariadb
sudo lckit db install postgresql
sudo lckit php install --version 8.6
sudo lckit php ext install common redis imagick

lckit db status
lckit php status
lckit doctor
```

- 省略 `--password` 时生成随机密码，存放在 `/var/lib/lckit/secrets/`（`0700`/`0600`）
- 数据库仅监听 `127.0.0.1`
- 已对 MariaDB / PostgreSQL / PHP-FPM / opcache 做基础内存调优

## 快速开始

```bash
# 静态站（自定义目录）
sudo lckit site add -d example.com -t static -r /data/web/example.com

# Go / Rust 反向代理
sudo lckit app  add --name api --bin /opt/api/api --port 8080 --workdir /opt/api
sudo lckit site add -d api.example.com -t proxy --upstream http://127.0.0.1:8080

# PHP
sudo lckit site add -d blog.example.com -t php

# 国内镜像
sudo lckit mirror set tuna
```

## 仓库结构

```
lckit/
├── lckit                 # CLI 入口
├── lib/                  # 模块
├── share/default-site/   # Caddy 默认静态页
├── docs/                 # 中英文使用指南
│   ├── zh/  en/
│   └── README.md
├── README.md             # 英文
├── README_CN.md          # 中文
└── LICENSE               # Apache-2.0
```

## 致谢

感谢 Caddy、MariaDB、PostgreSQL、PHP 等开源生态，以及社区中各类 Web 栈一键安装思路的启发。

## License

Apache License 2.0，见 [LICENSE](LICENSE)。

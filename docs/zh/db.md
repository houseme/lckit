# lckit db — 数据库安装与状态

[← 返回文档首页](README.md) · [English](../en/db.md)

在 **setup 之后** 安装 MariaDB 或 PostgreSQL，或查看状态。

## 子命令

```bash
sudo lckit db install mariadb [--series 13.1] [--password SECRET]
sudo lckit db install postgresql [--password SECRET]
lckit db status
lckit db help
```

## 说明

- 省略 `--password` 时生成随机强密码，写入 `/var/lib/lckit/secrets/`（目录 `0700`，文件 `0600`）
  - MariaDB: `mariadb_root`
  - PostgreSQL: `postgresql_postgres`
- 仅监听 **127.0.0.1**
- 按机器内存做基础调优（buffer pool / shared_buffers 等）

## 示例

```bash
sudo lckit db install mariadb
sudo lckit db install mariadb --series 12.3
sudo lckit db install postgresql

# 读取密码
sudo cat /var/lib/lckit/secrets/mariadb_root
sudo cat /var/lib/lckit/secrets/postgresql_postgres

# 连接
mariadb -uroot -p"$(sudo cat /var/lib/lckit/secrets/mariadb_root)"
sudo -u postgres psql
```

## 更新已有 PostgreSQL 18 集群

先备份集群，再用带大版本号的软件包更新至 18 系列的最新补丁。安装命令会生成凭据，在 EL 上还会初始化集群。
软件包更新可能重启数据库，请安排维护时间。

```bash
# 已启用 PGDG 的 Debian / Ubuntu
sudo apt-get update
sudo apt-get install --only-upgrade postgresql-18 postgresql-client-18
sudo -u postgres psql -c 'SHOW server_version;'
```

使用 PGDG 的 EL 系统可执行 `sudo dnf upgrade 'postgresql18*'`。若服务端包有更新，请在维护窗口重启 `postgresql-18`。

## 状态

```bash
lckit db status
lckit doctor
systemctl status mariadb
systemctl status postgresql
```

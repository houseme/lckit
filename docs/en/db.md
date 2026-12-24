# lckit db — Database install & status

[← Back to docs home](../README.md) · [中文](../zh/db.md)

Install MariaDB or PostgreSQL **after** `setup`, or inspect status.

## Subcommands

```bash
sudo lckit db install mariadb [--series 13.1] [--password SECRET]
sudo lckit db install postgresql [--password SECRET]
lckit db status
lckit db help
```

## Notes

- If `--password` is omitted, a strong random password is stored under `/var/lib/lckit/secrets/` (`0700`/`0600`)
  - MariaDB: `mariadb_root`
  - PostgreSQL: `postgresql_postgres`
- Services listen on **127.0.0.1** only
- Basic memory-based tuning (buffer pool / shared_buffers, etc.)

## Examples

```bash
sudo lckit db install mariadb
sudo lckit db install mariadb --series 12.3
sudo lckit db install postgresql

# read secrets
sudo cat /var/lib/lckit/secrets/mariadb_root
sudo cat /var/lib/lckit/secrets/postgresql_postgres

# connect
mariadb -uroot -p"$(sudo cat /var/lib/lckit/secrets/mariadb_root)"
sudo -u postgres psql
```

## Updating an existing PostgreSQL 18 cluster

Back up the cluster first. Use the versioned packages to stay on 18.x.
The installation command generates credentials and initializes a new cluster on EL.
An update can restart the database.

```bash
# Debian / Ubuntu with PGDG
sudo apt-get update
sudo apt-get install --only-upgrade postgresql-18 postgresql-client-18
sudo -u postgres psql -c 'SHOW server_version;'
```

On EL with PGDG, use `sudo dnf upgrade 'postgresql18*'` and restart
`postgresql-18` during a maintenance window if the server package changed.

## Status

```bash
lckit db status
lckit doctor
systemctl status mariadb
systemctl status postgresql
```

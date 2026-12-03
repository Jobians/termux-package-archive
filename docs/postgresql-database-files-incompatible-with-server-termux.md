# Fix "database files are incompatible with server" After PostgreSQL Upgrade (Termux)

**Error:** `FATAL: database files are incompatible with server` · `The data directory was initialized by PostgreSQL version 17, which is not compatible with this version 18` · `pg_ctl: control file appears to be corrupt`

If PostgreSQL stopped working in Termux after `pkg upgrade`, this guide shows how to fix the error without losing your data. It works for any PostgreSQL major version upgrade (for example 16 → 17 or 17 → 18) on Android (aarch64).

> **Applies to:** Termux (Android, aarch64) · PostgreSQL 17 → 18

## Symptoms

After running `pkg upgrade`, PostgreSQL refuses to start:

```text
pg_ctl: another server might be running; trying to start server anyway
waiting for server to start....2026-12-03 05:21:08.208 GMT [7461] FATAL:  database files are incompatible with server
2026-12-03 05:21:08.208 GMT [7461] DETAIL:  The data directory was initialized by PostgreSQL version 17, which is not compatible with this version 18.7.
pg_ctl: control file appears to be corrupt
```

## Cause

PostgreSQL major versions (17 → 18) use an incompatible on-disk format. The new binaries cannot read a data directory created by the old version.

> The message `control file appears to be corrupt` is misleading. **Your data is not corrupted.** It is just the wrong version.

The fix: temporarily run the old PostgreSQL 17 binaries, dump all data, then re-initialize with PostgreSQL 18 and restore.

---

## Step 1: Download and Extract PostgreSQL 17

```bash
mkdir -p $TMPDIR/pg17 && cd $TMPDIR/pg17
curl -L -O https://github.com/Jobians/termux-package-archive/releases/download/postgresql-17.0/postgresql-17.0-aarch64-bundle.zip
unzip postgresql-17.0-aarch64-bundle.zip
for f in *.deb; do dpkg-deb -x "$f" $TMPDIR/pg17/root; done
```

## Step 2: Start PostgreSQL 17 and Dump All Data

```bash
export PG17_PREFIX="$TMPDIR/pg17/root/data/data/com.termux/files/usr"
export LD_LIBRARY_PATH="$PG17_PREFIX/lib"

$PG17_PREFIX/bin/pg_ctl -D $PREFIX/var/lib/postgresql start
$PG17_PREFIX/bin/pg_dumpall > ~/pg17_backup.sql
$PG17_PREFIX/bin/pg_ctl -D $PREFIX/var/lib/postgresql stop
unset LD_LIBRARY_PATH
```

**Verify the dump has data before continuing:**

```bash
ls -lh ~/pg17_backup.sql
head -n 20 ~/pg17_backup.sql
```

If the file is empty or tiny, **stop here** and do not continue to Step 3. Step 3 deletes the old data directory.

## Step 3: Initialize PostgreSQL 18, Restore, and Clean Up

```bash
cd ~
rm -rf $PREFIX/var/lib/postgresql
initdb -D $PREFIX/var/lib/postgresql
pgstart
psql -d postgres -f ~/pg17_backup.sql
```

Confirm your databases are back:

```bash
psql -d postgres -c '\l'
```

Once everything works, clean up:

```bash
rm -rf $TMPDIR/pg17
```

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `error while loading shared libraries` when starting PG17 | Make sure `LD_LIBRARY_PATH` is exported and points to `$PG17_PREFIX/lib`. |
| `pg_ctl: could not start server` | Check the log or run `pgrep -a postgres`. Remove a stale `postmaster.pid` if no server is running. |
| `pg_dumpall` fails to connect | Confirm PG17 started successfully, then retry. |
| `psql` restore shows `role "x" already exists` | Harmless. `initdb` already created the default superuser. |
| Something went wrong after Step 3 | Stop the server, delete the new data directory, run `initdb` again, and re-run the restore from `~/pg17_backup.sql`. |

---

## Prevent This in the Future

Hold the PostgreSQL package so `pkg upgrade` doesn't bump the major version:

```bash
apt-mark hold postgresql
```

To upgrade deliberately later:

```bash
apt-mark unhold postgresql
```

Always take a `pg_dumpall` backup **before** a major version upgrade:

```bash
pg_dumpall > ~/pg_backup_$(date +%F).sql
```

## Summary

1. Run PG17 binaries from `$TMPDIR` and `pg_dumpall`.
2. Delete the old data directory, run `initdb` with PG18, and restore the dump.
3. Hold the package to avoid repeat surprises.

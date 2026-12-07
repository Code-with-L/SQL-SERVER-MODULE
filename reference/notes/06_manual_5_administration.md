# 📓 Manual 5 — SQL Server Administration

> **Source:** `SQL Server Administration.pdf` (109 pages), added separately from the
> four original manuals. It is the *Database Administration with MS SQL Server*
> user manual and follows the classic admin curriculum.

---

## The ten sections

| # | Section | Our script | Status |
|---|---|---|---|
| 1 | Basics (system databases) | `01_databases/03_instances_editions_auth.sql` | ✅ |
| 2 | Backup & Restore | `08_administration/01_backup_and_restore.sql` | ✅ **executed** |
| 3 | Logins, Users, Permissions | `08_administration/02_logins_users_permissions.sql` | ✅ |
| 4 | Managing Roles | `08_administration/03_roles.sql` | ✅ |
| 5 | Database Mail | `08_administration/04_database_mail.sql` | 📄 documented only |
| 6 | Blocking & Deadlock | `06_monitoring/02..03` | ✅ |
| 7 | Table Partitioning | `08_administration/06_table_partitioning.sql` | ✅ **executed** |
| 8 | Snapshots & Contained Databases | `04_snapshots/…` + `08_administration/07_contained_databases.sql` | ◐ |
| 9 | Import / Export Data | `08_administration/08_import_export.sql` | 📄 documented only |
| 10 | Database Encryption (TDE) | `08_administration/09_tde_encryption.sql` | 📄 documented only |

**Legend:** ✅ runnable and covered · ◐ partly · 📄 written but needs
credentials, SMTP, or your approval before it can run.

---

## The big ideas worth remembering

### Backup & Restore

**Recovery models decide what the log does:**

| Model | Log behaviour | Point-in-time restore? |
|---|---|---|
| `SIMPLE` | truncates automatically | ❌ only to the last backup |
| `FULL` | grows until a log backup | ✅ |
| `BULK_LOGGED` | bulk ops minimally logged | partially |

**Three backup types, one restore chain:**
```
FULL → DIFFERENTIAL (optional) → LOG → LOG → … → WITH RECOVERY
```
- A **differential** contains *everything since the last FULL* — it is not incremental.
- The restore chain must be applied **in order**, and the last one uses `WITH RECOVERY`.
- Switching to `FULL` does not create a log chain: **take a full backup first**, or log backups are unrestorable.

> **"If you have never restored a backup, you do not have any backups."**

The script proved it: `HR` was emptied to 0 rows, and the restored copy came back with every row.

### Logins vs Users vs Roles

```
SERVER   → LOGIN  → (maps to)
DATABASE → USER   → member of → ROLE → granted → PERMISSION
```

- A **LOGIN** gets you onto the server. It gives you nothing inside a database.
- A **USER** is per-database. Permissions are granted to users or roles.
- A **ROLE** is a group of permissions.

`GRANT` adds · `REVOKE` removes · **`DENY` always wins**, even against `db_owner`.

An **orphaned user** is a database user whose login no longer exists (typical after a restore to another server). Detect by comparing SIDs.

### Table Partitioning

One table, several physical sections on disk. The four-step recipe:

```
1. FILEGROUPS            where each partition lives
2. PARTITION FUNCTION    value  -> partition number
3. PARTITION SCHEME      partition number -> filegroup
4. CREATE TABLE ... ON scheme(column)
```

Two gotchas:
- **`RANGE RIGHT` vs `RANGE LEFT`** decides who owns the boundary value.
  For dates, `RANGE RIGHT` is usually what you mean.
- Any **clustered index / primary key must include the partition column**, or
  `Msg 1908` stops you.

The payoff is partition elimination and `SWITCH` (moving a year of data out
instantly, as metadata only).

### TDE (Transparent Data Encryption)

Encrypts files **at rest**: `.mdf`, `.ldf`, `.bak`.

The key hierarchy:
```
Service Master Key → Database Master Key → Certificate → Database Encryption Key
```

- Protects stolen **files**, not stolen **access**.
- **Lose the certificate → lose the backup.** Back it up elsewhere.
- Enabling TDE also encrypts `tempdb` instance-wide.

### Database Mail

`sp_send_dbmail` **queues** the message and returns immediately. A successful
return means *queued*, not *sent* — check `sysmail_event_log` for the truth.

### Import / Export

The asymmetry that explains most failures:

| Direction | Runs as | Can write/read |
|---|---|---|
| **Export** (query → file) | **you**, the client | anywhere you can |
| **Import** (file → table) | the **SQL Server service** | only where *its* account can |

`NT Service\MSSQLSERVER` cannot read your Documents folder. That is why
`BULK INSERT` from `C:\Users\...` gives `Msg 4861`.

---

## Doc vs SQL Server 2025

Same pattern as the other manuals: the *concepts* hold, a few *syntax details*
have moved on.

| In the doc | On SQL Server 2025 |
|---|---|
| `sp_addrolemember` | prefer `ALTER ROLE … ADD MEMBER` |
| `CREATE TABLE x (LIKE y)` — if you see it in examples | **not T-SQL.** Use explicit columns or `SELECT … INTO` |
| `WITH MOVE` in restores | still required, unchanged |
| SQL authentication examples | this instance is Windows-only (`IsIntegratedSecurityOnly = 1`) |

---

## Self-check

1. Which recovery model lets you restore to a point in time, and what must happen to the log under it?
2. You have FULL + two LOG backups. What `WITH` clause do the first two restores need, and the last?
3. What is the difference between a LOGIN and a USER?
4. Which permission beats a `GRANT`, always?
5. Name the four steps of table partitioning, in order.
6. What does `RANGE RIGHT` do with a boundary value?
7. Why can `BULK INSERT` read a file in `C:\Program Files\...\Backup` but not in `Documents`?
8. What is lost forever if you lose the TDE certificate?

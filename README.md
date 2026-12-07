<div align="center">

<p align="center">
  <img src="reference/assets/banner.svg" alt="Microsoft SQL Server — black obsidian abstract banner" width="900">
</p>

<p align="center">
  <a href="https://www.microsoft.com/en-us/sql-server"><img src="https://img.shields.io/badge/SQL%20Server-2025-1a2130?style=for-the-badge&labelColor=0d1017&logo=microsoftsqlserver&logoColor=8fa2c8" alt="SQL Server 2025 - opens the Microsoft SQL Server site"></a>
  <a href="https://www.microsoft.com/en/sql-server/sql-server-downloads"><img src="https://img.shields.io/badge/Edition-Enterprise%20Developer-1a2130?style=for-the-badge&labelColor=0d1017" alt="Edition: Enterprise Developer - opens Microsoft SQL Server downloads"></a>
  <a href="https://learn.microsoft.com/en-us/sql/relational-databases/security/choose-an-authentication-mode?view=sql-server-ver17"><img src="https://img.shields.io/badge/Auth-Windows%20Authentication-1a2130?style=for-the-badge&labelColor=0d1017" alt="Auth: Windows - opens Microsoft Learn on authentication modes"></a>
  <a href="https://github.com/Code-with-L/SQL-SERVER-MODULE/tree/main/reference/notes"><img src="https://img.shields.io/badge/Manuals-4%20converted-1a2130?style=for-the-badge&labelColor=0d1017" alt="Manuals - opens the course notes folder"></a>
  <a href="https://github.com/Code-with-L/SQL-SERVER-MODULE/tree/main/practice"><img src="https://img.shields.io/badge/Course-In%20Progress-374a6e?style=for-the-badge&labelColor=0d1017" alt="Course - opens the practice folder"></a>
</p>

</div>

---

## 📖 About This Repository

A hands-on learning repository built alongside **four official SQL Server course manuals**.
Everything here is reconstructed from scratch — database schemas, scripts, and notes — so
that the repository itself tells the story of the course.

> **Design principle:** *databases are not stored in Git — only the scripts that build them are.*
> Every schema change in this project exists as a numbered `.sql` file, so any database
> can be rebuilt from an empty SQL Server instance at any point in time.

---

## 🖥️ Live Environment

| Property | Value |
|---|---|
| **Instance name** | `MSSQLSERVER` *(default instance)* |
| **Server name** | `LEOKINGXLING` |
| **Engine** | SQL Server 2025 (17.0.1000.7) |
| **Edition** | Enterprise Developer Edition (64-bit) |
| **Authentication** | Windows Authentication (no SQL password stored anywhere) |
| **Collation** | `SQL_Latin1_General_CP1_CI_AS` — *CI* = Case-Insensitive, *AS* = Accent-Sensitive |
| **Course database** | `StudentRecordsDB` (course schema) · `BikeStores` (sample data) |
| **OS** | Windows 10 Home (ARM64) |

### System Databases

| Database | Purpose |
|---|---|
| `master` | Servers, logins, database metadata. **SQL Server cannot start without it.** |
| `model` | **Template** — every new database is cloned from this one. |
| `msdb` | Scheduled jobs, backup history (SQL Agent). |
| `tempdb` | Scratch space for temp tables and sorts. **Rebuilt from scratch on every restart.** |

> ⚠️ **Never create user objects in a system database.** `master` must be available at all
> times, and custom tables there can break upgrades and service packs.

---

## 📚 Course Roadmap

Built strictly from the four lecturer manuals, in dependency order.

### Part 1 — Installation & Configuration `◐`
- [x] Create a database
- [x] Inspect `.mdf` data files and `.ldf` transaction logs
- [x] Understand the `model` template
- [x] Read `collation_name` and decode `CI` / `AS`
- [x] Read `compatibility_level` and understand 2005 vs 2025 differences
- [ ] Editions — Enterprise, Standard, Express, Developer
- [ ] Default instance vs named instances
- [ ] Multiple instances on one machine
- [ ] Service accounts
- [ ] Windows vs Mixed authentication
- [ ] Collation in depth & per-column collation

**Scripts:** [`reference/scripts/01_databases/`](reference/scripts/01_databases) ·
**Notes:** [Manual 1](reference/notes/01_manual_1_installation.md)

### Part 2 — Tables & Database Objects `◔`
- [ ] Data types & the 7 categories
- [ ] `CREATE TABLE` — the six course tables
- [ ] Permanent tables  ⬅️ **next**
- [ ] Temporary tables (`#`)
- [ ] Table variables (`@`)
- [ ] `IDENTITY` and seeding
- [ ] `NULL` vs `NOT NULL`
- [ ] Primary keys, foreign keys, `UNIQUE`
- [ ] Computed columns (`AS (...)`)
- [ ] Permissions and `GRANT`

**Scripts:** [`reference/scripts/02_tables/`](reference/scripts/02_tables) ·
[`reference/scripts/03_security/`](reference/scripts/03_security) ·
**Notes:** [Manual 2](reference/notes/02_manual_2_tables.md)

### Part 3 — Snapshots & Replication `⬜`
- [ ] Database snapshots
- [ ] Copy-on-write behaviour
- [ ] Creating and reverting snapshots
- [ ] Snapshot / transactional / merge replication
- [ ] Replication agents

<p align="center">
  <img src="reference/assets/copyonwrite.svg" alt="Animated copy-on-write: the snapshot starts at 8 MB and grows only as the source database's pages change" width="100%">
</p>

**Scripts:** [`reference/scripts/04_snapshots/`](reference/scripts/04_snapshots) ·
[`reference/scripts/05_replication/`](reference/scripts/05_replication) ·
**Notes:** [Manual 3](reference/notes/03_manual_3_snapshots_replication.md)

### Part 4 — Monitoring & Troubleshooting `⬜`
- [ ] SQL Server Profiler
- [ ] SQL Trace
- [ ] Workload analysis
- [ ] Locking and blocking
- [ ] Deadlocks
- [ ] Isolation levels
- [ ] Database Engine Tuning Advisor

<p align="center">
  <img src="reference/assets/deadlock.svg" alt="Animated deadlock: two transactions each hold a lock the other needs, forming a cycle, then SQL Server rolls back the cheaper transaction as victim" width="100%">
</p>

<p align="center">
  <img src="reference/assets/isolation.svg" alt="Animated isolation level matrix: how each of the five levels handles dirty reads, non-repeatable reads, phantoms, lost updates and blocking" width="100%">
</p>

**Scripts:** [`reference/scripts/06_monitoring/`](reference/scripts/06_monitoring) ·
**Notes:** [Manual 4](reference/notes/04_manual_4_monitoring.md)

### Part 5 — Administration (the added manual) `◔`
- [x] System databases
- [x] Backup & Restore — full, differential, log, restore chain
- [x] Logins, users, permissions
- [x] Roles (fixed, user-defined, nested)
- [ ] Database Mail
- [x] Blocking & deadlock *(see Part 4)*
- [x] Table partitioning
- [ ] Contained databases *(needs an instance-level setting)*
- [ ] Import / Export
- [ ] TDE encryption *(needs your approval)*

**Scripts:** [`reference/scripts/08_administration/`](reference/scripts/08_administration) ·
**Notes:** [Manual 5](reference/notes/06_manual_5_administration.md)

---

## 🧱 The Course Schema

Six permanent tables, following the lecturer's specification.

<p align="center">
  <img src="reference/assets/schema.svg" alt="Animated ER diagram: three lookup tables feed CustomerAddress, and Customer plus CustomerAddress are joined by the CustomerToCustomerAddress junction table" width="100%">
</p>

### 🧠 Why the junction table exists

One customer can have **many** addresses. One address can belong to **many** customers.
That is a **many-to-many** relationship, and T-SQL cannot express it with a single foreign key.

The solution is a **third table** whose rows *are* the links. Every many-to-many
relationship in every database you will ever meet follows this pattern.

### Key column reference

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `Customer.CustomerID` | `int IDENTITY(1,1)` | `PRIMARY KEY` | Auto-generated, never reused |
| `Customer.CustomerName` | `varchar(50)` | `NOT NULL UNIQUE NONCLUSTERED` | |
| `Customer.CreditLine` | `smallmoney` | `NULL` | *smallmoney* = 4 decimals |
| `Customer.AvailableCredit` | — | `AS (CreditLine - OutstandingBalance)` | **Computed** — not stored, recalculated on read |
| `AddressType.AddressTypeID` | `tinyint IDENTITY(1,1)` | `PRIMARY KEY` | *tinyint* = 0–255 only, deliberate space saving |

---

## 🚲 Sample Database: BikeStores

A second, complete sample database used for realistic practice queries.
It ships as four scripts in [`reference/scripts/07_bikestores/`](reference/scripts/07_bikestores):

| # | Script | What it does |
|---|---|---|
| 00 | `00_create_database.sql` | **Creates the `BikeStores` database** (the package forgot this step) |
| 01 | `01_create_objects.sql` | Creates schemas `production` and `sales`, then 9 tables |
| 02 | `02_load_data.sql` | Inserts the sample rows (~9,000 statements, ~1.2 MB) |
| 99 | `99_drop_all_objects.sql` | Drops the tables and schemas when you want to start over |

### Run order

```sql
-- in SSMS, one after the other:
-- 00, then 01, then 02.   Use 99 only to start fresh.
```

### The two schemas

```
BikeStores
├── production/
│   ├── brands        categories     products       stocks
└── sales/
    ├── customers     stores         staffs
    └── orders        order_items
```

`production` is the catalogue, `sales` the transactions. They are joined by
foreign keys, so this database supports real multi-table queries:

```sql
SELECT c.first_name, c.last_name, o.order_id, o.order_date
FROM  sales.customers c
JOIN  sales.orders   o ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC;
```

> **Provenance:** the BikeStores scripts are © 2017 sqlservertutorial.net and
> keep their original header. `00_create_database.sql` is ours.

---

## 📁 Repository Structure

```text
SQL-SERVER-MODULE/
├── README.md                  # this file
├── practice/                  # ▶ YOUR WORK — scripts & notes you write yourself
│   ├── README.md              # how to use it, what belongs here
│   └── .gitkeep               # holds the empty folder in Git
├── reference/                 # 📘 THE TEXTBOOK — course material, not your work
│   ├── notes/                 # teaching notes, one per lecturer manual
│   │   ├── 01_manual_1_installation.md
│   │   ├── 02_manual_2_tables.md
│   │   ├── 03_manual_3_snapshots_replication.md
│   │   ├── 04_manual_4_monitoring.md
│   │   ├── 05_exercises_and_answers.md
│   │   └── 06_manual_5_administration.md
│   ├── scripts/               # annotated example scripts, Parts 1–4
│   │   ├── 01_databases/      # Part 1 — CREATE DATABASE, filegroups, instances
│   │   ├── 02_tables/         # Part 2 — CREATE TABLE, types, IDENTITY, temp tables
│   │   ├── 03_security/       # Part 2 — GRANT, REVOKE, DENY, roles
│   │   ├── 04_snapshots/      # Part 3 — create / read / drop snapshots
│   │   ├── 05_replication/    # Part 3 — types, agents, inspection queries
│   │   ├── 06_monitoring/     # Part 4 — locks, blocking, deadlocks, isolation
│   │   ├── 07_bikestores/     # Sample DB — build, load and drop BikeStores
│   │   └── 08_administration/ # Part 5 — backup, roles, partitioning, TDE, mail
│   └── assets/                # 11 animated SVG diagrams (no JS, no GIFs)
│       ├── logo.svg ├── banner.svg ├── schema.svg ├── codeeditor.svg
│       ├── gitlog.svg ├── copyonwrite.svg ├── deadlock.svg ├── isolation.svg
│       ├── lockmodes.svg ├── wal.svg └── seekvscan.svg
└── manuals/                   # ❌ not committed — Microsoft PDFs, kept local
```

### Two folders, one job each

| Folder | What lives there | How to read it |
|---|---|---|
| **`practice/`** | **Your** work — your scripts, your exercises, your fixes as you learn | 👈 **Read this first** |
| `reference/` | The textbook I built from your lecturer's manuals | Study alongside the manuals |

**Read `practice/` first if you want to see what you built.** Read `reference/`
first if you want to understand the material.

Your own commits will fill `practice/` over time. The reference stays as it is —
it's the textbook, not the exam paper. The commit that turns this from *my*
repository into *yours* looks like:

```bash
git add practice/01_databases/01-create-student-records-db.sql
git commit -m "practice: create StudentRecordsDB myself"
```

## 🎬 Animated Diagrams

All eleven graphics in this README are hand-written SVG with embedded CSS and SMIL
animation. **No JavaScript, no GIFs, no external services, nothing that phones
home.**

| Asset | What it shows | Animations |
|---|---|---|
| [`banner.svg`](reference/assets/banner.svg) | Microsoft SQL Server — black obsidian abstract banner | one curved obsidian surface, single silver edge-light, grain, just the wordmark |
| [`schema.svg`](reference/assets/schema.svg) | The six-table ER diagram | boxes spring in, FK lines draw themselves, packets travel along them, junction table breathes |
| [`codeeditor.svg`](reference/assets/codeeditor.svg) | Editor typing `CREATE TABLE dbo.Country` | line-by-line typewriter, caret tracks each line, minimap viewport slides, success toast pops |
| [`gitlog.svg`](reference/assets/gitlog.svg) | `git log --graph`, then recovering `SALES.sql` | commits slide up the spine, dashed spine marches, glow breathes |
| [`copyonwrite.svg`](reference/assets/copyonwrite.svg) | Why a 400 GB snapshot takes one second | changed pages flash red and get copied, snapshot grid fills in, size counters tick 8 MB → 1.4 GB, clock spins |
| [`deadlock.svg`](reference/assets/deadlock.svg) | Two transactions forming a cycle | locks grab in sequence, wait states appear, cycle arcs draw, badge spins, victim struck out, `Msg 1205` slides in |
| [`isolation.svg`](reference/assets/isolation.svg) | The five isolation levels vs four anomalies | highlight slides across rows in sync with the master clock, callouts cross-fade, caret blinks |
| [`lockmodes.svg`](reference/assets/lockmodes.svg) | The S/U/X compatibility matrix | an orange wash sweeps the grid lighting each cell, the U/U cell pulses orange, callout fades in |
| [`wal.svg`](reference/assets/wal.svg) | Write-ahead logging | log record flushes before the page changes, power-cut marker hits, undo record fades in, hand sweeps the clock |
| [`seekvscan.svg`](reference/assets/seekvscan.svg) | Index seek vs table scan | a probe dives the B+ tree to one leaf, a red bar sweeps every row of a scan, counters light up |
| [`logo.svg`](reference/assets/logo.svg) | Compact animated logo | three orbits spin at different rates, cylinder bobs, data bands pulse, keywords light up in sequence |

<p align="center">
  <img src="reference/assets/codeeditor.svg" alt="Animated code editor typing CREATE TABLE dbo.Country" width="100%">
</p>

<p align="center">
  <img src="reference/assets/deadlock.svg" alt="Animated deadlock formation and victim selection" width="100%">
</p>

<p align="center">
  <img src="reference/assets/lockmodes.svg" alt="Animated lock mode compatibility matrix, highlighting the surprising Update-vs-Update wait" width="100%">
</p>

<p align="center">
  <img src="reference/assets/wal.svg" alt="Animated write-ahead logging: the log record is flushed before the data page changes, so a committed transaction survives a power cut" width="100%">
</p>

<p align="center">
  <img src="reference/assets/seekvscan.svg" alt="Animated comparison of an index seek reading 3 pages against a table scan reading 144" width="100%">
</p>

<p align="center">
  <img src="reference/assets/logo.svg" alt="SQL Server Module animated logo" width="900">
</p>

### Why inline SVG and not CSS in the markdown?

GitHub **strips `<script>` and `<style>` tags from markdown**, so CSS tricks in a
README do nothing. But GitHub serves `.svg` files as genuine images, and **CSS
and SMIL animations inside an SVG do play** when it is embedded with `<img>`.
So the styling and the animation both live inside the SVG file instead of in
the markdown.

### Accessibility

Every asset honours `prefers-reduced-motion`. If you have **"reduce motion"**
enabled in Windows or macOS, they render as clean static images instead of
animating.

### Where it works

Animations play on the **repo's main page in a browser**. They do **not** animate
in the GitHub mobile app, in the file preview, or in the API/raw view.

To edit any of them: open the `.svg` in a text editor or browser and change the
`<text>` elements. Everything is plain XML — there is no build step.

---

### Two conventions

**Numbering.** Scripts are numbered so they run in order, and each file is
self-contained with `USE` / `GO` where needed.

**Read before running.** Every script is heavily commented with the *why*, not
just the *what*. Scripts that can destroy data are marked `DESTRUCTIVE` at the
top and again at the offending statement.

### Validating before you run

Every script has been syntax-checked with `SET PARSEONLY ON`, which parses T-SQL
without executing a single statement:

```sql
SET PARSEONLY ON;
GO
-- then your script
```

The two files reporting *"database does not exist"* are the ones whose
verification queries reference a database the script has not created yet — they
are expected and correct.

---

## 🔀 Git Workflow

<p align="center">
  <img src="reference/assets/gitlog.svg" alt="Animated terminal: git log output scrolling, then git show recovering a deleted file from commit cdd6efb" width="100%">
</p>

```bash
git status              # what changed?          <- run this most often
git add .               # stage changes
git commit -m "msg"     # save a snapshot
git log --oneline       # view history
git push                # upload to GitHub
```

### Recovering deleted files

Git never truly deletes anything while history exists.

```bash
git show <commit>:<path>              # print an old version
git checkout <commit> -- <path>       # restore it to disk
```

Your original `SALES.sql` — the filegroup exercise with the broken `D:\` paths —
was deleted three commits ago and is still fully recoverable. See the animation
above.

### Useful extras

| Command | Purpose |
|---|---|
| `git diff` | Show line-by-line changes |
| `git log --graph --oneline` | Visualise branch history |
| `git branch -vv` | Show branches + tracking |
| `git remote -v` | List remotes |
| `git switch -c <name>` | Create and switch to a branch |
| `git stash` | Temporarily shelve uncommitted work |
| `git check-ignore -v <file>` | Show *which* `.gitignore` rule matched |

---

## 🧪 Exercises

**[`reference/notes/05_exercises_and_answers.md`](reference/notes/05_exercises_and_answers.md)** —
20 exercises across five difficulty levels, from `DB_NAME()` basics to deadlocks
and lost updates. Answers are in collapsible sections so you cannot see them
by accident.

```
🟢 Level 1  Warm-up           — context, system databases, compatibility level
🟡 Level 2  Data types       — DECIMAL(p,s), NULL, temp table scope
🟠 Level 3  Constraints      — joins, foreign keys, the junction table
🔴 Level 4  Troubleshooting  — the diagnostic ladder, deadlocks, isolation
🔵 Level 5  Snapshots        — copy-on-write, agents, transactional vs merge
```

---

## 📚 Course Notes

| Manual | Topic | Notes |
|---|---|---|
| 1 | Installation, editions, instances, authentication, collation | [Open](reference/notes/01_manual_1_installation.md) |
| 2 | Tables, data types, temp tables, permissions, `GRANT` | [Open](reference/notes/02_manual_2_tables.md) |
| 3 | Database snapshots and replication | [Open](reference/notes/03_manual_3_snapshots_replication.md) |
| 4 | Profiler, locking, deadlocks, isolation levels | [Open](reference/notes/04_manual_4_monitoring.md) |

Each note file is written **from the lecturer manual's own outline**, with the
manuals' terminology, plus the 2005 → 2025 differences called out where they
matter.

---

## 🔒 Security Rules

Non-negotiable in this project:

1. ❌ Never commit a password, token, or connection string
2. ❌ Never write a password into a URL — it lands in `.git/config` in plain text
3. ❌ Never type credentials into this chat
4. ✅ Use Windows Authentication (no SQL password exists at all)
5. ✅ `.gitignore` already excludes `.env`, `*.pfx`, `*.key`, `secrets.json`
6. ✅ Sanitise before publishing — `SELECT LEFT(password,2) + '***'` instead of `SELECT *`

> Once a secret is committed it lives in history **forever**. Deleting the file later
> does not remove it. Prevention is the only real defence.

---

## 🧠 Concept Glossary

| Term | Meaning |
|---|---|
| **Instance** | A separate, self-contained SQL Server installation |
| **Default instance** | `MSSQLSERVER`, reached without naming it |
| **Named instance** | Reached as `SERVER\NAME` |
| **Schema** | A namespace grouping objects — `dbo` is the default |
| **`.mdf`** | Master data file — holds tables and indexes |
| **`.ldf`** | Log data file — records every change for recovery |
| **`IDENTITY`** | Auto-generates and enforces uniqueness |
| **`NULL`** | Value is unknown or not applicable — *not* zero or `''` |
| **Computed column** | Derived on read via `AS (...)`, never stored |
| **Junction table** | Resolves a many-to-many relationship |
| **Collation** | Rules for sorting and comparing text |
| **Compatibility level** | Pins old query optimizer behaviour |
| **Copy-on-write** | Snapshot pages are copied only when the source changes |

---

## 🛡️ Environment Safety Rules

- ✅ **SQL Server is started manually by the user.** Never start, stop, or restart services.
- ✅ Never install, reinstall, upgrade, or uninstall SQL Server.
- ✅ Never create additional instances.
- ✅ Never change server configuration, ports, or authentication modes.
- ✅ **SQL Server being off is not a problem** — the user simply has not started it yet.
- ⚠️ `DROP DATABASE`, `DROP TABLE`, `DELETE` without `WHERE`, and `TRUNCATE TABLE`
  are explained and confirmed before use. **Every time.**

---

## 📄 Source Material

Four lecturer manuals, converted from PDF to searchable text (kept local, never
committed — they are Microsoft-copyrighted documentation):

| Part | Topic | Status |
|---|---|---|
| 1 | Installation, editions, instances, authentication, collation | ✅ converted |
| 2 | Tables, data types, temporary tables, permissions, `GRANT` | ✅ converted |
| 3 | Database snapshots and replication | ✅ converted |
| 4 | Profiler, SQL Trace, locking, deadlocks, isolation levels | ✅ converted |
| 5 | SQL Server Administration (added later) | ✅ converted |
| — | Loading Sample Database (instructions for BikeStores) | ✅ converted |

The **BikeStores** sample database scripts are tracked in Git under
`reference/scripts/07_bikestores/`; the PDFs stay local like the manuals.

> **Note on versioning:** the manuals target **SQL Server 2005** (compatibility level 90).
> This project runs on **SQL Server 2025** (level 170). Core concepts are unchanged, but
> some syntax differs — `DATE`, `TIME`, and `DATETIME2` did not exist in 2005. Where a
> difference matters, it is called out in the relevant script.

---

<div align="center">

**Built one commit at a time.**

`git log --oneline` is the changelog. Every mistake is a commit you can read.

</div>

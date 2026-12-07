-- ============================================================================
-- Script: 01_backup_and_restore.sql
-- Manual : Part 5 - SQL Server Administration, section 2 "Backup & Restore"
-- ============================================================================
--
-- THE IDEA IN ONE LINE
--   A backup is a copy of the database that you can rebuild it from later.
--   Without one, the database file is the only copy - and it lives on disk
--   that fails, gets deleted, or gets corrupted.
--
--   "If you have never restored a backup, you do not have any backups."
--
-- ---------------------------------------------------------------------------
-- RECOVERY MODELS - decides what the log does
-- ---------------------------------------------------------------------------
--   SIMPLE       the log truncates automatically after each checkpoint.
--                The log never grows. You can restore only to the last
--                full or differential backup - NO point in time.
--
--   FULL         every transaction is logged until a LOG BACKUP truncates it.
--                Supports restore to a point in time. The log GROWS if you
--                never back it up.
--
--   BULK_LOGGED  like FULL, but bulk operations are minimally logged.
--
--   New databases inherit the model database's setting.
--
-- ---------------------------------------------------------------------------
-- BACKUP TYPES
-- ---------------------------------------------------------------------------
--   FULL          the whole database. The base of every restore chain.
--   DIFFERENTIAL  only pages changed since the last FULL.
--                 -> smaller and faster, but it needs its FULL parent.
--   LOG           every transaction since the last LOG backup.
--                 -> restore up to a moment in time. Requires FULL or
--                    BULK_LOGGED, and at least one FULL backup first.
--
--   A restore chain looks like:
--       FULL  ->  DIFF (optional)  ->  LOG  ->  LOG  ->  ...
--   You must restore them in order, and the last log needs WITH RECOVERY.
-- ============================================================================

-- ============================================================================
-- WHERE DO BACKUPS GO?
--   The BACKUP command runs as the SQL SERVER SERVICE ACCOUNT, not as you.
--   On this machine that is NT Service\MSSQLSERVER, a virtual account with
--   no write access to your Documents folder - so a backup there fails with
--       Msg 3201 ... Operating system error 5 (Access is denied.)
--
--   The right fix is to write where the service can write: SQL Server's own
--   default backup folder, returned by
--       SELECT SERVERPROPERTY('InstanceDefaultBackupPath');
--   On this server that is
--       C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup
--
--   (You can also copy a .bak somewhere else afterwards with ordinary
--    Windows file permissions, because YOU have access to that folder.)
-- ============================================================================

USE master;
GO

-- ---------------------------------------------------------------------------
-- 0. A scratch database to practise on (the manual calls it HR)
-- ---------------------------------------------------------------------------
IF DB_ID('HR') IS NULL
    CREATE DATABASE HR;
GO

USE HR;
GO

IF OBJECT_ID('dbo.People') IS NULL
CREATE TABLE dbo.People
(
    PersonID  int IDENTITY(1,1) PRIMARY KEY,
    FirstName varchar(50) NOT NULL,
    LastName  varchar(50) NOT NULL
);
GO

INSERT INTO dbo.People (FirstName, LastName)
VALUES ('John', 'Doe'), ('Jane', 'Smith');
GO

-- ---------------------------------------------------------------------------
-- 1. Check the recovery model
-- ---------------------------------------------------------------------------
SELECT name, recovery_model_desc, log_reuse_wait_desc
FROM sys.databases
WHERE name = 'HR';
GO

-- Switch to FULL so log backups become possible AND meaningful.
ALTER DATABASE HR SET RECOVERY FULL;
GO

-- Take a FULL backup right away: switching to FULL does not create a log
-- chain by itself. Without this full backup, LOG backups cannot be restored.
BACKUP DATABASE HR TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\HR_full.bak'
WITH INIT, FORMAT, NAME = 'HR - full';
GO
-- FORMAT  writes a new media header (fails if the file is not a backup).
-- INIT    overwrites any earlier backup in the same file.
-- Without INIT, backups APPEND and the file grows forever.

-- ---------------------------------------------------------------------------
-- 2. Change some data, then take a LOG backup
-- ---------------------------------------------------------------------------
INSERT INTO dbo.People (FirstName, LastName) VALUES ('Mary', 'Ann');
GO

BACKUP LOG HR TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\HR_log1.trn'
WITH INIT, NAME = 'HR - log 1';
GO

-- ---------------------------------------------------------------------------
-- 3. Change data again, then a DIFFERENTIAL backup
-- ---------------------------------------------------------------------------
INSERT INTO dbo.People (FirstName, LastName) VALUES ('Peter', 'Pan');
GO

BACKUP DATABASE HR TO DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\HR_diff.bak'
WITH DIFFERENTIAL, INIT, NAME = 'HR - diff';
GO
-- A differential contains every page changed since the last FULL.
-- It contains everything a previous diff contained, plus more - it is NOT
-- an incremental backup. Restoring needs only FULL + the LAST diff.

-- ---------------------------------------------------------------------------
-- 4. Catastrophe: delete every row.
-- ---------------------------------------------------------------------------
DELETE FROM dbo.People;
GO
SELECT COUNT(*) AS RowsAfterDelete FROM dbo.People;
GO

-- ---------------------------------------------------------------------------
-- 5. RESTORE to a COPY, not over the original.
--
--    Why a copy?  Restoring over HR while you are connected to HR would fail
--    (the database is in use), and it is a destructive operation on a real
--    database. Restoring as HR_restored proves the backup works without
--    risking anything.
--
--    WITH MOVE  is required whenever the destination paths differ from the
--    original ones - otherwise the restore tries to overwrite the original
--    .mdf/.ldf, which is exactly what you want in a real disaster and exactly
--    what you do not want in a test.
-- ---------------------------------------------------------------------------

-- Step 1: the FULL backup, leaving the database in NORECOVERY so more can follow
RESTORE DATABASE HR_restored
FROM DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\HR_full.bak'
WITH NORECOVERY,
     MOVE 'HR'     TO 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\HR_restored.mdf',
     MOVE 'HR_log' TO 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\HR_restored_log.ldf',
     REPLACE;
GO
-- NORECOVERY = "still restoring, do not bring it online yet."
-- REPLACE    = overwrite an existing HR_restored if present.

-- Step 2: the LOG backup (contains Mary Ann)
RESTORE LOG HR_restored
FROM DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\HR_log1.trn'
WITH NORECOVERY;
GO

-- Step 3: the DIFFERENTIAL (contains Peter Pan), then RECOVERY
RESTORE DATABASE HR_restored
FROM DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\HR_diff.bak'
WITH RECOVERY;
GO
-- RECOVERY rolls forward and brings it ONLINE. No restore may follow it.

-- ---------------------------------------------------------------------------
-- 6. Prove it: the deleted rows are back in the copy.
-- ---------------------------------------------------------------------------
SELECT COUNT(*) AS RowsInRestoredCopy, MIN(PersonID) AS MinID, MAX(PersonID) AS MaxID
FROM HR_restored.dbo.People;
GO
-- 4 rows - the two original, Mary Ann from the log, Peter Pan from the diff.
-- Meanwhile the original HR still has 0 rows, because we restored a copy.

-- ---------------------------------------------------------------------------
-- 7. Verify a backup WITHOUT restoring it
-- ---------------------------------------------------------------------------
RESTORE VERIFYONLY
FROM DISK = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\HR_full.bak';
GO
-- Checks the media header and checksums. Good in a job that runs nightly.

-- ---------------------------------------------------------------------------
-- 8. What backups exist for a database?
-- ---------------------------------------------------------------------------
SELECT
    bs.database_name,
    bs.type,                    -- D = full/diff, L = log
    bs.backup_finish_date,
    bs.backup_size / 1024 / 1024 AS SizeMB,
    bmf.physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bmf.media_set_id = bs.media_set_id
WHERE bs.database_name = 'HR'
ORDER BY bs.backup_finish_date DESC;
GO
-- Useful after a restore request: "which backup is the right one?"

-- ---------------------------------------------------------------------------
-- CLEANUP - the scratch databases we just made
-- DESTRUCTIVE, but only on copies we created ourselves in this exercise.
-- ---------------------------------------------------------------------------
-- IF DB_ID('HR_restored') IS NOT NULL DROP DATABASE HR_restored;
-- IF DB_ID('HR')          IS NOT NULL DROP DATABASE HR;

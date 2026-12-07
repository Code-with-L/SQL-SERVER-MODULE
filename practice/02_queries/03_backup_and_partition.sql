-- ==============================================================
-- 03_backup_and_partition.sql
-- Administration queries that worked on this server.
-- ==============================================================

-- ---------------------------------------------------------------
-- BACKUP HISTORY (msdb remembers every backup ever taken)
-- ---------------------------------------------------------------
SELECT
    bs.database_name,
    bs.type,                     -- D = full, I = differential, L = log
    bs.backup_finish_date,
    bs.backup_size / 1024 / 1024 AS SizeMB,
    bmf.physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily bmf ON bmf.media_set_id = bs.media_set_id
ORDER BY bs.backup_finish_date DESC;
GO

-- Verify a backup WITHOUT restoring it:
-- RESTORE VERIFYONLY FROM DISK = 'C:\...\Backup\HR_full.bak';

-- ---------------------------------------------------------------
-- PARTITIONING (after 08_administration/06_table_partitioning.sql)
-- ---------------------------------------------------------------
USE PartitionDemo;
GO

-- How many rows in each partition?
SELECT
    p.partition_number AS PartitionNo,
    p.rows             AS RowsInIt
FROM sys.partitions p
WHERE p.object_id = OBJECT_ID('dbo.SalesOrders') AND p.index_id = 0
ORDER BY p.partition_number;
GO
-- result: 1 -> 2 rows, 2 -> 3 rows, 3 -> 2 rows

-- Which partition WOULD a value go to? (fast way to reason about boundaries)
SELECT
    v.d AS Value,
    $PARTITION.PF_OrderYear(v.d) AS WouldGoToPartition
FROM (VALUES ('2023-12-31'), ('2024-01-01'), ('2024-12-31'), ('2025-01-01')) v(d);
GO
-- result: 2023-12-31 -> 1, 2024-01-01 -> 2, 2024-12-31 -> 2, 2025-01-01 -> 3

-- ---------------------------------------------------------------
-- WHY IS MY LOG NOT TRUNCATING?
-- ---------------------------------------------------------------
SELECT
    name,
    recovery_model_desc,
    log_reuse_wait_desc       -- the reason, in words
FROM sys.databases
WHERE database_id > 4
ORDER BY name;
GO
-- On this server: StudentRecordsDB -> DATABASE_SNAPSHOT_CREATION,
-- because StudentRecordsDB_snap1 still exists. Drop the snapshot (or
-- back up the log) and the reason goes back to NOTHING.

-- ---------------------------------------------------------------
-- SNAPSHOTS: what do I have, and how big are they?
-- ---------------------------------------------------------------
SELECT
    name,
    DB_NAME(source_database_id) AS SourceDatabase,
    is_read_only,
    create_date
FROM sys.databases
WHERE source_database_id IS NOT NULL;
GO

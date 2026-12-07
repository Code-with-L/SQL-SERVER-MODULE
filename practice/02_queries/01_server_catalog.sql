-- ==============================================================
-- 01_server_catalog.sql
-- The "what is this server?" queries.
-- Run these first in any new session.
-- ==============================================================

USE StudentRecordsDB;
GO

-- Where am I? (returns master if you haven't switched database)
SELECT DB_NAME() AS CurrentDatabase;
GO
-- result: StudentRecordsDB

-- Which SQL Server is this? (the six Manual-1 questions)
SELECT
    SERVERPROPERTY('Edition')                 AS Edition,
    SERVERPROPERTY('InstanceName')            AS InstanceName,      -- NULL = default
    SERVERPROPERTY('ProductVersion')          AS ProductVersion,
    SERVERPROPERTY('IsIntegratedSecurityOnly') AS WindowsAuthOnly;  -- 1 = Windows only
GO
-- result: Enterprise Developer Edition (64-bit) | NULL | 17.0.1000.7 | 1

-- What exists on this server?
SELECT name, state_desc, recovery_model_desc, collation_name
FROM sys.databases
ORDER BY name;
GO

-- Where do this database's files live, and how big are they?
SELECT
    name                AS LogicalName,
    type_desc           AS FileType,     -- ROWS = .mdf/.ndf, LOG = .ldf
    physical_name       AS OnDisk,
    size / 128          AS SizeMB        -- size is in 8 KB pages
FROM sys.database_files;
GO

-- What objects did I create? (tables in the current database)
SELECT
    t.name               AS TableName,
    SUM(p.rows)          AS [RowCount]
FROM sys.tables t
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY t.name
ORDER BY t.name;
GO

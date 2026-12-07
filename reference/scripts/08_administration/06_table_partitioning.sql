-- ============================================================================
-- Script: 06_table_partitioning.sql
-- Manual : Part 5 - section 7 "Table Partitioning"
-- ============================================================================
--
-- WHAT PARTITIONING IS
--   One table, split into several physical sections ("partitions") on disk.
--   Every partition has the SAME columns and constraints - only the ROWS
--   differ. To a query it is still ONE table:
--       SELECT * FROM dbo.SalesOrders WHERE OrderDate >= '2024-01-01'
--   To the storage engine it is several segments.
--
-- WHY BOTHER
--   - backup/maintain one partition quickly (SWITCH, truncate a year)
--   - move old data to cheaper storage by putting old partitions on a
--     slow filegroup
--   - sometimes better queries, because SQL Server can skip whole partitions
--     when the WHERE clause filters on the partition column
--
-- THE FOUR-STEP RECIPE  (memorise this order)
--   1. FILEGROUPS        - where each partition's data physically lives
--   2. PARTITION FUNCTION - maps a VALUE to a partition NUMBER
--   3. PARTITION SCHEME   - maps a partition NUMBER to a FILEGROUP
--   4. CREATE TABLE ... ON <scheme>(<column>)
--
--   Function answers "which partition?"
--   Scheme   answers "which filegroup?"
-- ============================================================================

USE master;
GO

-- ---------------------------------------------------------------------------
-- 0. A scratch database so your course database stays clean
-- ---------------------------------------------------------------------------
IF DB_ID('PartitionDemo') IS NULL
    CREATE DATABASE PartitionDemo;
GO

-- ---------------------------------------------------------------------------
-- 1. FILEGROUPS - one per partition we want
--    For real you'd put these on different disks. On one laptop they're
--    separate files in the same DATA folder - the STRUCTURE is what we learn.
-- ---------------------------------------------------------------------------
USE PartitionDemo;
GO

ALTER DATABASE PartitionDemo ADD FILEGROUP FG_2023;
GO
ALTER DATABASE PartitionDemo ADD FILEGROUP FG_2024;
GO
ALTER DATABASE PartitionDemo ADD FILEGROUP FG_2025;
GO

ALTER DATABASE PartitionDemo
    ADD FILE ( NAME = 'PartitionDemo_2023',
               FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\PartitionDemo_2023.ndf',
               SIZE = 5MB ) TO FILEGROUP FG_2023;
GO
ALTER DATABASE PartitionDemo
    ADD FILE ( NAME = 'PartitionDemo_2024',
               FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\PartitionDemo_2024.ndf',
               SIZE = 5MB ) TO FILEGROUP FG_2024;
GO
ALTER DATABASE PartitionDemo
    ADD FILE ( NAME = 'PartitionDemo_2025',
               FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\PartitionDemo_2025.ndf',
               SIZE = 5MB ) TO FILEGROUP FG_2025;
GO

-- ---------------------------------------------------------------------------
-- 2. PARTITION FUNCTION
--    RANGE RIGHT means the BOUNDARY value belongs to the RIGHT-hand
--    partition. RANGE LEFT puts it in the LEFT-hand one. This is the
--    single detail people get wrong.
--
--    With boundaries ('2024-01-01', '2025-01-01'):
--
--      RANGE RIGHT:   [ < 2024 ] [ 2024 .. 2025 ) [ >= 2025 ]
--      RANGE LEFT :   [ <= 2024 ] [ 2025 ] [ > 2025 ]
--
--    RANGE RIGHT is usually what you want for dates.
-- ---------------------------------------------------------------------------
CREATE PARTITION FUNCTION PF_OrderYear (date)
    AS RANGE RIGHT FOR VALUES ('2024-01-01', '2025-01-01');
GO
-- 2 boundaries -> 3 partitions.

-- ---------------------------------------------------------------------------
-- 3. PARTITION SCHEME - one filegroup per partition, in order
-- ---------------------------------------------------------------------------
CREATE PARTITION SCHEME PS_OrderYear
    AS PARTITION PF_OrderYear
    TO (FG_2023, FG_2024, FG_2025);
GO

-- ---------------------------------------------------------------------------
-- 4. THE TABLE
--    ON PS_OrderYear(OrderDate) is the crucial clause. A table created
--    without it is a normal heap - partitioning silently does nothing.
-- ---------------------------------------------------------------------------
CREATE TABLE dbo.SalesOrders
(
    OrderID   int IDENTITY(1,1),
    OrderDate date          NOT NULL,
    Amount    decimal(10,2) NOT NULL
)
ON PS_OrderYear (OrderDate);
GO
-- Note: no PRIMARY KEY. A partitioned table's clustered index (usually the
-- primary key) must INCLUDE the partition column, or SQL Server raises:
--   Msg 1908: Column 'OrderDate' is partitioning column of the index ...
-- That rule trips up nearly everyone the first time.

-- ---------------------------------------------------------------------------
-- 5. Load rows that straddle every boundary
-- ---------------------------------------------------------------------------
INSERT INTO dbo.SalesOrders (OrderDate, Amount) VALUES
 ('2023-06-15',  120.00),
 ('2023-12-31',  240.00),
 ('2024-01-01',  360.00),   -- exactly on the boundary
 ('2024-07-04',  480.00),
 ('2024-12-31',  600.00),
 ('2025-01-01',  720.00),   -- exactly on the boundary
 ('2025-05-20',  840.00);
GO

-- ---------------------------------------------------------------------------
-- 6. PROVE IT - where did each row physically go?
--    sys.partitions reports one row per partition, with a row count.
-- ---------------------------------------------------------------------------
SELECT
    p.partition_number               AS PartitionNo,
    p.rows                           AS RowsInIt,
    ds.name                          AS FileGroup
FROM sys.partitions p
JOIN sys.indexes  i ON i.object_id = p.object_id AND i.index_id = p.index_id
JOIN sys.data_spaces ds ON ds.data_space_id = i.data_space_id
WHERE p.object_id = OBJECT_ID('dbo.SalesOrders')
  AND p.index_id = 0                       -- 0 = the heap
ORDER BY p.partition_number;
GO
-- Expect:
--   partition 1 (FG_2023): 2 rows  (2023 rows)
--   partition 2 (FG_2024): 3 rows  (2024-01-01 belongs here with RANGE RIGHT)
--   partition 3 (FG_2025): 2 rows

-- Which values are in each partition? $PARTITION reports the number the
-- function would choose for a value - the fastest way to reason about it.
SELECT
    v.d,
    $PARTITION.PF_OrderYear(v.d)      AS WouldGoToPartition
FROM (VALUES ('2023-12-31'), ('2024-01-01'), ('2024-12-31'), ('2025-01-01')) v(d);
GO

-- ---------------------------------------------------------------------------
-- 7. METADATA - see the function and scheme you built
-- ---------------------------------------------------------------------------
SELECT name AS Functions FROM sys.partition_functions
UNION ALL SELECT name FROM sys.partition_schemes;
GO

-- The boundary values themselves live in sys.partition_range_values:
SELECT
    pf.name                          AS FunctionName,
    prv.boundary_id                  AS BoundaryNo,
    prv.value                        AS BoundaryValue
FROM sys.partition_range_values prv
JOIN sys.partition_functions pf ON pf.function_id = prv.function_id
ORDER BY prv.boundary_id;
GO

-- ---------------------------------------------------------------------------
-- 8. WHY IT PAYS OFF - partition elimination
--    The optimiser skips partitions the WHERE clause cannot match.
-- ---------------------------------------------------------------------------
SELECT * FROM dbo.SalesOrders WHERE OrderDate >= '2025-01-01';
GO
-- Only partition 3 is read - check the actual execution plan for
-- "Actual Partition Count".

-- ---------------------------------------------------------------------------
-- 9. The killer feature: SWITCH a partition out instantly
--    Moving a whole year's data out is metadata-only - milliseconds,
--    regardless of row count.
-- ---------------------------------------------------------------------------
CREATE TABLE dbo.SalesOrders_2023
(
    OrderID   int IDENTITY(1,1),
    OrderDate date          NOT NULL,
    Amount    decimal(10,2) NOT NULL
) ON FG_2023;
GO
-- NOTE: "CREATE TABLE t (LIKE other)" is MySQL/PostgreSQL syntax. In T-SQL
-- it raises: Msg 156, Incorrect syntax near the keyword 'LIKE'.
-- To copy a table's shape in T-SQL, write the columns out, or use:
--     SELECT TOP 0 * INTO dbo.SalesOrders_2023 FROM dbo.SalesOrders;
-- (SELECT INTO copies columns and types, but NOT indexes/constraints.)

-- In production you'd do:
--   ALTER TABLE dbo.SalesOrders SWITCH PARTITION 1 TO dbo.SalesOrders_2023;
-- Requirements: same filegroup, identical schema, target empty.
-- Then archive or drop dbo.SalesOrders_2023 at your leisure.

-- ============================================================================
-- SUMMARY
--   Partitioning = function + scheme + table ON scheme(column).
--   1. Function maps a value -> partition number.
--   2. Scheme maps a partition number -> filegroup.
--   3. The table must be created ON the scheme.
--   4. Any clustered index / PK must INCLUDE the partition column.
--   5. RANGE RIGHT vs RANGE LEFT decides who owns the boundary value.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- CLEANUP (destroys only this demo database)
-- ---------------------------------------------------------------------------
-- USE master;
-- GO
-- DROP DATABASE PartitionDemo;
-- GO

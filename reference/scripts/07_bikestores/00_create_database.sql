-- ============================================================================
-- Script: 00_create_database.sql
-- Purpose: Create the BikeStores database
-- ============================================================================
--
-- WHY THIS FILE EXISTS
--   The BikeStores package (from sqlservertutorial.net) ships three scripts:
--       create objects   - creates the two schemas and nine tables
--       load data        - inserts the sample rows
--       drop all objects - removes the tables and schemas again
--
--   NONE of them creates the database itself. The load script simply begins
--   with   use BikeStores;   which fails on a fresh server with:
--       Msg 911: Database 'BikeStores' does not exist.
--
--   So this is the missing first step. Run it once, before the others.
--
-- SAFETY
--   Additive only. It creates a database if the name is free. If BikeStores
--   already exists, SQL Server raises error 1801 and changes nothing.
--
-- RUN ORDER
--   00_create_database.sql   <- this file
--   01_create_objects.sql
--   02_load_data.sql
--   99_drop_all_objects.sql  (only when you want to start over)
-- ============================================================================

USE master;
GO

IF DB_ID('BikeStores') IS NULL
BEGIN
    CREATE DATABASE BikeStores;
    PRINT 'Created database BikeStores.';
END
ELSE
    PRINT 'BikeStores already exists - nothing to do.';
GO

-- Confirm
SELECT name, state_desc, recovery_model_desc, collation_name
FROM sys.databases
WHERE name = 'BikeStores';
GO

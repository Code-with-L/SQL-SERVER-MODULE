-- ============================================================================
-- Script: 07_contained_databases.sql
-- Manual : Part 5 - section 8 "Database snapshots & contained databases"
-- ============================================================================
--
-- The SNAPSHOT half of this section is already covered in
--   reference/scripts/04_snapshots/01_create_database_snapshot.sql
-- This file covers the other half: CONTAINED DATABASES.
--
-- WHAT A CONTAINED DATABASE IS
--   Normally a database user depends on a SERVER LOGIN. Move the database to
--   another server and the login is missing -> the user is ORPHANED.
--
--   A CONTAINED database stores its users (and their authentication) INSIDE
--   the database, so it can be moved between servers with its users intact.
--
--   CONTAINMENT = NONE     classic (users need server logins)
--   CONTAINMENT = PARTIAL  some users are contained (AUTHENTICATION = DATABASE)
-- ============================================================================

USE master;
GO

-- ---------------------------------------------------------------------------
-- 1. Is contained-database authentication even allowed on this instance?
--    (read only)
-- ---------------------------------------------------------------------------
SELECT name, value_in_use
FROM sys.configurations
WHERE name = 'contained database authentication';
GO
-- 0 = not enabled. Enabling it is a SERVER CONFIGURATION CHANGE:
--   EXEC sp_configure 'contained database authentication', 1; RECONFIGURE;
-- Your rules say config changes need your explicit approval, so I did not run it.

-- Current containment of the course database:
SELECT name, containment_desc
FROM sys.databases
WHERE database_id > 4
ORDER BY name;
GO

-- ---------------------------------------------------------------------------
-- 2. The commands, for reference
-- ---------------------------------------------------------------------------
-- Turn the database into a partially contained one:
--   ALTER DATABASE StudentRecordsDB SET CONTAINMENT = PARTIAL;
--
-- Create a CONTAINED user (no server login needed):
--   USE StudentRecordsDB;
--   CREATE USER StudentUser WITH PASSWORD = N'a-strong-Passw0rd!';
--   -- notice: no "FOR LOGIN". That is what makes it contained.
--
-- Prove it has no login behind it:
--   SELECT name, authentication_type_desc
--   FROM sys.database_principals
--   WHERE authentication_type_desc = 'DATABASE';
--
-- Revert:
--   ALTER DATABASE StudentRecordsDB SET CONTAINMENT = NONE;

-- ---------------------------------------------------------------------------
-- 3. Why containment is useful
-- ---------------------------------------------------------------------------
--   - Moving a database between servers keeps its users working.
--   - Hosting providers give each customer a database and no server admin.
--   - Azure SQL Database is contained - you never see the server logins.
--
--   The cost is a security consideration: a contained user's password is
--   checked by the DATABASE, and the database may be attached to another
--   server by an attacker who controls the files. That is why Microsoft
--   recommends enabling it deliberately, and why the instance-level switch
--   exists at all.
-- ============================================================================

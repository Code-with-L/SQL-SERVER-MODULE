-- ============================================================================
-- Script: 03_roles.sql
-- Manual : Part 5 - section 4 "Managing Roles"
-- ============================================================================
--
-- WHAT A ROLE IS
--   A named group of permissions. Grant to the role once; add users to it.
--   Without roles you must GRANT to every user individually - and remember
--   every new user forever.
--
-- THREE LEVELS OF ROLE
--   SERVER-level roles     manage the server      (sysadmin, securityadmin...)
--   DATABASE-level roles   manage one database   (db_owner, db_datareader...)
--   APPLICATION roles     used by an APPLICATION instead of a person
--
-- EACH LEVEL COMES IN TWO FLAVOURS
--   FIXED   built in, cannot be created or dropped (db_owner, sysadmin)
--   USER-DEFINED   created by you with CREATE ROLE
-- ============================================================================

USE StudentRecordsDB;
GO

-- ---------------------------------------------------------------------------
-- 1. The fixed roles and whether you are a member - read only
-- ---------------------------------------------------------------------------
SELECT
    r.name                       AS DatabaseRole,
    IS_ROLEMEMBER(r.name)         AS AmIMember
FROM sys.database_principals r
WHERE r.type = 'R'
  AND r.is_fixed_role = 1
ORDER BY r.name;
GO

-- And server-level roles (this needs VIEW permissions on the server):
SELECT
    r.name                       AS ServerRole,
    IS_SRVROLEMEMBER(r.name)      AS AmIMember
FROM sys.server_principals r
WHERE r.type = 'R'
ORDER BY r.name;
GO

-- ---------------------------------------------------------------------------
-- 2. CREATE ROLE
-- ---------------------------------------------------------------------------
IF DATABASE_PRINCIPAL_ID('ReportReader') IS NULL
    CREATE ROLE ReportReader;
GO
-- From now on ReportReader exists in StudentRecordsDB, like db_owner does.

-- ---------------------------------------------------------------------------
-- 3. GRANT permissions TO THE ROLE
-- ---------------------------------------------------------------------------
GRANT SELECT ON dbo.Country              TO ReportReader;
GRANT SELECT ON dbo.StateProvince        TO ReportReader;
GRANT SELECT ON dbo.Customer             TO ReportReader;
-- Deliberately NOT granted: CustomerAddress. A report reader may see names
-- but not addresses - that is "least privilege" in one line.
GO

-- What does the role hold?
SELECT
    OBJECT_NAME(dp.major_id) AS ObjectName,
    dp.permission_name       AS Permission,
    dp.state_desc            AS State
FROM sys.database_permissions dp
JOIN sys.database_principals r ON r.principal_id = dp.grantee_principal_id
WHERE r.name = 'ReportReader'
ORDER BY ObjectName;
GO

-- ---------------------------------------------------------------------------
-- 4. ADD A MEMBER
--    ALTER ROLE ... ADD MEMBER (the modern form; sp_addrolemember is legacy)
-- ---------------------------------------------------------------------------
-- ALTER ROLE ReportReader ADD MEMBER [SomeUser];

-- Remove:
-- ALTER ROLE ReportReader DROP MEMBER [SomeUser];

-- See who is in what:
SELECT r.name AS RoleName, m.name AS MemberName
FROM sys.database_role_members rm
JOIN sys.database_principals r ON r.principal_id = rm.role_principal_id
JOIN sys.database_principals m ON m.principal_id = rm.member_principal_id
ORDER BY r.name, m.name;
GO

-- ---------------------------------------------------------------------------
-- 5. NESTED ROLES - a role can be a member of another role
-- ---------------------------------------------------------------------------
IF DATABASE_PRINCIPAL_ID('ReportManager') IS NULL
    CREATE ROLE ReportManager;
GO

ALTER ROLE ReportManager ADD MEMBER ReportReader;
GO
-- ReportManager inherits EVERYTHING ReportReader holds, plus anything you
-- grant to ReportManager directly. Useful for "all the report team" vs
-- "senior report people".

-- ---------------------------------------------------------------------------
-- 6. ALTER ROLE / DROP ROLE
-- ---------------------------------------------------------------------------
--   ALTER ROLE ReportReader WITH NAME = ReportViewer;   -- rename
--   DROP ROLE   ReportReader;    -- fails while it still has members or
--                                -- owns securables. Empty it first.
GO

-- ---------------------------------------------------------------------------
-- CLEANUP - remove the demo roles (DESTRUCTIVE to those roles only)
-- ---------------------------------------------------------------------------
ALTER ROLE ReportManager DROP MEMBER ReportReader;
DROP ROLE ReportManager;
DROP ROLE ReportReader;
GO
-- Note the order: the role must be EMPTY before it can be dropped, or you get
--   Msg 15144: The role has members. It must be empty before it can be dropped.

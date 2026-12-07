-- ============================================================================
-- Script: 02_logins_users_permissions.sql
-- Manual : Part 5 - section 3 "Managing Logins, Users, and Permissions"
-- ============================================================================
--
-- THE THREE-LAYER MODEL
--
--   SERVER                       DATABASE
--   -------------------------    -------------------------------
--   LOGIN       ------------>    USER      (mapped to the login)
--   (can you connect?)           (can you enter this database?)
--                                       |
--                                       v
--                                PERMISSION (what may you do?)
--
--   A LOGIN alone gets you connected to the server. It gives you NOTHING
--   inside a database until a USER exists there for it.
--
--   CREATE LOGIN  ->  CREATE USER  ->  GRANT
--
-- ---------------------------------------------------------------------------
-- LOGIN vs USER - the distinction people miss
-- ---------------------------------------------------------------------------
--   LOGIN  lives in master, is server-wide, and is what authenticates you.
--   USER   lives in ONE database, maps to a login (by SID), and is what
--          permissions are granted to.
--
--   One login can have many users - one per database it needs to enter.
-- ============================================================================

USE master;
GO

-- ---------------------------------------------------------------------------
-- 1. WHAT ALREADY EXISTS - read only, always safe
-- ---------------------------------------------------------------------------
SELECT name, type_desc, is_disabled, create_date
FROM sys.server_principals
WHERE type IN ('S','U','G')
ORDER BY type_desc, name;
GO
-- U = Windows login, S = SQL login, G = Windows group

-- ---------------------------------------------------------------------------
-- 2. CREATE LOGIN - two forms
-- ---------------------------------------------------------------------------
-- Windows login (what YOUR server uses - no password involved):
--   CREATE LOGIN [LEOKINGXLING\leon2] FROM WINDOWS;
--
-- SQL login (needs mixed mode to CONNECT, but can be CREATED regardless):
--   CREATE LOGIN StudentUser WITH PASSWORD = N'a-strong-Passw0rd!',
--       CHECK_POLICY = ON, CHECK_EXPIRATION = ON;
--
-- We do not create a login here: this server is Windows-authentication only
-- (IsIntegratedSecurityOnly = 1), so a SQL login could be created but never
-- used to connect. Your existing Windows login is enough.

-- ---------------------------------------------------------------------------
-- 3. CREATE USER - inside the target database
--    Maps a login into this database. Same name as the login by convention.
-- ---------------------------------------------------------------------------
USE StudentRecordsDB;
GO

SELECT name, type_desc, authentication_type_desc
FROM sys.database_principals
WHERE type IN ('S','U','G')
ORDER BY name;
GO

-- Example (if a login named StudentUser existed):
--   CREATE USER StudentUser FOR LOGIN StudentUser;
--   CREATE USER StudentUser;                     -- same thing, name inferred

-- ---------------------------------------------------------------------------
-- 4. GRANT / REVOKE / DENY
-- ---------------------------------------------------------------------------
--   GRANT   adds permission. Additive - never overwrites.
--   REVOKE  removes a granted/denied permission (back to inherited state).
--   DENY    explicitly blocks. It beats ANY grant, even db_owner's.
--
--   Precedence, most specific wins, and DENY beats GRANT at equal level:
--       DENY  >  GRANT  >  inherited from role

-- Grant SELECT on one table to a role (roles covered in the next script):
--   GRANT SELECT ON dbo.Country TO SomeRole;

-- Revoke:
--   REVOKE SELECT ON dbo.Country FROM SomeRole;

-- Deny (use sparingly - it is hard to see later):
--   DENY SELECT ON dbo.Customer TO SomeRole;

-- See every explicit permission you have:
SELECT
    dp.class_desc                          AS Scope,
    COALESCE(OBJECT_NAME(dp.major_id), '(database)') AS OnObject,
    dp.permission_name                     AS Permission,
    dp.state_desc                          AS State
FROM sys.database_permissions dp
JOIN sys.database_principals pr ON pr.principal_id = dp.grantee_principal_id
WHERE pr.name = USER_NAME()
ORDER BY Scope, OnObject, Permission;
GO

-- ---------------------------------------------------------------------------
-- 5. ALTER LOGIN / ALTER USER
-- ---------------------------------------------------------------------------
--   ALTER LOGIN StudentUser DISABLE;              -- block connections, keep it
--   ALTER LOGIN StudentUser ENABLE;
--   ALTER LOGIN StudentUser WITH PASSWORD = N'new-one';
--   ALTER USER  StudentUser WITH DEFAULT_SCHEMA = dbo;  -- common fix
--   ALTER USER  StudentUser WITH NAME = NewName;        -- rename
--
--   DEFAULT_SCHEMA matters more than people think: an unqualified
--   SELECT * FROM Country resolves as <default schema>.Country.

-- ---------------------------------------------------------------------------
-- 6. DROP LOGIN / DROP USER
-- ---------------------------------------------------------------------------
--   DROP USER StudentUser;      -- first: a login mapped to a user cannot go
--   DROP LOGIN StudentUser;     -- second
--
--   Dropping the login AFTER the user avoids an ORPHANED USER - a user whose
--   SID no longer matches any login. Find orphans with:
--       SELECT dp.name
--       FROM sys.database_principals dp
--       LEFT JOIN sys.server_principals sp ON sp.sid = dp.sid
--       WHERE dp.type = 'S' AND sp.sid IS NULL;
--   (This is exactly what sys.dm_... cannot fix for you - you must remap or
--    drop the user.)
GO

-- ============================================================================
-- Script: 09_tde_encryption.sql
-- Manual : Part 5 - section 10 "Database Encryption"
-- ============================================================================
--
-- TDE = Transparent Data Encryption
--   Encrypts the database FILES at rest: the .mdf, .ldf and .bak.
--   "Transparent" because applications change nothing - SQL Server decrypts
--   on read and encrypts on write, below the query layer.
--
-- WHAT IT PROTECTS AGAINST
--   Someone copying the .mdf/.bak and opening it on another server.
--   Restore it elsewhere without the certificate and it is unreadable.
--
-- WHAT IT DOES NOT PROTECT AGAINST
--   - A user who can log in (they see plaintext, exactly as before)
--   - SQL injection, or a stolen login
--   - Someone with both the backup AND the certificate
--
--   It is protection for stolen FILES, not stolen ACCESS. Column-level
--   encryption or Always Encrypted is the tool for the other problem.
--
-- THE KEY HIERARCHY - four levels, and you must understand this:
--
--   Service Master Key (SMK)        built into master, automatic
--        |
--   Database Master Key (DMK)      CREATE MASTER KEY in master
--        |
--   Certificate                    CREATE CERTIFICATE, protected by the DMK
--        |
--   Database Encryption Key (DEK)  one per database, protected by the cert
--
--   IF YOU LOSE THE CERTIFICATE, THE BACKUP CANNOT BE RESTORED.
--   Back up the certificate AND its private key, and keep them elsewhere.
-- ============================================================================

USE master;
GO

-- ---------------------------------------------------------------------------
-- 1. What is already encrypted?  (read only)
-- ---------------------------------------------------------------------------
SELECT
    d.name,
    d.is_encrypted,
    dek.encryption_state,          -- 0 none, 1 unencrypted, 2 encrypting,
                                   -- 3 encrypted, 4 key change, 5 decrypting
    dek.percent_complete,
    dek.key_algorithm,
    dek.key_length
FROM sys.databases d
LEFT JOIN sys.dm_database_encryption_keys dek ON dek.database_id = d.database_id
WHERE d.database_id > 4
ORDER BY d.name;
GO
-- THE DEMO DATABASE FOR THIS LESSON
--   The manual uses a scratch database called test_db. We create it below so
--   nothing important is ever at risk.
IF DB_ID('test_db') IS NULL CREATE DATABASE test_db;
GO

USE test_db;
GO
IF OBJECT_ID('dbo.customers') IS NULL
CREATE TABLE dbo.customers
(
    id    int IDENTITY PRIMARY KEY,
    name  varchar(200) NOT NULL,
    email varchar(200) NOT NULL
);
GO
INSERT INTO dbo.customers (name, email)
VALUES ('John Doe', 'john.doe@gmail.com'),
       ('Jane Doe', 'jane.doe@gmail.com');
GO

-- ---------------------------------------------------------------------------
-- 2. The full setup, in order.  NOT EXECUTED - read the WHY first.
-- ---------------------------------------------------------------------------
--
-- Step A - the database master key, in master (once per server):
--   USE master;
--   CREATE MASTER KEY ENCRYPTION BY PASSWORD = N'<a strong password>';
--
-- Step B - the certificate, also in master:
--   CREATE CERTIFICATE TDECert WITH SUBJECT = 'TDE certificate for tests';
--
-- Step C - back it up. Do not skip this:
--   BACKUP CERTIFICATE TDECert
--     TO FILE = 'C:\...\TDECert.cer'
--     WITH PRIVATE KEY ( FILE = 'C:\...\TDECert.key',
--                        ENCRYPTION BY PASSWORD = N'<another strong password>');
--
-- Step D - the database encryption key, in the target database:
--   USE test_db;
--   CREATE DATABASE ENCRYPTION KEY
--     WITH ALGORITHM = AES_256
--     ENCRYPTION BY SERVER CERTIFICATE TDECert;
--
-- Step E - turn encryption on:
--   ALTER DATABASE test_db SET ENCRYPTION ON;
--
--   Encryption runs in the background. sys.dm_database_encryption_keys
--   shows percent_complete until it reaches 100.
--
-- Step F - restore on ANOTHER server:
--   restore the certificate and private key into master, then
--   RESTORE DATABASE ... and the encryption key is found automatically.
--
-- Step G - turning it off:
--   ALTER DATABASE test_db SET ENCRYPTION OFF;
--   USE test_db; DROP DATABASE ENCRYPTION KEY;
--   USE master;  DROP CERTIFICATE TDECert;
--   USE master;  DROP MASTER KEY;   -- only if nothing else uses it

-- ---------------------------------------------------------------------------
-- 3. Why this script does not execute steps A-E
-- ---------------------------------------------------------------------------
--   It modifies master and switches encryption on for a database - a real
--   configuration change with a serious failure mode (lose the cert, lose
--   the backup). Your rules say such changes need your explicit approval,
--   so the commands are here, verified against the manual, ready to run
--   together when you decide to.
--
--   Also worth knowing: enabling TDE also encrypts tempdb, which affects the
--   whole instance - a further reason to do it deliberately, not casually.

-- ---------------------------------------------------------------------------
-- 4. Read-only checks you can run any time
-- ---------------------------------------------------------------------------
SELECT name, is_encrypted FROM sys.databases WHERE database_id > 4;
SELECT name, pvt_key_encryption_type_desc FROM sys.certificates;
GO
-- No TDE certificates yet - as expected, since encryption is off.

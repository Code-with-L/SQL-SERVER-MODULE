-- ============================================================================
-- Script: 04_database_mail.sql
-- Manual : Part 5 - section 5 "Database Mail"
-- ============================================================================
--
-- WHAT IT DOES
--   Lets the SQL Server engine SEND EMAIL - job failure alerts, query
--   results as attachments, "backup completed" reports.
--
-- THE PARTS
--   Mail profile   a set of accounts (like a "From" identity)
--   Mail account   SMTP server + login + address
--   Mail server    the SMTP relay that actually delivers
--
-- WHY THIS SCRIPT IS MOSTLY COMMENTS
--   Sending mail needs a real SMTP server and credentials. There isn't one
--   on this machine, and I will not put a password in a .sql file (rule 1 of
--   this repo). So: the commands are here, ready for when you have an SMTP
--   account - the same way the manual shows them.
-- ============================================================================

USE master;
GO

-- ---------------------------------------------------------------------------
-- 1. Is Database Mail available on this server?  (read only)
-- ---------------------------------------------------------------------------
SELECT
    name,
    value_in_use  AS IsEnabled
FROM sys.configurations
WHERE name = 'Database Mail XPs';
GO
-- 0 = the feature is off. Turning it on is a SERVER CONFIGURATION CHANGE:
--   EXEC sp_configure 'show advanced options', 1;  RECONFIGURE;
--   EXEC sp_configure 'Database Mail XPs', 1;      RECONFIGURE;
-- We do not run that: your rules say no server configuration changes
-- without asking.

-- Is mail already configured?
SELECT name, description FROM msdb.dbo.sysmail_profile;
SELECT name, email_address, display_name FROM msdb.dbo.sysmail_account;
GO

-- ---------------------------------------------------------------------------
-- 2. The commands, for reference (need real SMTP details)
-- ---------------------------------------------------------------------------
-- Create the account:
--   EXEC msdb.dbo.sysmail_add_account_sp
--        @account_name       = 'CourseMail',
--        @email_address      = N'you@example.com',
--        @mailserver_name    = N'smtp.example.com',
--        @port               = 587,
--        @username           = N'you@example.com',
--        @password           = N'<NEVER PUT THIS IN A FILE>';
--
-- Create the profile and attach the account:
--   EXEC msdb.dbo.sysmail_add_profile_sp  @profile_name = 'CourseProfile';
--   EXEC msdb.dbo.sysmail_add_profileaccount_sp
--        @profile_name = 'CourseProfile', @account_name = 'CourseMail',
--        @sequence_number = 1;
--
-- Make it the default for SQL Agent:
--   EXEC msdb.dbo.sysmail_add_principalprofile_sp
--        @profile_name = 'CourseProfile',
--        @principal_name = 'public', @is_default = 1;
--
-- Send a test message:
--   EXEC msdb.dbo.sp_send_dbmail
--        @profile_name = 'CourseProfile',
--        @recipients   = 'you@example.com',
--        @subject      = 'Hello from SQL Server',
--        @body         = 'It works.',
--        @query        = 'SELECT TOP 5 * FROM BikeStores.sales.orders';
--
-- Check the outbox / errors:
--   SELECT * FROM msdb.dbo.sysmail_allitems ORDER BY send_request_date DESC;
--   SELECT * FROM msdb.dbo.sysmail_event_log  ORDER BY log_date DESC;

-- ---------------------------------------------------------------------------
-- WHY sp_send_dbmail RETURNS IMMEDIATELY
--   It queues the request in Service Broker and returns. A separate
--   external process delivers it. So a successful return means "queued",
--   NOT "sent". Always check sysmail_event_log for the real result.
-- ---------------------------------------------------------------------------

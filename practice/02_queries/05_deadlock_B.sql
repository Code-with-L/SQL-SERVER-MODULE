-- ==============================================================
-- 05_deadlock_B.sql  --  run this in WINDOW 2, ~3 seconds after A
--
-- This is the session that got Msg 1205 in our live test:
--   Transaction (Process ID 86) was deadlocked on lock resources
--   with another process and has been chosen as the deadlock victim.
--
-- Note: WHICH session is the victim can vary between runs - SQL Server
-- picks the cheaper transaction to roll back, not always the same one.
--
-- SAFE: self-assignment updates, so no data changes either way.
-- ==============================================================
USE StudentRecordsDB;
SET NOCOUNT ON;
PRINT 'SESSION B: locking StateProvince first...';
BEGIN TRANSACTION;
    UPDATE dbo.StateProvince SET StateProvince = StateProvince WHERE StateProvinceID = 1;
    PRINT 'SESSION B: holds StateProvince, sleeping 8s...';
    WAITFOR DELAY '00:00:08';
    PRINT 'SESSION B: now wants Country...';
    UPDATE dbo.Country SET Country = Country WHERE CountryID = 1;
COMMIT TRANSACTION;
PRINT 'SESSION B: committed.';

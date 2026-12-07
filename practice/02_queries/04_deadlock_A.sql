-- ==============================================================
-- 04_deadlock_A.sql  --  run this in WINDOW 1
--
-- HOW TO RUN THE LAB (two query windows needed):
--   1. Open this file in SSMS window 1 and press F5.
--   2. Within 3 seconds, open 05_deadlock_B.sql in window 2 and press F5.
--   3. One of the two windows gets:
--        Msg 1205 ... chosen as the deadlock victim
--      The other commits normally.
--
-- Why: A locks Country then wants StateProvince;
--      B locks StateProvince then wants Country.
--      Each waits on the other -> a cycle -> SQL Server kills one.
--
-- SAFE: the updates are self-assignments (Country = Country), so no value
-- changes even in the surviving transaction.
-- ==============================================================
USE StudentRecordsDB;
SET NOCOUNT ON;
PRINT 'SESSION A: locking Country first...';
BEGIN TRANSACTION;
    UPDATE dbo.Country SET Country = Country WHERE CountryID = 1;
    PRINT 'SESSION A: holds Country, sleeping 8s...';
    WAITFOR DELAY '00:00:08';
    PRINT 'SESSION A: now wants StateProvince...';
    UPDATE dbo.StateProvince SET StateProvince = StateProvince WHERE StateProvinceID = 1;
COMMIT TRANSACTION;
PRINT 'SESSION A: committed.';

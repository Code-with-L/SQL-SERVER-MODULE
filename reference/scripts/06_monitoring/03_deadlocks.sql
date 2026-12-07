-- ============================================================================
-- Script: 03_deadlocks.sql
-- Manual : Part 4 - Deadlocks
-- ============================================================================
--
-- WHAT A DEADLOCK IS
--   Two sessions each hold a resource the other needs. Neither can continue.
--   Neither will ever release voluntarily.
--   Both sit there forever until SQL Server intervenes.
--
--   Session A                      Session B
--   ------------------------------  ------------------------------
--   BEGIN TRANSACTION              BEGIN TRANSACTION
--   UPDATE Country  (lock on row 1) UPDATE StateProvince (lock on row 1)
--   UPDATE StateProvince           UPDATE Country
--     (needs row 1's lock)           (needs row 1's lock)
--   WAITING --------------------------- WAITING
--
--   THAT is a deadlock. Not complicated - just unlucky ordering.
--
-- WHY SQL SERVER KILLS ONE OF THEM
--   It must, or the database stops serving queries entirely. It picks a
--   victim using a COST-based rule: lowest rollback cost wins. Killing the
--   cheapest transaction is the least disruptive action available.
--
-- THE ERROR
--   Msg 1205, Level 16, State 1:
--   Deadlock detected. The transaction has been chosen as the deadlock
--   victim. Execute the transaction again.
--
-- "Execute the transaction again" is literal and important: your application
-- MUST be written to retry. A deadlock is a normal, expected event under
-- concurrency, not a server fault.
--
-- DEADLOCK vs BLOCKING vs LOCK TIMEOUT - do not confuse them
--   BLOCKING    one session waits for another that is still working.
--               It resolves itself. Normal. Might be a performance problem.
--   TIMEOUT     blocking that went on too long and SQL Server gave up.
--               Controlled by SET LOCK_TIMEOUT. Default is -1 (wait forever).
--   DEADLOCK    a cycle. It can NEVER resolve itself, so one session is
--               forcibly killed. Always an error.
-- ============================================================================

USE StudentRecordsDB;
GO

-- ---------------------------------------------------------------------------
-- 1. Deadlock detection is ALWAYS on - there is no switch to turn it off.
--    What you CAN read per session is the deadlock priority, which decides
--    who survives when the victim is chosen:
--       -10 (low)  ..  0 (normal, default)  ..  20 (high)
--    A session with HIGHER priority is far less likely to be the victim.
-- ---------------------------------------------------------------------------
SELECT
    session_id            AS SessionID,
    deadlock_priority     AS DeadlockPriority
FROM sys.dm_exec_sessions
WHERE session_id = @@SPID;
GO
-- deadlock_monitoring_level:
--   OFF      no detection (fastest, dangerous on a busy server)
--   LOW      every 5 seconds
--   HIGH     every 100 milliseconds  <-- the default on SQL Server 2025
--
-- HIGH costs a little CPU but means a deadlock is detected and resolved in
-- milliseconds instead of seconds. Leave it alone unless someone has a very
-- specific reason and has measured it.

-- ---------------------------------------------------------------------------
-- 2. Where the deadlock graph ACTUALLY lives
--
--   Corrected after testing: on modern SQL Server (2008 onward), the deadlock
--   XML graph is NOT written to the error log by default. It is captured by the
--   built-in Extended Events session called system_health, which writes to:
--       - an in-memory ring buffer  (sys.dm_xe_session_targets)
--       - .xel files on disk        (fn_xe_file_target_read_file)
--
--   The error log only gets the graph if trace flag 1222 is enabled
--   (or 1204 for the older short form):
--       DBCC TRACEON (1222, -1);   -- global, until restart
-- ============================================================================

-- 2a. From the ring buffer (fast, but it rolls over on a busy server)
SET QUOTED_IDENTIFIER ON;
GO
SELECT TOP 5
    e.n.value('(@timestamp)[1]', 'varchar(40)') AS WhenItHappened,
    e.n.value('(data[@name="xml_report"]/value)[1]', 'nvarchar(max)') AS DeadlockXML
FROM (SELECT CAST(t.target_data AS xml) AS xd
      FROM sys.dm_xe_session_targets t
      JOIN sys.dm_xe_sessions s ON s.address = t.event_session_address
      WHERE s.name = 'system_health' AND t.target_name = 'ring_buffer') rb
CROSS APPLY rb.xd.nodes('//event[@name="xml_deadlock_report"]') AS e(n);
GO

-- 2b. From the .xel files on disk (survives a restart of the ring buffer)
SELECT TOP 3
    x.ev.value('(event/@timestamp)[1]', 'varchar(40)') AS WhenItHappened,
    x.ev.value('(event/data[@name="xml_report"]/value)[1]', 'nvarchar(max)') AS DeadlockXML
FROM sys.fn_xe_file_target_read_file(
        'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Log\system_health*.xel',
        NULL, NULL, NULL) AS f
CROSS APPLY (SELECT CAST(f.event_data AS xml) AS ev) AS x
WHERE x.ev.value('(event/@name)[1]', 'varchar(60)') = 'xml_deadlock_report';
GO
-- The .xel path differs per instance - find it with:
--   SELECT SERVERPROPERTY('ErrorLogFileName');
-- XML methods require QUOTED_IDENTIFIER ON, which is why the SET is above.

-- 2c. If trace flag 1222 IS on, the error log also has it:
EXEC sp_readerrorlog 0, 1, 'deadlock';
GO
--   In SSMS: Management > SQL Server Logs > right-click > View SQL Server Log

-- ---------------------------------------------------------------------------
-- 3. Count deadlocks since start-up
-- ---------------------------------------------------------------------------
SELECT
    counter_name  AS CounterName,
    cntr_value AS CumulativeCount
FROM sys.dm_os_performance_counters
WHERE object_name = 'SQLServer:Locks'
  AND counter_name LIKE '%Deadlock%';
GO

-- ---------------------------------------------------------------------------
-- 4. REPRODUCING ONE - two windows, deliberately
--
--    This creates a deadlock on purpose. It is the clearest demonstration
--    possible and it fails safely: one of your transactions is rolled back
--    and the other completes normally. No data is lost because both sessions
--    are only doing trivial UPDATEs you can undo.
--
--    WINDOW 1:
--      USE StudentRecordsDB;
--      BEGIN TRANSACTION;
--          UPDATE dbo.Country    SET Country = Country    WHERE CountryID = 1;
--          WAITFOR DELAY '00:00:15';       -- hold the lock, stay alive
--          UPDATE dbo.StateProvince SET StateProvince = StateProvince
--              WHERE StateProvinceID = 1;   -- needs window 2's lock
--      COMMIT TRANSACTION;
--
--    WINDOW 2 (start ~5 seconds AFTER window 1):
--      USE StudentRecordsDB;
--      BEGIN TRANSACTION;
--          UPDATE dbo.StateProvince SET StateProvince = StateProvince
--              WHERE StateProvinceID = 1;
--          WAITFOR DELAY '00:00:15';
--          UPDATE dbo.Country    SET Country = Country    WHERE CountryID = 1;
--      COMMIT TRANSACTION;
--
--    EXPECTED: window 2's Messages tab shows Msg 1205 almost immediately,
--    because the cycle closes as soon as both sessions want the second lock.
--
--    NOTE the self-assignment (Country = Country). It acquires an exclusive
--    lock WITHOUT changing anything, which is exactly what we want for a
--    controlled demonstration. Do not use this pattern for real work.
--
--    SAFETY: nothing is committed and nothing changes value. The victim's
--    transaction is rolled back by SQL Server. Afterwards verify with:
--      SELECT * FROM dbo.Country;
--      SELECT * FROM dbo.StateProvince;
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 5. The RETRY pattern - what a real application must do
--
--   A deadlock is normal. Application code should retry, with a small random
--   delay so both sessions do not collide again at the same millisecond.
-- ============================================================================
--   DECLARE @attempt int = 1, @max int = 3;
--   WHILE @attempt <= @max
--   BEGIN
--       BEGIN TRY
--           BEGIN TRANSACTION;
--               -- your two updates here, in a CONSISTENT ORDER
--               UPDATE dbo.Country      SET ... ;
--               UPDATE dbo.StateProvince SET ... ;
--           COMMIT TRANSACTION;
--           BREAK;
--       END TRY
--       BEGIN CATCH
--           IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
--           IF ERROR_NUMBER() = 1205 AND @attempt < @max
--           BEGIN
--               WAITFOR DELAY '00:00:0' + CAST(@attempt * 200 AS varchar(4));
--               SET @attempt += 1;
--               CONTINUE;
--           END
--           THROW;                    -- not a deadlock, or out of retries
--       END CATCH
--   END
--
--   THE REAL FIX, THOUGH: eliminate the deadlock by standardising the order
--   in which tables are always touched. If every transaction updates Country
--   before StateProvince, the cycle can never form. Retries are the safety
--   net; consistent ordering is the cure.
--
--   DEADLOCK PROOFREADING LIST
--     [ ] Do all transactions touch tables in the SAME order?
--     [ ] Are transactions as SHORT as possible? (Long = more locks held)
--     [ ] Are there indexes on every FOREIGN KEY column?
--     [ ] Does any transaction read a wide range of rows it does not need?
--     [ ] Is an application running interactive queries inside transactions?
-- ============================================================================

-- ---------------------------------------------------------------------------
-- 6. LOCK_TIMEOUT - how long to wait before giving up (without dying)
-- =========================================================================---
--   SET LOCK_TIMEOUT 5000;    -- wait 5 seconds, then Msg 1222
--   SET LOCK_TIMEOUT -1;       -- the default: wait forever
--
--   Msg 1222: Lock request time out period exceeded.
--   This is arguably BETTER than a deadlock for a web request: the app gets
--   a quick failure it can retry, instead of one session being sacrificed.
-- ============================================================================

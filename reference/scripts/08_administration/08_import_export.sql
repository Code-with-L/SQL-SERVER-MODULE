-- ============================================================================
-- Script: 08_import_export.sql
-- Manual : Part 5 - section 9 "Import / Export Data"
-- ============================================================================
--
-- THE SQUARE-ONE TRUTH
--   SQL Server data can leave and enter a database in many formats, but two
--   facts explain nearly every failure:
--
--     1. EXPORT (query -> file) runs as YOU, the client, so it can write
--        anywhere you can.
--     2. IMPORT (file -> table) runs as the SQL SERVER SERVICE, so the file
--        must be readable by NT Service\MSSQLSERVER - which is NOT your
--        user folder.
--
--   That asymmetry is why "export worked but import says access denied"
--   is so common.
--
-- THE MAIN TOOLS
--   sqlcmd -o file        client-side export to text  (works as YOU)
--   bcp                   bulk copy utility          (client or server)
--   BULK INSERT           T-SQL import                (runs as the SERVICE)
--   SSMS right-click      Tasks > Export Data Wizard  (GUI)
--   OPENROWSET(BULK ...)   T-SQL import without a table definition
-- ============================================================================

USE StudentRecordsDB;
GO

-- ---------------------------------------------------------------------------
-- 1. EXPORT from T-SQL to a file - the client-side way
--    Run this from a terminal, not from SSMS, because -o is a sqlcmd flag:
--
--      sqlcmd -S localhost -E -C -d BikeStores -s"," -W ^
--             -Q "SELECT TOP 5 product_id, product_name, list_price FROM production.products ORDER BY product_id" ^
--             -o "C:\Users\leon2\Documents\SQL SERVER\backups\products.csv"
--
--    Then open products.csv in any editor. -s"," makes it comma separated,
--    -W trims trailing spaces, -Q is the query, -o is the output file.
-- ---------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- 2. EXPORT via a T-SQL result, for reference
--    There is no standard "SELECT ... INTO OUTFILE" in SQL Server. The
--    nearest in-query options are:
--       - sqlcmd / bcp as above (real files)
--       - SSMS right-click Results > Save Results As (GUI)
--       - SQL Server Agent job with an output file
-- ---------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- 3. IMPORT with BULK INSERT - the T-SQL way
--
--    The file must be reachable by the SERVICE ACCOUNT. On this machine that
--    means a folder like
--        C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup
--    (the folder SQL Server already writes backups into), NOT your Documents.
-- ---------------------------------------------------------------------------
CREATE TABLE dbo.ImportedProducts
(
    product_id   int           NOT NULL,
    product_name varchar(255)  NOT NULL,
    list_price   decimal(10,2) NOT NULL
);
GO

-- Copy your export into the server-readable folder, then:
--   BULK INSERT dbo.ImportedProducts
--   FROM 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\products.csv'
--   WITH ( FIRSTROW = 1, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n',
--          TABLOCK,
--          ERRORFILE = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\products.err' );
--
-- FIRSTROW = 1  skips the header line (use 2 if the file has one).
-- FIELDTERMINATOR / ROWTERMINATOR must match the file exactly.
-- TABLOCK       speeds it up a lot for a large load.
-- ERRORFILE     where bad rows are written, WITH their original text -
--               invaluable when a load fails halfway.

-- ---------------------------------------------------------------------------
-- 4. The error messages you will actually see
-- ---------------------------------------------------------------------------
--   Msg 4861: Cannot bulk load because the file ... could not be opened.
--             -> the SERVICE ACCOUNT cannot read it. Fix the location.
--   Msg 4863: Bulk load data conversion error (type mismatch or invalid
--             character for the specified codepage) row 3
--             -> a row does not match the column types. Check for a quoted
--                field or a comma inside a value.
--   Msg 7301 / 7405 (OPENROWSET)
--             -> "Ad hoc distributed queries" is disabled, or the OLEDB
--                provider is missing.

-- ---------------------------------------------------------------------------
-- 5. Format files - when the CSV stops being simple
--    If the file has quoted fields, embedded commas, or a different column
--    order, BULK INSERT's simple options cannot parse it. A format file
--    (bcp -f) describes the exact layout. That is beyond this lesson - just
--    know it exists, and that the wizard can generate one for you.
-- ---------------------------------------------------------------------------

-- ---------------------------------------------------------------------------
-- 6. Inspection afterwards
-- ---------------------------------------------------------------------------
SELECT COUNT(*) AS RowsImported FROM dbo.ImportedProducts;
GO
-- 0 for now: the BULK INSERT above is a reference, not executed (the file
-- would have to be produced first, and it is a server-side permission).

-- CLEANUP
DROP TABLE dbo.ImportedProducts;
GO

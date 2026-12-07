-- ==============================================================
-- 02_bikestores_practice.sql
-- Queries against the loaded BikeStores sample database.
-- Requires: reference/scripts/07_bikestores/00..02 run once.
-- ==============================================================

USE BikeStores;
GO

-- What tables exist, and how many rows in each?
-- (also a nice use of sys.schemas to see the two schemas)
SELECT
    s.name          AS SchemaName,
    t.name          AS TableName,
    SUM(p.rows)     AS [RowCnt]
FROM sys.tables t
JOIN sys.schemas s    ON s.schema_id = t.schema_id
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY s.name, t.name
ORDER BY s.name, t.name;
GO
-- result: production/brands 9, categories 7, products 321, stocks 939
--         sales/customers 1445, order_items 4722, orders 1615,
--               staffs 10, stores 3

-- Top 5 customers by money spent (3 tables joined).
-- SUM(quantity * price * (1 - discount)) = the real line total.
SELECT TOP 5
    c.first_name + ' ' + c.last_name     AS Customer,
    COUNT(DISTINCT o.order_id)          AS Orders,
    CAST(SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS decimal(12,2)) AS Spent
FROM sales.customers   c
JOIN sales.orders      o  ON o.customer_id = c.customer_id
JOIN sales.order_items oi ON oi.order_id   = o.order_id
GROUP BY c.first_name, c.last_name
ORDER BY Spent DESC;
GO
-- result: Sharyn Hopkins 34807.94, Pamelia Newman 33634.26,
--         Abby Gamble 32803.01, Lyndsey Bean 32675.07, Emmitt Sanchez 31925.89

-- Cheapest 5 products that still have stock.
SELECT TOP 5
    p.product_name,
    p.list_price,
    st.quantity
FROM production.products p
JOIN production.stocks   st ON st.product_id = p.product_id
WHERE st.quantity > 0
ORDER BY p.list_price;
GO

-- Revenue per store (store -> staff -> orders -> items).
SELECT
    s.store_name,
    COUNT(DISTINCT o.order_id)   AS Orders,
    CAST(SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS decimal(12,2)) AS Revenue
FROM sales.stores      s
JOIN sales.orders      o  ON o.store_id = s.store_id
JOIN sales.order_items oi ON oi.order_id = o.order_id
GROUP BY s.store_name
ORDER BY Revenue DESC;
GO

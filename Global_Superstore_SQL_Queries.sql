-- Part C: Global Superstore SQL queries
-- I used SQLite for the queries in this section.
-- The database has three tables: orders, returns and people.

-- Query 1: Check how many records are in each table.
SELECT 'orders' AS table_name, COUNT(*) AS total_records FROM orders
UNION ALL
SELECT 'returns', COUNT(*) FROM returns
UNION ALL
SELECT 'people', COUNT(*) FROM people;


-- Query 2: Compare sales and profit for each product category.
SELECT
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(quantity) AS quantity_sold,
    ROUND(AVG(discount), 3) AS average_discount
FROM orders
GROUP BY category
ORDER BY total_sales DESC;


-- Query 3: Find the 10 sub-categories with the highest profit.
SELECT
    category,
    sub_category,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY category, sub_category
ORDER BY total_profit DESC
LIMIT 10;


-- Query 4: Look at sales and profit by region and include the manager.
-- LEFT JOIN is used so that the region information is still kept.
SELECT
    o.region,
    p.person AS regional_manager,
    ROUND(SUM(o.sales), 2) AS total_sales,
    ROUND(SUM(o.profit), 2) AS total_profit
FROM orders AS o
LEFT JOIN people AS p
    ON o.region = p.region_standardized
GROUP BY o.region, p.person
ORDER BY total_profit DESC;


-- Query 5: See which customer segment contributes the most sales.
SELECT
    segment,
    COUNT(DISTINCT order_id) AS number_of_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(discount), 3) AS average_discount
FROM orders
GROUP BY segment
ORDER BY total_sales DESC;


-- Query 6: Compare returned and non-returned orders by market.
-- I used EXISTS here because an order can appear more than once in Returns.
SELECT
    o.market,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM returns AS r
            WHERE r.order_id = o.order_id
        ) THEN 'Returned'
        ELSE 'Not Returned'
    END AS return_status,
    COUNT(DISTINCT o.order_id) AS number_of_orders,
    ROUND(SUM(o.sales), 2) AS sales_amount
FROM orders AS o
GROUP BY o.market, return_status
ORDER BY o.market, return_status;


-- Query 7: Show the sales and profit trend by month.
SELECT
    strftime('%Y-%m', order_date) AS order_month,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY strftime('%Y-%m', order_date)
ORDER BY order_month;


-- Query 8: Check how profit changes across the discount bands.
SELECT
    discount_band,
    COUNT(*) AS transaction_lines,
    ROUND(AVG(discount), 3) AS average_discount,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY discount_band
ORDER BY average_discount;


-- Query 9: Find the 10 orders with the highest sales.
SELECT
    order_id,
    COUNT(*) AS product_lines,
    ROUND(SUM(sales), 2) AS order_sales,
    ROUND(SUM(profit), 2) AS order_profit
FROM orders
GROUP BY order_id
ORDER BY order_sales DESC
LIMIT 10;


-- Query 10: Find regions where the total profit is below zero.
SELECT
    region,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY region
HAVING SUM(profit) < 0
ORDER BY total_profit;


-- Extra JOIN query: List returned orders and their sales.
-- The subquery removes repeated order IDs before joining, so sales are not duplicated.
SELECT
    o.order_id,
    o.market,
    ROUND(SUM(o.sales), 2) AS order_sales
FROM orders AS o
INNER JOIN (
    SELECT DISTINCT order_id
    FROM returns
) AS r
    ON o.order_id = r.order_id
GROUP BY o.order_id, o.market
ORDER BY order_sales DESC;


-- Quick check: see if any Orders regions do not match a manager region.
SELECT DISTINCT o.region
FROM orders AS o
LEFT JOIN people AS p
    ON o.region = p.region_standardized
WHERE p.region_standardized IS NULL
ORDER BY o.region;

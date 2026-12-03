-- 02_aggregation_joins.sql — compliance by one dimension at a time (Part B, Task 3)
-- Compliance = SUM(within_sla) * 100.0 / COUNT(delivery_minutes)  (delivered orders only)

-- (a1) Overall compliance under the official rule: delivery_minutes <= 10
SELECT ROUND(SUM(within_sla) * 100.0 / COUNT(delivery_minutes), 2) AS overall_compliance_pct
FROM orders;
-- Result: 79.01

-- (a2) Overall figure if the rule were delivery_minutes < 10 (for the boundary note only)
SELECT ROUND(COUNT(*) * 100.0 / (SELECT COUNT(delivery_minutes) FROM orders), 2)
       AS overall_strict_under_10_pct
FROM orders
WHERE delivery_minutes < 10;
-- Result: 57.75

-- (b1) Compliance by city
SELECT s.city,
       COUNT(o.delivery_minutes) AS delivered_orders,
       ROUND(SUM(o.within_sla) * 100.0 / COUNT(o.delivery_minutes), 2) AS compliance_pct
FROM orders o
INNER JOIN dark_stores s ON o.store_id = s.store_id
GROUP BY s.city
ORDER BY compliance_pct;
-- Result: Bengaluru 78.14, Mumbai 79.89

-- (b2) Compliance by cluster
SELECT s.city,
       s.cluster,
       COUNT(o.delivery_minutes) AS delivered_orders,
       ROUND(SUM(o.within_sla) * 100.0 / COUNT(o.delivery_minutes), 2) AS compliance_pct
FROM orders o
INNER JOIN dark_stores s ON o.store_id = s.store_id
GROUP BY s.city, s.cluster
ORDER BY compliance_pct;
-- Result: lowest Whitefield 72.63 ... highest Thane 85.03

-- (c) Compliance by hour band
SELECT h.band,
       COUNT(o.delivery_minutes) AS delivered_orders,
       ROUND(SUM(o.within_sla) * 100.0 / COUNT(o.delivery_minutes), 2) AS compliance_pct
FROM orders o
INNER JOIN hour_bands h ON STRFTIME('%H', o.order_ts) = h.hour_text
GROUP BY h.band
ORDER BY compliance_pct;
-- Result: Evening 69.17 (lowest) ... Morning 89.92 (highest)

-- (d) Compliance by category, only categories with more than 1000 delivered orders
SELECT category,
       COUNT(delivery_minutes) AS delivered_orders,
       ROUND(SUM(within_sla) * 100.0 / COUNT(delivery_minutes), 2) AS compliance_pct
FROM orders
GROUP BY category
HAVING COUNT(delivery_minutes) > 1000
ORDER BY compliance_pct;
-- Result: Fruits & Vegetables 62.4, Snacks & Beverages 83.56, Dairy & Bread 84.74
-- (Household and Personal Care are removed by the HAVING)

-- (d2) Same query WITHOUT the HAVING — all 5 categories (exported as category_compliance.csv)
SELECT category,
       COUNT(delivery_minutes) AS delivered_orders,
       ROUND(SUM(within_sla) * 100.0 / COUNT(delivery_minutes), 2) AS compliance_pct
FROM orders
GROUP BY category
ORDER BY compliance_pct;

-- (e) LEFT JOIN — orders handled per store, ascending, so a store with no orders surfaces first
SELECT s.store_id,
       s.store_name,
       COUNT(o.order_id) AS orders_handled
FROM dark_stores s
LEFT JOIN orders o ON s.store_id = o.store_id
GROUP BY s.store_id, s.store_name
ORDER BY orders_handled ASC, s.store_id;
-- Result: Powai Annex (not yet live) first with orders_handled = 0
-- (COUNT(o.order_id) ignores the NULL from the unmatched join row; COUNT(*) would wrongly give 1)
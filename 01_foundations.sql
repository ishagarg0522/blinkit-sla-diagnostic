-- 01_foundations.sql — foundational queries (Part B, Task 2)

-- (a) WHERE — stores in Mumbai
SELECT store_id, store_name, city, cluster
FROM dark_stores
WHERE city = 'Mumbai';
-- Returns 7 stores (store_id 1-6 and 13)

-- (b) DISTINCT — the list of clusters
SELECT DISTINCT cluster
FROM dark_stores
ORDER BY cluster;
-- Returns 6 clusters: Andheri, Indiranagar, Koramangala, Powai, Thane, Whitefield

-- (c) LIKE with % — stores whose name starts with Powai
SELECT store_id, store_name
FROM dark_stores
WHERE store_name LIKE 'Powai%';
-- Returns 3 stores: Powai Lake 1, Powai Hiranandani 2, Powai Annex (not yet live)

-- (d) ORDER BY + LIMIT — the 5 slowest orders
SELECT order_id, store_id, order_date, delivery_minutes
FROM orders
WHERE delivery_minutes IS NOT NULL
ORDER BY delivery_minutes DESC, order_id ASC
LIMIT 5;
-- Returns order_id 616, 762, 2565, 3337, 602

-- (e) BETWEEN — orders delivered in 11 to 15 minutes inclusive
SELECT order_id, store_id, delivery_minutes
FROM orders
WHERE delivery_minutes BETWEEN 11 AND 15;
-- Returns 1079 orders

-- (f) IS NULL — orders with no delivery time
SELECT order_id, store_id, status
FROM orders
WHERE delivery_minutes IS NULL;
-- Returns 384 orders (all Cancelled)

-- (g) Temporary column with an alias — minutes over the SLA for delivered orders
SELECT order_id,
       delivery_minutes,
       delivery_minutes - 10 AS minutes_over_sla
FROM orders
WHERE status = 'Delivered';
-- Returns 5616 rows; negative values mean the order beat the 10-minute promise

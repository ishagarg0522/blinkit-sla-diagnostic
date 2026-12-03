-- verify.sql — sanity checks on blinkit_sla.db (Part B, Task 2)
-- Run: python3 run_sql.py verify.sql

-- Row count: dark_stores
SELECT COUNT(*) AS dark_store_rows FROM dark_stores;
-- Result: 13  (12 live stores + Powai Annex, not yet live)

-- Row count: hour_bands
SELECT COUNT(*) AS hour_band_rows FROM hour_bands;
-- Result: 17  (operating hours 06 to 22)

-- Row count: orders
SELECT COUNT(*) AS order_rows FROM orders;
-- Result: 6000

-- Orders by status
SELECT status, COUNT(*) AS orders
FROM orders
GROUP BY status;
-- Result:
--   Cancelled | 384
--   Delivered | 5616

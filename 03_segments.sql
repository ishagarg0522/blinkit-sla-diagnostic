-- 03_segments.sql — cells, ranking and bottleneck patterns (Part B, Task 4)
-- A cell is one (cluster, hour band) combination. Delivered orders only.

-- Main query: one row per cell with rank_in_city and rank_overall
-- (exported as cluster_band_cells.csv, without rank_in_city)
WITH cells AS (
    SELECT s.city,
           s.cluster,
           h.band,
           s.cluster || ' - ' || h.band                                      AS cell_label,
           COUNT(o.delivery_minutes)                                         AS delivered_orders,
           SUM(o.within_sla)                                                 AS within_sla_orders,
           ROUND(SUM(o.within_sla) * 100.0 / COUNT(o.delivery_minutes), 2)   AS compliance_pct,
           ROUND(AVG(o.delivery_minutes), 2)                                 AS avg_minutes
    FROM orders o
    INNER JOIN dark_stores s ON o.store_id = s.store_id
    INNER JOIN hour_bands  h ON STRFTIME('%H', o.order_ts) = h.hour_text
    WHERE o.status = 'Delivered'
    GROUP BY s.city, s.cluster, h.band
    HAVING COUNT(o.delivery_minutes) >= 150      -- guard: removes no cell on this data
)
SELECT city, cluster, band, cell_label,
       delivered_orders, within_sla_orders, compliance_pct, avg_minutes,
       RANK() OVER (PARTITION BY city ORDER BY compliance_pct ASC) AS rank_in_city,
       RANK() OVER (ORDER BY compliance_pct ASC)                   AS rank_overall
FROM cells
ORDER BY rank_overall;
-- Result: all 24 cells qualify. Bottleneck patterns (rank_overall 1-3):
--   1  Whitefield - Lunch     42.63  (rank 1 in Bengaluru)
--   2  Andheri - Evening      48.49  (rank 1 in Mumbai)
--   3  Koramangala - Evening  59.54
-- Best-performing cell (rank_overall 24): Thane - Morning

-- Focus orders: delivered orders of the three focus cells
-- (rank_in_city = 1 in each city, plus the highest rank_overall)
-- (exported as focus_delivery_minutes.csv)
WITH cells AS (
    SELECT s.city, s.cluster, h.band,
           ROUND(SUM(o.within_sla) * 100.0 / COUNT(o.delivery_minutes), 2) AS compliance_pct
    FROM orders o
    INNER JOIN dark_stores s ON o.store_id = s.store_id
    INNER JOIN hour_bands  h ON STRFTIME('%H', o.order_ts) = h.hour_text
    WHERE o.status = 'Delivered'
    GROUP BY s.city, s.cluster, h.band
    HAVING COUNT(o.delivery_minutes) >= 150
),
ranked AS (
    SELECT cluster, band,
           RANK() OVER (PARTITION BY city ORDER BY compliance_pct ASC) AS rank_in_city,
           RANK() OVER (ORDER BY compliance_pct ASC)                   AS rank_overall
    FROM cells
),
focus AS (
    SELECT cluster, band FROM ranked
    WHERE rank_in_city = 1
       OR rank_overall = (SELECT MAX(rank_overall) FROM ranked)
)
SELECT o.order_id, s.city, s.cluster, h.band, o.delivery_minutes
FROM orders o
INNER JOIN dark_stores s ON o.store_id = s.store_id
INNER JOIN hour_bands  h ON STRFTIME('%H', o.order_ts) = h.hour_text
INNER JOIN focus f ON f.cluster = s.cluster AND f.band = h.band
WHERE o.status = 'Delivered'
ORDER BY s.cluster, h.band, o.order_id;
-- Result: 780 rows = 332 Andheri - Evening, 197 Thane - Morning, 251 Whitefield - Lunch

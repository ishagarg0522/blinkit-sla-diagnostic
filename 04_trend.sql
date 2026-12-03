-- 04_trend.sql — trend over the four weeks (Part B, Task 5)

-- (a) Daily compliance for all 28 days (exported as daily_compliance.csv)
SELECT order_date,
       COUNT(delivery_minutes) AS delivered_orders,
       ROUND(SUM(within_sla) * 100.0 / COUNT(delivery_minutes), 2) AS compliance_pct
FROM orders
GROUP BY order_date
ORDER BY order_date;
-- Result: 28 rows; first day 2026-10-05 = 76.5, last day 2026-11-01 = 73.91,
-- lowest day 2026-10-31 = 72.86

-- (b1) Overall compliance, first 7 days
SELECT ROUND(SUM(within_sla) * 100.0 / COUNT(delivery_minutes), 2) AS first_7_days_pct
FROM orders
WHERE order_date BETWEEN '2026-10-05' AND '2026-10-11';
-- Result: 80.97

-- (b2) Overall compliance, last 7 days
SELECT ROUND(SUM(within_sla) * 100.0 / COUNT(delivery_minutes), 2) AS last_7_days_pct
FROM orders
WHERE order_date BETWEEN '2026-10-26' AND '2026-11-01';
-- Result: 76.14

-- KPI summary row (exported as kpi_summary.csv)
SELECT
  (SELECT ROUND(SUM(within_sla) * 100.0 / COUNT(delivery_minutes), 2) FROM orders)
      AS overall_compliance_pct,
  (SELECT ROUND(SUM(within_sla) * 100.0 / COUNT(delivery_minutes), 2) FROM orders
    WHERE order_date BETWEEN '2026-10-05' AND '2026-10-11')
      AS first_7_days_pct,
  (SELECT ROUND(SUM(within_sla) * 100.0 / COUNT(delivery_minutes), 2) FROM orders
    WHERE order_date BETWEEN '2026-10-26' AND '2026-11-01')
      AS last_7_days_pct;
-- Result: 79.01, 80.97, 76.14
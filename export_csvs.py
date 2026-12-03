"""Export the five Part B result sets to CSV in the repo root (Part B, Task 6).

Each CSV is the unedited output of a query in the .sql files. Run once:
    python3 export_csvs.py
Do not edit the CSVs by hand afterwards.
"""
import csv
import sqlite3

from run_sql import DB, statements


def find(path, label_start):
    for label, sql in statements(path):
        if label.startswith(label_start):
            return sql.rstrip(";")
    raise KeyError(f"{label_start} not found in {path}")


EXPORTS = {
    # Task 4 result, keeping exactly the requested columns, ordered by rank_overall
    "cluster_band_cells.csv":
        "SELECT city, cluster, band, cell_label, delivered_orders, within_sla_orders, "
        "compliance_pct, avg_minutes, rank_overall FROM ("
        + find("03_segments.sql", "Main query") + ") ORDER BY rank_overall, cell_label",
    "daily_compliance.csv": find("04_trend.sql", "(a) Daily compliance"),
    "category_compliance.csv": find("02_aggregation_joins.sql", "(d2)"),
    "kpi_summary.csv": find("04_trend.sql", "KPI summary row"),
    "focus_delivery_minutes.csv": find("03_segments.sql", "Focus orders"),
}

if __name__ == "__main__":
    conn = sqlite3.connect(DB)
    for name, sql in EXPORTS.items():
        cur = conn.execute(sql)
        rows = cur.fetchall()
        with open(name, "w", newline="", encoding="utf-8") as f:
            w = csv.writer(f)
            w.writerow([d[0] for d in cur.description])
            w.writerows(rows)
        print(f"{name}: {len(rows)} rows")
    conn.close()

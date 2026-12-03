"""Run every statement in a .sql file against blinkit_sla.db and print the results.

Usage:  python3 run_sql.py 02_aggregation_joins.sql
Also imported by export_csvs.py, so the CSVs come from the same SQL files.
"""
import sqlite3
import sys

DB = "blinkit_sla.db"


def statements(path):
    """Split a .sql file into (label, sql) pairs. The label is the first line of the
    comment block (after a blank line) that comes before the statement."""
    out, buf, label, new_block = [], [], "", True
    with open(path, encoding="utf-8") as f:
        for line in f:
            stripped = line.strip()
            if stripped.startswith("--") and not buf:
                if new_block:
                    label = stripped.lstrip("- ").strip()
                    new_block = False
                continue
            if stripped.startswith("--"):
                continue
            if not stripped and not buf:
                new_block = True
                continue
            buf.append(line)
            text = "".join(buf)
            if sqlite3.complete_statement(text):
                out.append((label, text.strip()))
                buf = []
                new_block = True
    return out


def main(path):
    conn = sqlite3.connect(DB)
    print("SQLite version:", sqlite3.sqlite_version)
    for label, sql in statements(path):
        cur = conn.execute(sql)
        rows = cur.fetchall()
        cols = [d[0] for d in cur.description]
        print(f"\n== {label}  ({len(rows)} rows)")
        print(" | ".join(cols))
        for r in rows[:30]:
            print(" | ".join(str(v) for v in r))
        if len(rows) > 30:
            print(f"... {len(rows) - 30} more rows")
    conn.close()


if __name__ == "__main__":
    main(sys.argv[1])

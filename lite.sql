#!/usr/bin/env python3
import sqlite3
import sys
import os

def list_tables(db_path, show_schema=True, show_count=True, show_sample_rows=0):
    if not os.path.exists(db_path):
        print(f"Database file '{db_path}' does not exist.")
        return
    try:
        conn = sqlite3.connect(db_path)
        conn.row_factory = sqlite3.Row
        cur = conn.cursor()

        cur.execute("""
            SELECT name
            FROM sqlite_master
            WHERE type='table' AND name NOT LIKE 'sqlite_%'
            ORDER BY name;
        """)
        tables = [r["name"] for r in cur.fetchall()]
        if not tables:
            print("No tables found.")
            return

        for t in tables:
            print(f"Table: {t}")
            if show_schema:
                cur.execute(f"PRAGMA table_info({t});")
                cols = cur.fetchall()
                schema = ", ".join(f"{c['name']} {c['type']}" for c in cols)
                print(f"  Schema: {schema if schema else '(no columns)'}")
            if show_count:
                try:
                    cur.execute(f"SELECT COUNT(*) AS cnt FROM \"{t}\";")
                    cnt = cur.fetchone()["cnt"]
                except sqlite3.DatabaseError:
                    cnt = "N/A"
                print(f"  Rows: {cnt}")
            if show_sample_rows and cols:
                col_names = [c["name"] for c in cols]
                cur.execute(f"SELECT * FROM \"{t}\" LIMIT {int(show_sample_rows)};")
                rows = cur.fetchall()
                if rows:
                    print("  Sample rows:")
                    for r in rows:
                        vals = [str(r[c]) for c in col_names]
                        print("   - " + ", ".join(f"{cn}={v}" for cn, v in zip(col_names, vals)))
            print()
    except sqlite3.Error as e:
        print("SQLite error:", e)
    finally:
        try:
            conn.close()
        except:
            pass

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python3 list_tables.py path/to/database.db [sample_rows]")
        sys.exit(1)
    db_file = sys.argv[1]
    sample = int(sys.argv[2]) if len(sys.argv) > 2 else 0
    list_tables(db_file, show_schema=True, show_count=True, show_sample_rows=sample)

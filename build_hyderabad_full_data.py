#!/usr/bin/env python3
"""
Build a fuller Hyderabad data pack.

This script orchestrates the existing settlement, tourism, OSM, and curated
experience loaders, then can export the combined city data to SQL and JSON.

Usage examples:

    python build_hyderabad_full_data.py
    python build_hyderabad_full_data.py --export-sql exports/hyderabad_full_dump.sql
    python build_hyderabad_full_data.py --export-json exports/hyderabad_snapshot.json
    python build_hyderabad_full_data.py --export-sql exports/hyderabad_full_dump.sql --export-json exports/hyderabad_snapshot.json
"""

from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
from datetime import UTC, date, datetime
from decimal import Decimal
from pathlib import Path
from typing import Any, Dict, List

import mysql.connector
from dotenv import load_dotenv

load_dotenv()

PROJECT_ROOT = Path(__file__).resolve().parent
DB_HOST = os.getenv("DB_HOST", "localhost")
DB_USER = os.getenv("DB_USER", "root")
DB_PASS = os.getenv("DB_PASSWORD")
DB_NAME = os.getenv("DB_NAME", "hyderabad_tourism")

SOURCE_SCRIPTS = [
    "sync_localities_csv_to_db.py",
    "import_schema_tourist_places.py",
    "expand_hyderabad_osm_data.py",
    "expand_hyderabad_experiences.py",
]

EXPORT_TABLES = ["areas", "tourist_places", "localities_data"]


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Build and export Hyderabad data.")
    parser.add_argument(
        "--export-sql",
        type=Path,
        help="Write a Hyderabad-only SQL data dump to this path.",
    )
    parser.add_argument(
        "--export-json",
        type=Path,
        help="Write a Hyderabad data snapshot as JSON to this path.",
    )
    parser.add_argument(
        "--skip-imports",
        action="store_true",
        help="Skip the import/enrichment scripts and only export the current database state.",
    )
    return parser.parse_args()


def connect_db():
    if not DB_PASS:
        raise RuntimeError("DB_PASSWORD is missing. Set it in your environment or .env file.")
    return mysql.connector.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASS,
        database=DB_NAME,
        charset="utf8mb4",
    )


def run_script(script_name: str) -> None:
    script_path = PROJECT_ROOT / script_name
    print(f"[run] {script_name}")
    subprocess.run([sys.executable, str(script_path)], check=True, cwd=str(PROJECT_ROOT))


def ensure_parent(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)


def sql_literal(value: Any) -> str:
    if value is None:
        return "NULL"
    if isinstance(value, bool):
        return "1" if value else "0"
    if isinstance(value, (int, float, Decimal)):
        return str(value)
    if isinstance(value, datetime):
        return f"'{value.isoformat(sep=' ')}'"
    if isinstance(value, date):
        return f"'{value.isoformat()}'"

    text = str(value)
    text = text.replace("\\", "\\\\").replace("'", "\\'")
    text = text.replace("\r", "\\r").replace("\n", "\\n")
    return f"'{text}'"


def fetch_table_rows(cursor, table_name: str) -> tuple[List[str], List[Dict[str, Any]]]:
    cursor.execute(f"SELECT * FROM `{table_name}` ORDER BY `id`")
    columns = [column[0] for column in cursor.description]
    rows = cursor.fetchall()
    result = []
    for row in rows:
        result.append(dict(zip(columns, row)))
    return columns, result


def write_sql_dump(output_path: Path) -> None:
    ensure_parent(output_path)
    db = connect_db()
    cursor = db.cursor()

    try:
        with output_path.open("w", encoding="utf-8", newline="\n") as handle:
            handle.write("-- BharatNavX Hyderabad data dump\n")
            handle.write(f"-- Generated: {datetime.now(UTC).isoformat()}\n\n")
            handle.write(f"CREATE DATABASE IF NOT EXISTS `{DB_NAME}` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;\n")
            handle.write(f"USE `{DB_NAME}`;\n\n")
            handle.write("SET FOREIGN_KEY_CHECKS=0;\n\n")

            for table_name in EXPORT_TABLES:
                columns, rows = fetch_table_rows(cursor, table_name)
                handle.write(f"DELETE FROM `{table_name}`;\n")
                if not rows:
                    handle.write("\n")
                    continue

                column_sql = ", ".join(f"`{column}`" for column in columns)
                for row in rows:
                    value_sql = ", ".join(sql_literal(row[column]) for column in columns)
                    handle.write(
                        f"INSERT INTO `{table_name}` ({column_sql}) VALUES ({value_sql});\n"
                    )
                handle.write("\n")

            handle.write("SET FOREIGN_KEY_CHECKS=1;\n")

        print(f"[export] SQL dump written to {output_path}")
    finally:
        cursor.close()
        db.close()


def write_json_snapshot(output_path: Path) -> None:
    ensure_parent(output_path)
    db = connect_db()
    cursor = db.cursor()

    try:
        snapshot: Dict[str, Any] = {
            "database": DB_NAME,
            "generated_at": datetime.now(UTC).isoformat(),
            "tables": {},
        }

        for table_name in EXPORT_TABLES:
            _, rows = fetch_table_rows(cursor, table_name)
            snapshot["tables"][table_name] = rows

        output_path.write_text(json.dumps(snapshot, indent=2, ensure_ascii=True, default=str), encoding="utf-8")
        print(f"[export] JSON snapshot written to {output_path}")
    finally:
        cursor.close()
        db.close()


def main() -> None:
    args = parse_args()

    if not args.skip_imports:
        for script_name in SOURCE_SCRIPTS:
            run_script(script_name)

    if not args.export_sql and not args.export_json:
        return

    if args.export_sql:
        write_sql_dump(args.export_sql)

    if args.export_json:
        write_json_snapshot(args.export_json)


if __name__ == "__main__":
    main()
#!/usr/bin/env python3
"""
Import the large Hyderabad tourism dataset from schema.sql into the live database.

This script only extracts the tourist_places insert block so it can expand the
city tourism module without dropping the auth database or settlement data.
"""

from pathlib import Path
import os

import mysql.connector
from dotenv import load_dotenv

load_dotenv()

DB_HOST = "localhost"
DB_USER = "root"
DB_PASS = os.getenv("DB_PASSWORD")
DB_NAME = "hyderabad_tourism"
SCHEMA_PATH = Path(__file__).with_name("schema.sql")

START_MARKER = "INSERT INTO tourist_places"
END_MARKER = "-- ================================================================\n-- VIEW"


def main():
    if not DB_PASS:
        raise RuntimeError("DB_PASSWORD missing. Set it in .env before importing schema data.")

    schema_text = SCHEMA_PATH.read_text(encoding="utf-8")
    start = schema_text.find(START_MARKER)
    end = schema_text.find(END_MARKER, start)
    if start == -1 or end == -1:
        raise RuntimeError("Could not locate the tourist_places block inside schema.sql")

    insert_sql = schema_text[start:end].strip()
    insert_sql = insert_sql.replace("INSERT INTO tourist_places", "INSERT IGNORE INTO tourist_places", 1)

    db = mysql.connector.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASS,
        database=DB_NAME,
        charset="utf8mb4",
    )
    cursor = db.cursor()
    cursor.execute(insert_sql)
    db.commit()

    cursor.execute("SELECT COUNT(*) FROM tourist_places")
    count = cursor.fetchone()[0]
    cursor.close()
    db.close()

    print(f"Tourist places imported successfully. Current count: {count}")


if __name__ == "__main__":
    main()

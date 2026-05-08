#!/usr/bin/env python3
"""
Sync the full Hyderabad settlement dataset from localities_data.csv into MySQL.

This makes the locality module full-city ready by loading the 1000-row CSV into
localities_data so the app and admin dashboard can query the same source of truth.
"""

import csv
import os
from pathlib import Path

import mysql.connector
from dotenv import load_dotenv

load_dotenv()

DB_HOST = "localhost"
DB_USER = "root"
DB_PASS = os.getenv("DB_PASSWORD")
DB_NAME = "hyderabad_tourism"
CSV_PATH = Path(__file__).with_name("localities_data.csv")


def connect_db():
    return mysql.connector.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASS,
        database=DB_NAME,
        charset="utf8mb4",
    )


def ensure_table(cursor):
    cursor.execute(
        """
        CREATE TABLE IF NOT EXISTS localities_data (
            id INT AUTO_INCREMENT PRIMARY KEY,
            `Area` VARCHAR(120) NOT NULL,
            `Zone (Hyderabad Side)` VARCHAR(40),
            `Exact House Address (Rent)` TEXT,
            `Rent Amount` INT,
            `Exact PG/Hostel Address` TEXT,
            `PG Rent` INT,
            `Nearby School` VARCHAR(255),
            `Nearby College` VARCHAR(255),
            `Nearest Metro Station` VARCHAR(255),
            `Nearest Hospital` VARCHAR(255),
            `Safety Rating (1-10)` INT,
            `Safety Status` VARCHAR(80),
            `Crime Level` VARCHAR(80),
            `Street Lighting Status` VARCHAR(80),
            `Police Patrol Status` VARCHAR(80)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
        """
    )

    # If the table already exists from an older setup, add any missing columns.
    required_columns = {
        "Area": "VARCHAR(120) NOT NULL",
        "Zone (Hyderabad Side)": "VARCHAR(40)",
        "Exact House Address (Rent)": "TEXT",
        "Rent Amount": "INT",
        "Exact PG/Hostel Address": "TEXT",
        "PG Rent": "INT",
        "Nearby School": "VARCHAR(255)",
        "Nearby College": "VARCHAR(255)",
        "Nearest Metro Station": "VARCHAR(255)",
        "Nearest Hospital": "VARCHAR(255)",
        "Safety Rating (1-10)": "INT",
        "Safety Status": "VARCHAR(80)",
        "Crime Level": "VARCHAR(80)",
        "Street Lighting Status": "VARCHAR(80)",
        "Police Patrol Status": "VARCHAR(80)",
    }

    cursor.execute(
        """
        SELECT COLUMN_NAME
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'localities_data'
        """
    )
    existing = {row[0] for row in cursor.fetchall()}
    for column_name, column_type in required_columns.items():
        if column_name not in existing:
            cursor.execute(f"ALTER TABLE localities_data ADD COLUMN `{column_name}` {column_type}")


def read_rows():
    if not CSV_PATH.exists():
        raise FileNotFoundError(f"CSV file not found: {CSV_PATH}")

    with CSV_PATH.open("r", encoding="utf-8", newline="") as handle:
        reader = csv.DictReader(handle)
        for row in reader:
            yield row


def parse_int(value):
    try:
        return int(str(value).strip())
    except Exception:
        return None


def run():
    if not DB_PASS:
        raise RuntimeError("DB_PASSWORD missing. Set it in your .env file before syncing localities.")

    db = connect_db()
    cursor = db.cursor()
    ensure_table(cursor)

    cursor.execute("DELETE FROM localities_data")

    insert_sql = """
    INSERT INTO localities_data (
        `Area`, `Zone (Hyderabad Side)`, `Exact House Address (Rent)`, `Rent Amount`,
        `Exact PG/Hostel Address`, `PG Rent`, `Nearby School`, `Nearby College`,
        `Nearest Metro Station`, `Nearest Hospital`, `Safety Rating (1-10)`,
        `Safety Status`, `Crime Level`, `Street Lighting Status`, `Police Patrol Status`
    ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
    """

    count = 0
    for row in read_rows():
        cursor.execute(
            insert_sql,
            (
                row.get("Area", "").strip(),
                row.get("Zone (Hyderabad Side)", "").strip(),
                row.get("Exact House Address (Rent)", "").strip(),
                parse_int(row.get("Rent Amount")),
                row.get("Exact PG/Hostel Address", "").strip(),
                parse_int(row.get("PG Rent")),
                row.get("Nearby School", "").strip(),
                row.get("Nearby College", "").strip(),
                row.get("Nearest Metro Station", "").strip(),
                row.get("Nearest Hospital", "").strip(),
                parse_int(row.get("Safety Rating (1-10)")),
                row.get("Safety Status", "").strip(),
                row.get("Crime Level", "").strip(),
                row.get("Street Lighting Status", "").strip(),
                row.get("Police Patrol Status", "").strip(),
            ),
        )
        count += 1

    db.commit()
    cursor.execute("SELECT COUNT(*) FROM localities_data")
    total = cursor.fetchone()[0]
    cursor.close()
    db.close()

    print(f"Loaded {count} locality rows from CSV.")
    print(f"Current localities_data table rows: {total}")


if __name__ == "__main__":
    run()

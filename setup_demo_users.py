#!/usr/bin/env python3
"""Promote an existing BharatNavX user to admin (no demo credentials)."""

import mysql.connector
import os
from dotenv import load_dotenv

load_dotenv()

DB_HOST = "localhost"
DB_USER = "root"
DB_PASS = os.getenv("DB_PASSWORD")
DB_AUTH = "bharatnavx_auth"

TARGET_ADMIN_EMAIL = os.getenv("ADMIN_EMAIL", "").strip().lower()

try:
    if not TARGET_ADMIN_EMAIL:
        raise ValueError("Set ADMIN_EMAIL in .env to promote an existing user.")

    db = mysql.connector.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASS,
        database=DB_AUTH
    )
    cursor = db.cursor(dictionary=True)
    print("[OK] Connected to database\n")
    
    # Add is_admin column if not exists
    cursor.execute("DESCRIBE users")
    columns = [row['Field'] for row in cursor.fetchall()]
    
    if 'is_admin' not in columns:
        print("[+] Adding is_admin column...")
        cursor.execute("ALTER TABLE users ADD COLUMN is_admin BOOLEAN DEFAULT FALSE")
        db.commit()
        print("[OK] Column added\n")

    cursor.execute("SELECT id, username, email, is_admin FROM users WHERE email = %s", (TARGET_ADMIN_EMAIL,))
    user = cursor.fetchone()
    if not user:
        raise ValueError(f"No user found with email: {TARGET_ADMIN_EMAIL}. Ask that user to sign up first.")

    if not user.get('is_admin'):
        cursor.execute("UPDATE users SET is_admin = 1 WHERE id = %s", (user['id'],))
        db.commit()

    print("\n[OK] Admin role ensured for existing account:")
    print("-" * 70)
    print("Username: %s" % user['username'])
    print("Email:    %s" % user['email'])
    print("Role:     ADMIN")
    print("-" * 70)
    
    cursor.close()
    db.close()

    print("\n[OK] Done. No hardcoded demo users were created.")
    
except Exception as e:
    print("[ERROR] %s: %s" % (type(e).__name__, str(e)))


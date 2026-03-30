#!/usr/bin/env python3
"""Setup demo users for BharatNavX testing"""

import mysql.connector
import hashlib
import os
from dotenv import load_dotenv

load_dotenv()

DB_HOST = "localhost"
DB_USER = "root"
DB_PASS = os.getenv("DB_PASSWORD")
DB_AUTH = "bharatnavx_auth"

def hash_password(password):
    return hashlib.sha256(password.encode()).hexdigest()

try:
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
    
    # Setup demo users
    users_data = [
        ("Test User", "testuser", "test@example.com", hash_password("Test@123"), 0),
        ("BharatNavX Admin", "admin", "admin@bharatnavx.com", hash_password("AdminPass123"), 1)
    ]
    
    for full_name, username, email, pwd_hash, is_admin in users_data:
        cursor.execute("SELECT id FROM users WHERE email = %s", (email,))
        if cursor.fetchone():
            print("[*] User '%s' already exists" % username)
        else:
            cursor.execute(
                "INSERT INTO users (full_name, username, email, password_hash, is_admin, is_verified) VALUES (%s, %s, %s, %s, %s, %s)",
                (full_name, username, email, pwd_hash, is_admin, 1)
            )
            db.commit()
            role = "[ADMIN]" if is_admin else "[USER]"
            print("[+] Created %s: %s" % (role, username))
    
    # Show all demo users
    print("\n[*] Demo Users Setup:")
    print("-" * 70)
    cursor.execute("SELECT username, email, is_admin FROM users WHERE username IN ('testuser', 'admin')")
    for row in cursor.fetchall():
        role = "[ADMIN]" if row['is_admin'] else "[USER]"
        print("%-15s | %-15s | %s" % (role, row['username'], row['email']))
    print("-" * 70)
    
    cursor.close()
    db.close()
    
    print("\n[OK] Demo users setup complete!")
    print("\n[*] Login Credentials:")
    print("    Regular User: testuser / Test@123")
    print("    Admin User:   admin / AdminPass123")
    print("\n[*] Credentials are shown on the login page!")
    
except Exception as e:
    print("[ERROR] %s: %s" % (type(e).__name__, str(e)))


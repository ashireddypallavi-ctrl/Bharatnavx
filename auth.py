# ================================================================
# BHARATNAVX — Authentication Blueprint (Fixed)
# ================================================================

from flask import Blueprint, render_template, request, redirect, url_for, session
import mysql.connector
import hashlib
import os
from datetime import datetime, timedelta
from functools import wraps
import re

auth = Blueprint('auth', __name__)

# ── DB connection ─────────────────────────────────────────────
def get_auth_db():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password=os.getenv("DB_PASSWORD"),
        database="bharatnavx_auth"
    )

def hash_password(password):
    return hashlib.sha256(password.encode()).hexdigest()

def is_logged_in():
    return 'user_id' in session

def login_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if not is_logged_in():
            return redirect(url_for('auth.login'))
        return f(*args, **kwargs)
    return decorated
import random, datetime, smtplib
from email.message import EmailMessage

def generate_otp():
    return str(random.randint(100000, 999999))

def send_otp_email(to_email, otp):
    msg = EmailMessage()
    msg['Subject'] = 'BharatNavX Password Reset OTP'
    msg['From'] = 'no-reply@bharatnavx.in'
    msg['To'] = to_email
    msg.set_content(f'Your OTP to reset your password is: {otp}\nIt expires in 10 minutes.')

    server = smtplib.SMTP('smtp.gmail.com', 587)
    server.starttls()
    server.login('your_email@gmail.com', 'your_app_password')
    server.send_message(msg)
    server.quit()

# ── LOGIN ─────────────────────────────────────────────────────
@auth.route('/login', methods=['GET', 'POST'])
def login():
    if is_logged_in():
        return redirect(url_for('home'))

    error = None
    message = request.args.get('message')

    if request.method == 'POST':
        identifier = request.form.get('identifier', '').strip()
        password   = request.form.get('password', '').strip()

        if not identifier or not password:
            error = 'Please fill in all fields.'
        else:
            try:
                db = get_auth_db()
                cursor = db.cursor(dictionary=True)
                cursor.execute(
                    "SELECT * FROM users WHERE email=%s OR username=%s",
                    (identifier, identifier)
                )
                user = cursor.fetchone()
                cursor.close()
                db.close()

                if user and user['password_hash'] == hash_password(password):
                    session['user_id']   = user['id']
                    session['username']  = user['username']
                    session['full_name'] = user['full_name']
                    session['email']     = user['email']
                    session['is_admin']  = user.get('is_admin', False)

                    # Redirect based on role
                    if session.get('is_admin'):
                        return redirect(url_for('admin_dashboard'))
                    else:
                        return redirect(url_for('home'))
                else:
                    error = 'Invalid username/email or password.'
            except Exception as e:
                error = f'Database error: {str(e)}'

    return render_template('auth/login.html', error=error, message=message, page='login')

# ── SIGNUP ────────────────────────────────────────────────────
@auth.route('/signup', methods=['GET', 'POST'])
def signup():
    if is_logged_in():
        return redirect(url_for('home'))

    error = None
    if request.method == 'POST':
        full_name = request.form.get('full_name', '').strip()
        username  = request.form.get('username', '').strip()
        email     = request.form.get('email', '').strip().lower()
        password  = request.form.get('password', '').strip()
        confirm   = request.form.get('confirm_password', '').strip()

        # --- Step 1: Validate all fields ---
        if not all([full_name, username, email, password, confirm]):
            error = 'Please fill in all fields.'
        
        # --- Step 2: Password checks ---
        elif len(password) < 6:
            error = 'Password must be at least 6 characters.'
        elif password != confirm:
            error = 'Passwords do not match.'
        
        # --- Step 3: Email domain validation ---
        elif not re.match(r'^[\w\.-]+@(gmail\.com|yahoo\.com)$', email):
            error = 'Invalid Email.'
        
        else:
            try:
                db = get_auth_db()
                cursor = db.cursor(dictionary=True)
                cursor.execute(
                    "SELECT id FROM users WHERE email=%s OR username=%s",
                    (email, username)
                )
                if cursor.fetchone():
                    error = 'Email or username already registered.'
                else:
                    cursor.execute(
                        "INSERT INTO users (full_name, username, email, password_hash) VALUES (%s, %s, %s, %s)",
                        (full_name, username, email, hash_password(password))
                    )
                    db.commit()
                    cursor.close()
                    db.close()
                    return redirect(url_for('auth.login', message="Account created! Please login."))
                cursor.close()
                db.close()
            except Exception as e:
                error = f'Database error: {str(e)}'

    return render_template('auth/login.html', error=error, page='signup')

# ── FORGOT PASSWORD ───────────────────────────────────────────
@auth.route('/forgot-password', methods=['GET', 'POST'])
def forgot_password():
    message, error = None, None
    if request.method == 'POST':
        email = request.form.get('email', '').strip().lower()
        try:
            db = get_auth_db()
            cursor = db.cursor(dictionary=True)
            cursor.execute("SELECT id FROM users WHERE email=%s", (email,))
            user = cursor.fetchone()
            if user:
                # Generate 6-digit OTP
                otp = str(random.randint(100000, 999999))
                expires = datetime.now() + timedelta(hours=1)

                # Save OTP in DB
                cursor.execute(
                    "INSERT INTO password_reset_codes (user_id, otp_code, expires_at) VALUES (%s, %s, %s)",
                    (user['id'], otp, expires)
                )
                db.commit()

                # Send OTP email
                send_otp_email(email, otp)

                message = 'OTP sent to your email. Check inbox and spam!'
            else:
                error = 'No account found with that email.'
            cursor.close()
            db.close()
        except Exception as e:
            error = f'Database error: {str(e)}'

    return render_template('auth/login.html', error=error, message=message, page='forgot')

# ── RESET PASSWORD ────────────────────────────────────────────
@auth.route('/reset-password', methods=['GET', 'POST'])
def reset_password():
    error, message = None, None
    if request.method == 'POST':
        email = request.form.get('email', '').strip().lower()
        otp_code = request.form.get('otp', '').strip()
        pwd = request.form.get('password', '').strip()
        conf = request.form.get('confirm_password', '').strip()

        if pwd != conf or len(pwd) < 6:
            error = 'Passwords mismatch or too short.'
            return render_template('auth/login.html', error=error, page='reset')

        try:
            db = get_auth_db()
            cursor = db.cursor(dictionary=True)
            # Get user
            cursor.execute("SELECT id FROM users WHERE email=%s", (email,))
            user = cursor.fetchone()
            if not user:
                error = 'Invalid email.'
            else:
                # Check OTP
                cursor.execute("""
                    SELECT * FROM password_reset_codes 
                    WHERE user_id=%s AND otp_code=%s AND used=FALSE AND expires_at > NOW()
                """, (user['id'], otp_code))
                otp_row = cursor.fetchone()
                if otp_row:
                    # Update password
                    cursor.execute(
                        "UPDATE users SET password_hash=%s WHERE id=%s",
                        (hash_password(pwd), user['id'])
                    )
                    # Mark OTP used
                    cursor.execute(
                        "UPDATE password_reset_codes SET used=TRUE WHERE id=%s",
                        (otp_row['id'],)
                    )
                    db.commit()
                    message = 'Password updated! Login now.'
                else:
                    error = 'Invalid or expired OTP.'
            cursor.close()
            db.close()
        except Exception as e:
            error = f'Database error: {str(e)}'

    return render_template('auth/login.html', error=error, message=message, page='reset')

# ── LOGOUT ────────────────────────────────────────────────────
@auth.route('/logout')
def logout():
    session.clear()
    return redirect(url_for('home'))
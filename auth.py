# ================================================================
# BHARATNAVX — Authentication Blueprint (Fixed)
# ================================================================

from flask import Blueprint, render_template, request, redirect, url_for, session
import mysql.connector
import hashlib
import hmac
import os
import secrets
import time
from datetime import datetime, timedelta
from functools import wraps
from collections import defaultdict
import re
import random
import smtplib
import pyotp
from urllib.parse import quote
from werkzeug.security import generate_password_hash, check_password_hash

auth = Blueprint('auth', __name__)
_rate_limit_buckets = defaultdict(list)

# ── DB connection ─────────────────────────────────────────────
def _auth_db_connection_kwargs() -> dict:
    db_unix_socket = os.getenv("DB_UNIX_SOCKET", "").strip()
    db_host = os.getenv("DB_HOST", "127.0.0.1")
    db_port = int(os.getenv("DB_PORT", "3306"))
    db_user = os.getenv("DB_USER", "root")
    db_pass = os.getenv("DB_PASSWORD")
    db_name = os.getenv("DB_AUTH", "bharatnavx_auth")

    kwargs = {
        "user": db_user,
        "password": db_pass,
        "database": db_name,
    }
    if db_unix_socket:
        kwargs["unix_socket"] = db_unix_socket
    else:
        kwargs["host"] = db_host
        kwargs["port"] = db_port
    return kwargs


def get_auth_db():
    return mysql.connector.connect(**_auth_db_connection_kwargs())

def hash_password(password):
    return generate_password_hash(password)


def verify_password(stored_hash, password):
    if not stored_hash:
        return False

    if stored_hash.startswith(('pbkdf2:', 'scrypt:', 'argon2:')):
        try:
            return check_password_hash(stored_hash, password)
        except ValueError:
            return False

    legacy_hash = hashlib.sha256(password.encode()).hexdigest()
    return hmac.compare_digest(stored_hash, legacy_hash)


def password_meets_policy(password: str) -> bool:
    if len(password) < 8:
        return False
    has_letter = any(ch.isalpha() for ch in password)
    has_digit = any(ch.isdigit() for ch in password)
    return has_letter and has_digit


def is_rate_limited(bucket_key: str, limit: int = 8, window_seconds: int = 900) -> bool:
    now = time.time()
    recent_attempts = [ts for ts in _rate_limit_buckets[bucket_key] if now - ts < window_seconds]
    _rate_limit_buckets[bucket_key] = recent_attempts
    return len(recent_attempts) >= limit


def add_rate_attempt(bucket_key: str) -> None:
    _rate_limit_buckets[bucket_key].append(time.time())


def clear_rate_attempts(bucket_key: str) -> None:
    _rate_limit_buckets.pop(bucket_key, None)

def is_logged_in():
    return 'user_id' in session

def login_required(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        if not is_logged_in():
            return redirect(url_for('auth.login'))
        return f(*args, **kwargs)
    return decorated
from email.message import EmailMessage


def normalize_phone(phone: str) -> str:
    return re.sub(r'\D', '', phone or '')


def is_valid_phone(phone: str) -> bool:
    digits = normalize_phone(phone)
    return 10 <= len(digits) <= 15


def format_phone_variants(phone: str):
    digits = normalize_phone(phone)
    if not digits:
        return []
    variants = {digits, f'+{digits}'}
    if len(digits) > 10:
        variants.add(digits[-10:])
        variants.add(f'+{digits[-10:]}')
    return list(variants)


def mask_email(email: str) -> str:
    if not email or '@' not in email:
        return 'your email'
    local, domain = email.split('@', 1)
    if len(local) <= 2:
        masked_local = local[0] + '*'
    else:
        masked_local = local[0] + ('*' * (len(local) - 2)) + local[-1]
    return f'{masked_local}@{domain}'


def mask_phone(phone: str) -> str:
    digits = normalize_phone(phone)
    if len(digits) < 4:
        return 'your phone'
    return ('*' * max(0, len(digits) - 4)) + digits[-4:]


def users_table_has_phone(cursor):
    cursor.execute("""
        SELECT 1
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = 'users'
          AND COLUMN_NAME = 'phone'
        LIMIT 1
    """)
    return cursor.fetchone() is not None


def table_has_column(cursor, table_name: str, column_name: str) -> bool:
    cursor.execute(
        """
        SELECT 1
        FROM information_schema.COLUMNS
        WHERE TABLE_SCHEMA = DATABASE()
          AND TABLE_NAME = %s
          AND COLUMN_NAME = %s
        LIMIT 1
        """,
        (table_name, column_name)
    )
    return cursor.fetchone() is not None


def ensure_password_reset_table(cursor):
    """Create/upgrade reset OTP storage to avoid runtime failures on partial DB setup."""
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS password_reset_codes (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            otp_code VARCHAR(6) NOT NULL,
            expires_at DATETIME NOT NULL,
            used BOOLEAN DEFAULT FALSE,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        ) ENGINE=InnoDB
    """)
    # Backfill columns if table exists from older schema (MySQL-version safe).
    if not table_has_column(cursor, 'password_reset_codes', 'used'):
        cursor.execute("ALTER TABLE password_reset_codes ADD COLUMN used BOOLEAN DEFAULT FALSE")
    if not table_has_column(cursor, 'password_reset_codes', 'expires_at'):
        cursor.execute("ALTER TABLE password_reset_codes ADD COLUMN expires_at DATETIME NOT NULL")
    if not table_has_column(cursor, 'password_reset_codes', 'created_at'):
        cursor.execute("ALTER TABLE password_reset_codes ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP")


def ensure_password_reset_token_table(cursor):
    """Create token table for one-time reset links."""
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS password_reset_tokens (
            id INT AUTO_INCREMENT PRIMARY KEY,
            user_id INT NOT NULL,
            token_hash VARCHAR(64) NOT NULL,
            expires_at DATETIME NOT NULL,
            used BOOLEAN DEFAULT FALSE,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id),
            INDEX idx_token_hash (token_hash),
            INDEX idx_user_expiry (user_id, expires_at)
        ) ENGINE=InnoDB
    """)


def hash_reset_token(token: str) -> str:
    return hashlib.sha256(token.encode()).hexdigest()

def generate_otp():
    return str(random.randint(100000, 999999))

def send_otp_email(to_email, otp):
    allow_console_otp = os.getenv('ALLOW_CONSOLE_OTP', '1') == '1'
    smtp_host = os.getenv('SMTP_HOST', 'smtp.gmail.com')
    smtp_port = int(os.getenv('SMTP_PORT', '587'))
    smtp_user = os.getenv('SMTP_USER')
    smtp_pass = os.getenv('SMTP_PASSWORD')
    smtp_from = os.getenv('SMTP_FROM_EMAIL', smtp_user or 'no-reply@bharatnavx.in')

    if not smtp_user or not smtp_pass:
        if allow_console_otp:
            print(f"[BharatNavX OTP][DEV] Email: {to_email} OTP: {otp}")
            return 'console'
        raise RuntimeError('Email OTP service is not configured. Please set SMTP_USER and SMTP_PASSWORD.')

    msg = EmailMessage()
    msg['Subject'] = 'BharatNavX Password Reset OTP'
    msg['From'] = smtp_from
    msg['To'] = to_email
    msg.set_content(f'Your OTP to reset your password is: {otp}\nIt expires in 10 minutes.')

    try:
        server = smtplib.SMTP(smtp_host, smtp_port)
        server.starttls()
        server.login(smtp_user, smtp_pass)
        server.send_message(msg)
        server.quit()
        return 'email'
    except smtplib.SMTPAuthenticationError:
        if allow_console_otp:
            print(f"[BharatNavX OTP][DEV] Email: {to_email} OTP: {otp}")
            return 'console'
        raise RuntimeError('Email OTP authentication failed. Use Gmail App Password in SMTP_PASSWORD.')
    except smtplib.SMTPException as e:
        if allow_console_otp:
            print(f"[BharatNavX OTP][DEV] Email: {to_email} OTP: {otp}")
            return 'console'
        raise RuntimeError(f'Email OTP service error: {str(e)}')


def send_platform_email(to_email, subject, body):
    """Send transactional email; falls back to console in local/dev environments."""
    allow_console_email = os.getenv('ALLOW_CONSOLE_EMAIL', '1') == '1'
    smtp_host = os.getenv('SMTP_HOST', 'smtp.gmail.com')
    smtp_port = int(os.getenv('SMTP_PORT', '587'))
    smtp_user = os.getenv('SMTP_USER')
    smtp_pass = os.getenv('SMTP_PASSWORD')
    smtp_from = os.getenv('SMTP_FROM_EMAIL', smtp_user or 'no-reply@bharatnavx.in')

    if not smtp_user or not smtp_pass:
        if allow_console_email:
            print(f"[BharatNavX Mail][DEV] To: {to_email} | Subject: {subject}\n{body}")
            return 'console'
        raise RuntimeError('Email service is not configured. Please set SMTP_USER and SMTP_PASSWORD.')

    msg = EmailMessage()
    msg['Subject'] = subject
    msg['From'] = smtp_from
    msg['To'] = to_email
    msg.set_content(body)

    try:
        server = smtplib.SMTP(smtp_host, smtp_port)
        server.starttls()
        server.login(smtp_user, smtp_pass)
        server.send_message(msg)
        server.quit()
        return 'email'
    except smtplib.SMTPAuthenticationError:
        if allow_console_email:
            print(f"[BharatNavX Mail][DEV] To: {to_email} | Subject: {subject}\n{body}")
            return 'console'
        raise RuntimeError('Email authentication failed. Use Gmail App Password in SMTP_PASSWORD.')
    except smtplib.SMTPException as e:
        if allow_console_email:
            print(f"[BharatNavX Mail][DEV] To: {to_email} | Subject: {subject}\n{body}")
            return 'console'
        raise RuntimeError(f'Email service error: {str(e)}')


def send_signup_welcome_email(full_name, username, to_email):
    subject = 'Welcome to BharatNavX - Your Hyderabad Journey Starts Here'
    body = (
        f"Hi {full_name},\n\n"
        "Welcome to BharatNavX! Thank you for signing up.\n"
        "Your account is now active and ready to use.\n\n"
        f"Username: {username}\n"
        "What you can do now:\n"
        "- Build personalized Hyderabad tour plans\n"
        "- Discover best localities by budget and safety\n"
        "- Use AI assistant for travel and settlement guidance\n\n"
        "We are excited to be part of your journey.\n"
        "Team BharatNavX"
    )
    return send_platform_email(to_email, subject, body)


def send_login_alert_email(full_name, to_email, login_ip, badge_name, streak_days):
    subject = 'BharatNavX Login Alert + Your Explorer Progress'
    body = (
        f"Hi {full_name},\n\n"
        "You have successfully logged in to BharatNavX.\n"
        f"Login IP: {login_ip or 'Unknown'}\n\n"
        "Your unique explorer stats:\n"
        f"- Current Badge: {badge_name}\n"
        f"- Login Streak: {streak_days} day(s)\n\n"
        "If this login was not you, please reset your password immediately.\n\n"
        "Thank you for using BharatNavX!"
    )
    return send_platform_email(to_email, subject, body)


def ensure_user_engagement_table(cursor):
    """Create engagement table used for unique badge/streak features."""
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS user_engagement (
            user_id INT PRIMARY KEY,
            login_count INT NOT NULL DEFAULT 0,
            streak_days INT NOT NULL DEFAULT 0,
            explorer_score INT NOT NULL DEFAULT 0,
            badge_name VARCHAR(60) NOT NULL DEFAULT 'Bronze Navigator',
            last_login_date DATE DEFAULT NULL,
            last_login_at DATETIME DEFAULT NULL,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES users(id)
        ) ENGINE=InnoDB
    """)


def resolve_badge(score):
    if score >= 600:
        return 'Platinum Voyager'
    if score >= 350:
        return 'Gold Pathfinder'
    if score >= 180:
        return 'Silver Explorer'
    return 'Bronze Navigator'


def update_user_engagement(cursor, user_id):
    """Update login streak and badge; returns (badge_name, streak_days, explorer_score)."""
    ensure_user_engagement_table(cursor)
    cursor.execute(
        """
        SELECT login_count, streak_days, explorer_score, last_login_date
        FROM user_engagement
        WHERE user_id=%s
        """,
        (user_id,)
    )
    row = cursor.fetchone()
    today = datetime.now().date()

    if not row:
        login_count = 1
        streak_days = 1
    else:
        login_count = int(row.get('login_count', 0)) + 1
        last_login_date = row.get('last_login_date')
        prev_streak = int(row.get('streak_days', 0))

        if last_login_date == today:
            streak_days = max(1, prev_streak)
        elif last_login_date and (today - last_login_date).days == 1:
            streak_days = prev_streak + 1
        else:
            streak_days = 1

    explorer_score = min(999, (login_count * 10) + (streak_days * 15))
    badge_name = resolve_badge(explorer_score)

    cursor.execute(
        """
        INSERT INTO user_engagement
            (user_id, login_count, streak_days, explorer_score, badge_name, last_login_date, last_login_at)
        VALUES (%s, %s, %s, %s, %s, %s, NOW())
        ON DUPLICATE KEY UPDATE
            login_count = VALUES(login_count),
            streak_days = VALUES(streak_days),
            explorer_score = VALUES(explorer_score),
            badge_name = VALUES(badge_name),
            last_login_date = VALUES(last_login_date),
            last_login_at = NOW()
        """,
        (user_id, login_count, streak_days, explorer_score, badge_name, today)
    )
    return badge_name, streak_days, explorer_score


def get_request_ip(req):
    forwarded = req.headers.get('X-Forwarded-For', '')
    if forwarded:
        return forwarded.split(',')[0].strip()
    return req.headers.get('X-Real-IP') or req.remote_addr or 'Unknown'


def ensure_totp_columns(cursor):
    """Ensure users table supports authenticator app 2FA."""
    if not table_has_column(cursor, 'users', 'totp_secret'):
        cursor.execute("ALTER TABLE users ADD COLUMN totp_secret VARCHAR(64) DEFAULT NULL")
    if not table_has_column(cursor, 'users', 'totp_enabled'):
        cursor.execute("ALTER TABLE users ADD COLUMN totp_enabled TINYINT(1) DEFAULT 0")


def clear_pending_2fa_session():
    session.pop('pending_2fa_user_id', None)
    session.pop('pending_2fa_identifier', None)
    session.pop('pending_2fa_expires_at', None)


def is_2fa_pending_valid() -> bool:
    pending_user_id = session.get('pending_2fa_user_id')
    pending_expires = session.get('pending_2fa_expires_at')
    if not pending_user_id or not pending_expires:
        return False
    try:
        return datetime.now() <= datetime.fromisoformat(pending_expires)
    except ValueError:
        return False


def build_totp_qr_url(email: str, secret: str) -> str:
    label = email or 'user@bharatnavx'
    uri = pyotp.TOTP(secret).provisioning_uri(name=label, issuer_name='BharatNavX')
    return f"https://quickchart.io/qr?text={quote(uri, safe='')}&size=260"


def complete_login_session(db, cursor, user):
    """Finalize login session with engagement and optional mail notification."""
    badge_name = 'Bronze Navigator'
    streak_days = 1

    try:
        badge_name, streak_days, _ = update_user_engagement(cursor, user['id'])
        db.commit()
    except Exception as eng_err:
        db.rollback()
        print(f"[BharatNavX] Engagement tracking skipped: {eng_err}")

    session['user_id'] = user['id']
    session['username'] = user['username']
    session['full_name'] = user['full_name']
    session['email'] = user['email']
    session['is_admin'] = user.get('is_admin', False)
    session['badge_name'] = badge_name
    session['login_streak'] = streak_days
    session['twofa_enabled'] = bool(user.get('totp_enabled'))

    smtp_user = os.getenv('SMTP_USER', '').strip()
    smtp_pass = os.getenv('SMTP_PASSWORD', '').strip()
    allow_console_email = os.getenv('ALLOW_CONSOLE_EMAIL', '1') == '1'

    if user.get('email') and (smtp_user and smtp_pass or allow_console_email):
        try:
            send_login_alert_email(
                user.get('full_name') or user.get('username') or 'Traveller',
                user['email'],
                get_request_ip(request),
                badge_name,
                streak_days
            )
        except Exception as mail_err:
            print(f"[BharatNavX] Login email alert failed: {mail_err}")
    clear_pending_2fa_session()


def send_otp_sms(phone, otp):
    """Send OTP via Twilio if configured."""
    account_sid = os.getenv('TWILIO_ACCOUNT_SID')
    auth_token = os.getenv('TWILIO_AUTH_TOKEN')
    from_number = os.getenv('TWILIO_FROM_NUMBER')
    if not account_sid or not auth_token or not from_number:
        raise RuntimeError('SMS gateway is not configured. Set Twilio environment variables.')

    payload = {
        'To': f'+{normalize_phone(phone)}',
        'From': from_number,
        'Body': f'BharatNavX OTP for password reset: {otp}. Valid for 10 minutes.'
    }

    import urllib.request
    import urllib.parse
    import base64

    data = urllib.parse.urlencode(payload).encode('utf-8')
    req = urllib.request.Request(
        f'https://api.twilio.com/2010-04-01/Accounts/{account_sid}/Messages.json',
        data=data,
        method='POST'
    )
    token = base64.b64encode(f'{account_sid}:{auth_token}'.encode('utf-8')).decode('ascii')
    req.add_header('Authorization', f'Basic {token}')
    req.add_header('Content-Type', 'application/x-www-form-urlencoded')
    with urllib.request.urlopen(req, timeout=12) as resp:
        if resp.status < 200 or resp.status >= 300:
            raise RuntimeError('Failed to send SMS OTP.')


def find_user_by_identifier(cursor, identifier):
    """Find user by email or phone (if phone column exists)."""
    ident = (identifier or '').strip()
    if not ident:
        return None, None

    if '@' in ident:
        email = ident.lower()
        cursor.execute("SELECT id, email, username FROM users WHERE email=%s", (email,))
        return cursor.fetchone(), 'email'

    if is_valid_phone(ident):
        if not users_table_has_phone(cursor):
            return None, 'phone_not_supported'
        variants = format_phone_variants(ident)
        if not variants:
            return None, None
        placeholders = ','.join(['%s'] * len(variants))
        cursor.execute(
            f"SELECT id, email, username, phone FROM users WHERE phone IN ({placeholders})",
            tuple(variants)
        )
        return cursor.fetchone(), 'phone'

    return None, None

# ── LOGIN ─────────────────────────────────────────────────────
@auth.route('/login', methods=['GET', 'POST'])
def login():
    if is_logged_in():
        return redirect(url_for('home'))

    error = None
    page = request.args.get('page', 'login')
    secure_signin = request.args.get('secure') == '1'
    message = request.args.get('message') if page in ('forgot', 'reset', '2fa_verify', 'signup') else None

    if request.method == 'POST':
        identifier = request.form.get('identifier', '').strip()
        lookup_identifier = identifier.lower() if '@' in identifier else identifier
        password   = request.form.get('password', '').strip()
        login_bucket = f"login:{get_request_ip(request)}:{lookup_identifier.lower()}"

        if is_rate_limited(login_bucket):
            error = 'Too many login attempts. Please wait a few minutes and try again.'
            return render_template('auth/login.html', error=error, message=message, page=page, secure_signin=secure_signin)

        if not identifier or not password:
            error = 'Please fill in all fields.'
        else:
            try:
                db = get_auth_db()
                cursor = db.cursor(dictionary=True)
                ensure_totp_columns(cursor)
                db.commit()
                cursor.execute(
                    "SELECT * FROM users WHERE email=%s OR username=%s",
                    (lookup_identifier, lookup_identifier)
                )
                user = cursor.fetchone()

                if user and verify_password(user['password_hash'], password):
                    clear_rate_attempts(login_bucket)
                    if not user['password_hash'].startswith(('pbkdf2:', 'scrypt:', 'argon2:')):
                        cursor.execute(
                            "UPDATE users SET password_hash=%s WHERE id=%s",
                            (hash_password(password), user['id'])
                        )
                        db.commit()
                    if user.get('totp_enabled') and user.get('totp_secret'):
                        session['pending_2fa_user_id'] = user['id']
                        session['pending_2fa_identifier'] = lookup_identifier
                        session['pending_2fa_expires_at'] = (datetime.now() + timedelta(minutes=10)).isoformat()
                        cursor.close()
                        db.close()
                        return redirect(url_for('auth.two_factor_verify'))

                    complete_login_session(db, cursor, user)

                    # Redirect based on role
                    if session.get('is_admin'):
                        cursor.close()
                        db.close()
                        return redirect(url_for('admin_dashboard'))
                    else:
                        cursor.close()
                        db.close()
                        return redirect(url_for('home'))
                else:
                    add_rate_attempt(login_bucket)
                    cursor.close()
                    db.close()
                    error = 'Invalid username/email or password.'
            except Exception as e:
                try:
                    cursor.close()
                    db.close()
                except Exception:
                    pass
                error = f'Database error: {str(e)}'

    return render_template('auth/login.html', error=error, message=message, page=page, secure_signin=secure_signin)


@auth.route('/secure-signin')
def secure_signin():
    return redirect(url_for('auth.login'))


@auth.route('/2fa/verify', methods=['GET', 'POST'])
def two_factor_verify():
    if not is_2fa_pending_valid():
        clear_pending_2fa_session()
        return redirect(url_for('auth.login', message='2FA session expired. Please login again.'))

    error = None
    pending_user_id = session.get('pending_2fa_user_id')
    twofa_bucket = f"2fa:{get_request_ip(request)}:{pending_user_id}"

    if request.method == 'POST' and is_rate_limited(twofa_bucket, limit=6, window_seconds=900):
        return render_template('auth/login.html', error='Too many 2FA attempts. Please wait and try again.', page='2fa_verify')

    if request.method == 'POST':
        code = re.sub(r'\D', '', request.form.get('totp_code', '').strip())
        if len(code) != 6:
            error = 'Enter a valid 6-digit authenticator code.'
        else:
            try:
                db = get_auth_db()
                cursor = db.cursor(dictionary=True)
                ensure_totp_columns(cursor)
                db.commit()
                cursor.execute(
                    "SELECT id, username, full_name, email, is_admin, totp_secret, totp_enabled FROM users WHERE id=%s",
                    (pending_user_id,)
                )
                user = cursor.fetchone()

                if not user or not user.get('totp_enabled') or not user.get('totp_secret'):
                    clear_pending_2fa_session()
                    cursor.close()
                    db.close()
                    return redirect(url_for('auth.login', message='2FA is not active for this account. Please login again.'))

                if pyotp.TOTP(user['totp_secret']).verify(code, valid_window=1):
                    clear_rate_attempts(twofa_bucket)
                    complete_login_session(db, cursor, user)
                    cursor.close()
                    db.close()
                    if session.get('is_admin'):
                        return redirect(url_for('admin_dashboard'))
                    return redirect(url_for('home'))

                error = 'Invalid authenticator code. Please try again.'
                add_rate_attempt(twofa_bucket)
                cursor.close()
                db.close()
            except Exception as e:
                error = f'2FA verification failed: {str(e)}'

    return render_template('auth/login.html', error=error, page='2fa_verify')


@auth.route('/2fa/setup', methods=['GET', 'POST'])
@login_required
def two_factor_setup():
    error = None
    message = None
    user_id = session.get('user_id')
    if session.pop('post_signup_2fa', False):
        message = 'Your account is ready. Scan the QR code below to finish setting up authenticator 2FA.'

    try:
        db = get_auth_db()
        cursor = db.cursor(dictionary=True)
        ensure_totp_columns(cursor)
        db.commit()

        cursor.execute(
            "SELECT id, email, totp_secret, totp_enabled FROM users WHERE id=%s",
            (user_id,)
        )
        user = cursor.fetchone()
        if not user:
            cursor.close()
            db.close()
            session.clear()
            return redirect(url_for('auth.login', message='Please login again.'))

        secret = user.get('totp_secret')
        if not secret:
            secret = pyotp.random_base32()
            cursor.execute("UPDATE users SET totp_secret=%s, totp_enabled=0 WHERE id=%s", (secret, user_id))
            db.commit()

        if request.method == 'POST':
            action = request.form.get('action', 'enable')
            if action == 'disable':
                cursor.execute("UPDATE users SET totp_enabled=0 WHERE id=%s", (user_id,))
                db.commit()
                session['twofa_enabled'] = False
                message = 'Authenticator 2FA disabled for your account.'
            else:
                code = re.sub(r'\D', '', request.form.get('totp_code', '').strip())
                if len(code) != 6:
                    error = 'Enter a valid 6-digit authenticator code.'
                else:
                    if pyotp.TOTP(secret).verify(code, valid_window=1):
                        cursor.execute("UPDATE users SET totp_enabled=1 WHERE id=%s", (user_id,))
                        db.commit()
                        session['twofa_enabled'] = True
                        message = 'Authenticator 2FA enabled successfully.'
                    else:
                        error = 'Invalid code. Scan QR and try again.'

        cursor.execute(
            "SELECT email, totp_secret, totp_enabled FROM users WHERE id=%s",
            (user_id,)
        )
        updated = cursor.fetchone()
        qr_url = build_totp_qr_url(updated.get('email'), updated.get('totp_secret'))

        cursor.close()
        db.close()
        return render_template(
            'auth/two_factor_setup.html',
            error=error,
            message=message,
            is_enabled=bool(updated.get('totp_enabled')),
            totp_secret=updated.get('totp_secret'),
            qr_url=qr_url
        )
    except Exception as e:
        return render_template('auth/two_factor_setup.html', error=f'2FA setup failed: {str(e)}', message=None,
                               is_enabled=False, totp_secret='', qr_url='')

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
        phone     = request.form.get('phone', '').strip()
        password  = request.form.get('password', '').strip()
        confirm   = request.form.get('confirm_password', '').strip()
        enable_2fa = request.form.get('enable_2fa') == 'on'

        # --- Step 1: Validate all fields ---
        if not all([full_name, username, email, password, confirm]):
            error = 'Please fill in all fields.'
        
        # --- Step 2: Password checks ---
        elif len(password) < 6:
            error = 'Password must be at least 8 characters.'
        elif password != confirm:
            error = 'Passwords do not match.'
        
        # --- Step 3: Email validation ---
        elif not re.match(r'^[^@\s]+@[^@\s]+\.[^@\s]+$', email):
            error = 'Invalid Email.'
        elif not password_meets_policy(password):
            error = 'Password must include at least one letter and one number.'
        elif phone and not is_valid_phone(phone):
            error = 'Phone number must contain 10 to 15 digits.'
        
        else:
            try:
                db = get_auth_db()
                cursor = db.cursor(dictionary=True)
                has_phone = users_table_has_phone(cursor)

                if has_phone and phone:
                    variants = format_phone_variants(phone)
                    placeholders = ','.join(['%s'] * len(variants))
                    cursor.execute(
                        f"SELECT id FROM users WHERE email=%s OR username=%s OR phone IN ({placeholders})",
                        (email, username, *variants)
                    )
                else:
                    cursor.execute(
                        "SELECT id FROM users WHERE email=%s OR username=%s",
                        (email, username)
                    )

                if cursor.fetchone():
                    error = 'Email, username, or phone already registered.'
                else:
                    new_user_id = None
                    if has_phone:
                        cursor.execute(
                            "INSERT INTO users (full_name, username, email, phone, password_hash) VALUES (%s, %s, %s, %s, %s)",
                            (full_name, username, email, (f'+{normalize_phone(phone)}' if phone else None), hash_password(password))
                        )
                    else:
                        cursor.execute(
                            "INSERT INTO users (full_name, username, email, password_hash) VALUES (%s, %s, %s, %s)",
                            (full_name, username, email, hash_password(password))
                        )
                    new_user_id = cursor.lastrowid

                    # Create engagement baseline for unique gamified experience.
                    ensure_user_engagement_table(cursor)
                    cursor.execute(
                        """
                        INSERT INTO user_engagement
                            (user_id, login_count, streak_days, explorer_score, badge_name, last_login_date, last_login_at)
                        VALUES (%s, 0, 0, 0, 'Bronze Navigator', NULL, NULL)
                        ON DUPLICATE KEY UPDATE user_id = user_id
                        """,
                        (new_user_id,)
                    )

                    db.commit()
                    cursor.close()
                    db.close()

                    signup_mail_status = 'failed'
                    try:
                        signup_mail_status = send_signup_welcome_email(full_name, username, email)
                    except Exception as mail_err:
                        print(f"[BharatNavX] Signup welcome email failed: {mail_err}")

                    signup_msg = "Account created! Please login."
                    if signup_mail_status == 'email':
                        signup_msg += " Welcome email sent to your inbox."
                    elif signup_mail_status == 'console':
                        signup_msg += " Email is in DEV mode (check terminal / configure SMTP)."
                    else:
                        signup_msg += " Welcome email failed (check SMTP settings)."

                    if enable_2fa:
                        session['user_id'] = new_user_id
                        session['username'] = username
                        session['full_name'] = full_name
                        session['email'] = email
                        session['is_admin'] = False
                        session['badge_name'] = 'Bronze Navigator'
                        session['login_streak'] = 1
                        session['login_mail_status'] = 'not_configured'
                        session['twofa_enabled'] = False
                        session['post_signup_2fa'] = True
                        return redirect(url_for('auth.two_factor_setup'))

                    return redirect(url_for('auth.login', message=signup_msg))
                cursor.close()
                db.close()
            except Exception as e:
                error = f'Database error: {str(e)}'

    return render_template('auth/login.html', error=error, page='signup')

# ── FORGOT PASSWORD ───────────────────────────────────────────
@auth.route('/forgot-password', methods=['GET', 'POST'])
def forgot_password():
    message, error = None, None
    dev_reset_link = None
    identifier = request.args.get('identifier', '').strip()
    if request.method == 'POST':
        identifier = request.form.get('identifier', '').strip()
        if not identifier:
            return render_template('auth/login.html', error='Please enter your email or phone number.', page='forgot', identifier=identifier)

        try:
            db = get_auth_db()
            cursor = db.cursor(dictionary=True)
            user, method = find_user_by_identifier(cursor, identifier)
            if method == 'phone_not_supported':
                error = 'Phone reset is not enabled yet for your account table. Please use email.'
                cursor.close()
                db.close()
                return render_template('auth/login.html', error=error, page='forgot', identifier=identifier)

            if user:
                reset_token = secrets.token_urlsafe(32)
                ensure_password_reset_token_table(cursor)
                cursor.execute(
                    """
                    INSERT INTO password_reset_tokens (user_id, token_hash, expires_at, used)
                    VALUES (%s, %s, %s, FALSE)
                    """,
                    (user['id'], hash_reset_token(reset_token), datetime.now() + timedelta(minutes=30))
                )
                db.commit()

                reset_link = url_for('auth.reset_password', token=reset_token, _external=True)
                try:
                    send_platform_email(
                        user['email'],
                        'Reset your BharatNavX password',
                        f"Hi {user.get('username') or 'Traveller'},\n\n"
                        f"Use this one-time link to reset your BharatNavX password:\n{reset_link}\n\n"
                        "This link expires in 30 minutes. If you did not request this, you can ignore this email."
                    )
                    message = 'If an account exists, a password reset link has been sent to the registered email.'
                except Exception as mail_err:
                    # Keep a development fallback so local builds still remain usable.
                    session['pwd_reset_user_id'] = user['id']
                    session['pwd_reset_identifier'] = identifier
                    session['pwd_reset_expires_at'] = (datetime.now() + timedelta(minutes=15)).isoformat()
                    dev_reset_link = reset_link
                    print(f"[BharatNavX] Password reset email failed, fallback to session flow: {mail_err}")
                cursor.close()
                db.close()
            else:
                error = 'No account found with that email/phone.'
            cursor.close()
            db.close()
        except mysql.connector.Error as e:
            error = f'Database error: {str(e)}'
        except RuntimeError as e:
            error = str(e)
        except Exception:
            error = 'Could not generate reset link right now. Please try again later.'

    return render_template(
        'auth/login.html',
        error=error,
        message=message,
        identifier=identifier,
        page='forgot',
        dev_reset_link=dev_reset_link
    )

# ── RESET PASSWORD ────────────────────────────────────────────
@auth.route('/reset-password', methods=['GET', 'POST'])
def reset_password():
    error, message = None, None
    token = request.args.get('token', '').strip()

    reset_user_id = session.get('pwd_reset_user_id')
    reset_expires_at = session.get('pwd_reset_expires_at')
    simple_mode_valid = False
    if reset_user_id and reset_expires_at:
        try:
            simple_mode_valid = datetime.now() <= datetime.fromisoformat(reset_expires_at)
        except ValueError:
            simple_mode_valid = False

    if request.method == 'POST':
        token = request.form.get('token', '').strip()
        pwd = request.form.get('password', '').strip()
        conf = request.form.get('confirm_password', '').strip()

        if pwd != conf or len(pwd) < 6:
            error = 'Passwords mismatch or too short.'
            return render_template('auth/login.html', error=error, page='reset', token=token)

        try:
            db = get_auth_db()
            cursor = db.cursor(dictionary=True)

            if token:
                ensure_password_reset_token_table(cursor)
                db.commit()

                cursor.execute(
                    """
                    SELECT id, user_id
                    FROM password_reset_tokens
                    WHERE token_hash=%s AND used=FALSE AND expires_at > NOW()
                    """,
                    (hash_reset_token(token),)
                )
                token_row = cursor.fetchone()
                if not token_row:
                    error = 'Reset link is invalid or expired. Please request a new one.'
                else:
                    cursor.execute(
                        "UPDATE users SET password_hash=%s WHERE id=%s",
                        (hash_password(pwd), token_row['user_id'])
                    )
                    cursor.execute(
                        "UPDATE password_reset_tokens SET used=TRUE WHERE id=%s",
                        (token_row['id'],)
                    )
                    db.commit()
                    message = 'Password updated! Login now.'
            elif simple_mode_valid and reset_user_id:
                cursor.execute(
                    "UPDATE users SET password_hash=%s WHERE id=%s",
                    (hash_password(pwd), reset_user_id)
                )
                db.commit()
                session.pop('pwd_reset_user_id', None)
                session.pop('pwd_reset_identifier', None)
                session.pop('pwd_reset_expires_at', None)
                message = 'Password updated! Login now.'
            else:
                error = 'Reset session expired. Please request forgot password again.'
            cursor.close()
            db.close()
        except mysql.connector.Error as e:
            error = f'Database error: {str(e)}'
        except RuntimeError as e:
            error = str(e)
        except Exception:
            error = 'Password reset is temporarily unavailable. Please try again later.'

    if not token and not simple_mode_valid and not message:
        error = error or 'Reset session expired. Please request forgot password again.'

    return render_template('auth/login.html', error=error, message=message, page='reset', token=token)

# ── LOGOUT ────────────────────────────────────────────────────
@auth.route('/logout', methods=['POST'])
def logout():
    session.clear()
    return redirect(url_for('home'))
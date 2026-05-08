# BharatNavX - Documentation Snippets to Keep

This file contains only the code and snippets that should be documented for a large codebase.

If your project has thousands of lines, do not paste full source files into docs. Keep only the sections below.

## 1) Keep Only These Code Blocks in Documentation

1. Environment variable template
2. Install and run commands
3. Database bootstrap command
4. Route summary table (no full controller code)
5. API request/response examples
6. One auth flow example (login + 2FA)
7. One deployment command block
8. One troubleshooting command block

## 2) Environment Template (Keep)

```env
DB_PASSWORD=your_db_password
SECRET_KEY=your_random_secret
SESSION_COOKIE_SECURE=1
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your_email
SMTP_PASSWORD=your_app_password
SMTP_FROM_EMAIL=your_email
ALLOW_CONSOLE_OTP=0
ALLOW_CONSOLE_EMAIL=0
FLASK_DEBUG=0
```

## 3) Setup and Run Commands (Keep)

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
mysql -u root -p < schema.sql
python app.py
```

## 4) Data Sync Commands (Keep)

```powershell
python sync_localities_csv_to_db.py
python setup_comprehensive_hyderabad_data.py
python expand_hyderabad_osm_data.py
python expand_hyderabad_experiences.py
python build_hyderabad_full_data.py --export-sql exports/hyderabad_full_dump.sql --export-json exports/hyderabad_snapshot.json
```

On Windows, you can also run [START_FULL_DATA.bat](START_FULL_DATA.bat) for a one-click full build and export.

## 5) Minimal Route Documentation Format (Keep)

```text
GET  /home                  -> user home
GET  /tour                  -> planner form
POST /tour/plan             -> itinerary result
GET  /locality              -> locality finder
GET  /auth/login            -> login page
POST /auth/login            -> login submit
GET  /auth/2fa/setup        -> enable/disable 2FA
POST /auth/2fa/verify       -> verify TOTP code
```

## 6) API Example Format (Keep)

Request:

```http
POST /api/chatbot
Content-Type: application/json

{
  "message": "Best places in Hyderabad for first day"
}
```

Response:

```json
{
  "reply": "Here are top recommendations...",
  "places": []
}
```

## 7) Authentication Flow Snippet (Keep)

```text
1) User submits username/email + password
2) Server validates hash
3) If 2FA enabled -> redirect to /auth/2fa/verify
4) Verify 6-digit TOTP
5) Create session and redirect to /home or admin dashboard
```

## 8) Production Run Snippet (Keep)

```bash
gunicorn -w 4 -b 0.0.0.0:5001 app:app
```

## 8) Production Checklist (Keep)

- Set `SECRET_KEY` to a long random value.
- Use `SESSION_COOKIE_SECURE=1` behind HTTPS.
- Keep `FLASK_DEBUG=0` in production.
- Load the database and SMTP credentials from environment variables.
- Verify the `bharatnavx_auth` and `hyderabad_tourism` databases are reachable before startup.

## 9) Troubleshooting Snippets (Keep)

```powershell
# Check markdown docs in repo
rg --files -g "*.md"

# Reinstall dependencies
pip install -r requirements.txt

# Re-sync locality data
python sync_localities_csv_to_db.py
```

## 10) What NOT to Keep in Docs

- Full app.py or auth.py source
- Huge SQL insert blocks
- Thousands of lines of CSV content
- Real passwords, keys, tokens, private emails
- Internal debug logs

## 11) Rule for Large Projects

Use this rule:

- Document interfaces, not implementations.
- Keep code samples less than 20 to 40 lines each.
- Link to file paths instead of copying full code.

Good reference links in this repo:

- [app.py](app.py)
- [auth.py](auth.py)
- [schema.sql](schema.sql)
- [requirements.txt](requirements.txt)
- [sync_localities_csv_to_db.py](sync_localities_csv_to_db.py)

This is the only style you need for documentation when code is very large.

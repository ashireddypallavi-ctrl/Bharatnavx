# 🧪 BharatNavX - Testing & Verification Guide

## ✅ PRE-FLIGHT CHECKS

### Database Setup ✓
- [x] `hyderabad_tourism` database exists with places data
- [x] `bharatnavx_auth` database exists with users table
- [x] `.env` file configured with `DB_PASSWORD=Keerthipriya@789`
- [x] `schema.sql` includes both database schemas

### Application Setup ✓
- [x] All Flask routes registered properly
- [x] Static files (CSS, JS) in place
- [x] Templates structure correct
- [x] App runs on http://localhost:5001

---

## 🚀 START THE APPLICATION

```powershell
cd "c:\Users\Keerthipriya\OneDrive\Desktop\BharatNavX"
python app.py
```

Expected output:
```
* Serving Flask app 'app'
* Debug mode: on
* Running on http://127.0.0.1:5001
* Running on http://192.168.1.3:5001
Press CTRL+C to quit
```

---

## 🎯 TEST SCENARIO 1: Fresh User Flow

### Step 1: Visit Homepage
```
1. Open browser: http://localhost:5001
2. Expected: Redirects to http://localhost:5001/login
3. Splash screen appears (5 second animation)
   - Shows 🕌 emblem
   - Shows "BharatNavX" brand name
   - Progress bar animates
   - "Skip →" button visible
```

### Step 2: Wait for Splash to Close
```
1. After 5 seconds, splash auto-closes
2. Login form should appear below splash
   - Has two tabs: "Login" | "Sign Up"
   - Login form shows: Email/Username + Password
   - "Sign Up" form shows: Name + Email + Username + Password
```

### Step 3: Sign Up New User
```
1. Click "Sign Up" tab
2. Fill in:
   - Full Name: "Test User"
   - Email: "test@example.com"
   - Username: "testuser"
   - Password: "Test@123" (min 6 chars)
   - Confirm Password: "Test@123"
3. Click "Create Account"
4. Expected: Login succeeds → Redirects to home page
```

### Step 4: Verify Homepage After Login
```
1. Header shows: "BharatNavX" navbar with links
2. Shows user greeting: "Welcome, Test User"
3. Featured places section displays places from DB
4. Sections visible:
   - "Plan Trip" button
   - "Find Locality" button
   - Footer with quick links
5. Logout link available
```

---

## 🎯 TEST SCENARIO 2: Returning User Flow

### Step 1: Login
```
1. Visit http://localhost:5001
2. Splash screen appears and closes
3. Login form visible with "Login" tab active
4. Enter credentials:
   - Username/Email: "testuser"
   - Password: "Test@123"
5. Click "Login"
6. Expected: Success → Home page loads
```

### Step 2: Navigate App
```
1. Click "Plan Trip" → Trip planner page loads
2. Click "Find Locality" → Locality search page loads
3. Click on place card → Place details show
4. Search in navbar → Results appear
```

### Step 3: Logout
```
1. Click logout link
2. Expected: Session clears → Redirects to login page
3. Visit home: Redirects to login again (not cached)
```

---

## 🎯 TEST SCENARIO 3: Edge Cases

### Test 3A: Splash Skip Button
```
1. Load login page
2. Immediately click "Skip →" button  
3. Splash closes immediately (not 5 sec)
4. Login form appears
```

### Test 3B: Invalid Login
```
1. Try login with wrong password
2. Expected: Error message "Invalid username/email or password"
3. User stays on login page
```

### Test 3B: Duplicate Signup
```
1. Try signing up with existing email
2. Expected: Error message "Email or username already registered"
3. Form stays open, can retry
```

### Test 3D: Direct URL Access Without Login
```
1. Try: http://localhost:5001/home (without login)
2. Expected: Redirects to /login
3. Try: http://localhost:5001/tour  
4. Expected: Redirects to /login
```

---

## 📊 EXPECTED DATABASE STATE

After running through tests, check database:

```sql
-- Check users table
USE bharatnavx_auth;
SELECT id, username, email, full_name FROM users;
-- Expected: At least 1 test user record

-- Check featured places loaded
USE hyderabad_tourism;
SELECT COUNT(*) FROM tourist_places WHERE is_must_see = 1;
-- Expected: 6+ featured places

-- Check areas
SELECT COUNT(*) FROM areas;
-- Expected: 25 areas
```

---

## 🔍 DEBUGGING CHECKLIST

If something doesn't work, check:

### Splash Screen Not Appearing?
- [ ] Login page CSS loads (check browser DevTools Styles tab)
- [ ] No JavaScript errors in browser console
- [ ] HTML has `<div id="splash">` element

### Login Form Not Appearing After Splash?
- [ ] Check browser console for JavaScript errors
- [ ] Verify splash is being removed: `document.getElementById('splash')` should be null
- [ ] Check if CSS is hiding the form

### Login Fails?
- [ ] Check Database is running: `mysql -u root -pKeerthipriya@789`
- [ ] Verify auth database exists: `SHOW DATABASES;`
- [ ] Check users table: `USE bharatnavx_auth; SELECT * FROM users;`
- [ ] Check app logs for database errors

### Home Page Not Loading After Login?
- [ ] Check if tourism database has data
- [ ] Verify places table: `SELECT COUNT(*) FROM tourist_places;`
- [ ] Check areas table exists: `SHOW TABLES;`
- [ ] Check app logs for SQL errors

---

## 🛠️ COMMON FIXES

### Fix 1: Database Connection Error
```python
# If you see "Cannot connect to database"
# 1. Start MySQL Server
# 2. Verify credentials in .env
# 3. Run schema.sql to create databases
mysql -u root -pKeerthipriya@789 < schema.sql
```

### Fix 2: Port Already in Use
```powershell
# If port 5001 is in use:
# Kill the process:
netstat -ano | findstr :5001
taskkill /PID <PID> /F

# Or change port in app.py:
# app.run(port=5002, debug=True)
```

### Fix 3: CSS/JS Not Loading
```
# Clear browser cache: Ctrl+Shift+Delete
# Or use browser refresh: Ctrl+Shift+R (Hard Refresh)
```

---

## 📝 VERIFICATION CHECKLIST

Mark these off as you test:

- [ ] App starts on port 5001 without errors
- [ ] Navigate `/` → Redirects to `/login`
- [ ] Login page loads with splash screen
- [ ] Splash closes after 5 seconds or with skip button
- [ ] Login form appears after splash closes
- [ ] Can signup with new user
- [ ] Can login with saved credentials
- [ ] Home page loads with featured places (6 places)
- [ ] Navigation works (Plan Trip, Find Locality)
- [ ] Logout works and clears session
- [ ] Direct access to protected routes redirects to login
- [ ] No JavaScript console errors
- [ ] No database errors in app logs

---

## 🎉 SUCCESS INDICATORS

✅ All of these should be true:
1. User never sees blank page
2. Splash screen provides good UX feedback
3. Login form is immediately accessible
4. Navigation after login is smooth
5. Session management works
6. Logout clears session properly

---

## 📞 TROUBLESHOOTING

If tests fail at any point:

1. **Check Browser Console** (F12 → Console tab):
   - Look for red error messages
   - Check Network tab for failed requests

2. **Check App Logs** (Terminal/PowerShell):
   - Look for stack traces
   - Check for database connection errors
   - Look for 500 Internal Server Error logs

3. **Check Database**:
   ```sql
   USE bharatnavx_auth;
   SELECT * FROM users \G;
   ```

4. **Screenshot Errors** and share them for debugging

---

**Test Date**: [Your Date Here]  
**Tested By**: [Your Name Here]  
**Status**: ⏳ Pending

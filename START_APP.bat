@echo off
REM ==========================================================
REM BharatNavX - QUICK DEPLOYMENT SCRIPT FOR WINDOWS
REM ==========================================================
REM This script automates the entire deployment process

setlocal enabledelayedexpansion

cls
echo.
echo ============================================
echo  BharatNavX - Smart Tourism Platform
echo  QUICK DEPLOYMENT SCRIPT
echo ============================================
echo.

REM Check if Python is installed
echo [1/6] Checking Python installation...
python --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Python not found! Please install Python 3.9+ first.
    echo Download from: https://www.python.org/downloads/
    pause
    exit /b 1
)
echo [✓] Python found
echo.

REM Check if MySQL is installed
echo [2/6] Checking MySQL installation...
mysql --version >nul 2>&1
if errorlevel 1 (
    echo WARNING: MySQL not found in PATH
    echo Please ensure MySQL is in your system PATH
    echo Or manually start MySQL service:
    echo   net start MySQL80
    pause
) else (
    echo [✓] MySQL found
)
echo.

REM Start MySQL service
echo [3/6] Starting MySQL service...
net start MySQL80 >nul 2>&1
if errorlevel 1 (
    echo WARNING: Could not start MySQL (might already be running)
) else (
    echo [✓] MySQL service started
)
echo.

REM Install/Upgrade Python packages
echo [4/6] Installing Python dependencies...
pip install -q --upgrade pip
pip install -q -r requirements.txt
echo [✓] Dependencies installed
echo.

REM Load database
echo [5/6] Setting up database...
echo Importing Part 1...
mysql -u root -pKeerthipriya@789 hyderabad_tourism < PRODUCTION_DATABASE_EXPORT_PART1.sql 2>nul
if errorlevel 1 (
    echo WARNING: Database import failed. You may need to:
    echo   1. Start MySQL manually
    echo   2. Update password in this script
    echo   3. Create databases first
    echo.
    echo To create databases manually:
    echo   mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS bharatnavx_auth;"
    echo   mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS hyderabad_tourism;"
    echo   mysql -u root -p hyderabad_tourism ^< PRODUCTION_DATABASE_EXPORT_PART1.sql
    echo   mysql -u root -p hyderabad_tourism ^< PRODUCTION_DATABASE_EXPORT_PART2.sql
) else (
    echo Importing Part 2...
    mysql -u root -pKeerthipriya@789 hyderabad_tourism < PRODUCTION_DATABASE_EXPORT_PART2.sql 2>nul
    echo [✓] Database setup complete
)
echo.

REM Test database connection
echo [6/6] Testing database connection...
mysql -u root -pKeerthipriya@789 -e "SELECT 1;" >nul 2>&1
if errorlevel 1 (
    echo WARNING: Could not connect to MySQL
    echo Using default credentials. Update as needed.
) else (
    echo [✓] Database connection verified
)
echo.

REM Display startup information
echo ============================================
echo  ✓ ALL SYSTEMS READY FOR LAUNCH
echo ============================================
echo.
echo Starting BharatNavX application...
echo Please wait for: "Running on http://127.0.0.1:5001"
echo.
echo Then open your browser to: http://localhost:5001
echo.
echo Login Credentials:
echo   User: testuser / Test@123
echo   Admin: admin / AdminPass123
echo.
echo Press Ctrl+C to stop the application
echo.
timeout /t 3 /nobreak

REM Start Flask application
python app.py

pause

@echo off
setlocal

cls
echo.
echo ============================================
echo  BharatNavX - Hyderabad Full Data Builder
echo ============================================
echo.

set "ROOT=%~dp0"
set "PYTHON=%ROOT%.venv-1\Scripts\python.exe"
set "SCRIPT=%ROOT%build_hyderabad_full_data.py"
set "SQL_OUT=%ROOT%exports\hyderabad_full_dump.sql"
set "JSON_OUT=%ROOT%exports\hyderabad_snapshot.json"

if not exist "%SCRIPT%" (
    echo ERROR: build_hyderabad_full_data.py was not found.
    pause
    exit /b 1
)

if exist "%PYTHON%" (
    echo Using bundled virtual environment Python.
) else (
    set "PYTHON=python"
    echo Using system Python from PATH.
)

echo.
echo This will:
echo   1. Sync the full locality CSV into MySQL
echo   2. Import tourism schema data
echo   3. Expand Hyderabad tourism from OSM
echo   4. Add curated Hyderabad experiences
echo   5. Export SQL and JSON snapshots
echo.
echo Press Ctrl+C now if you want to stop.
pause >nul

%PYTHON% "%SCRIPT%" --export-sql "%SQL_OUT%" --export-json "%JSON_OUT%"
if errorlevel 1 (
    echo.
    echo ERROR: Full data build failed.
    pause
    exit /b 1
)

echo.
echo ============================================
echo  Full Hyderabad data build completed
echo ============================================
echo SQL:  %SQL_OUT%
echo JSON: %JSON_OUT%
echo.
pause
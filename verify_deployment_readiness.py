#!/usr/bin/env python3
"""
BharatNavX - Pre-Deployment Verification Script
This script verifies all components are ready for production deployment
"""

import os
import sys
import subprocess
import json
from pathlib import Path

class Colors:
    GREEN = '\033[92m'
    RED = '\033[91m'
    YELLOW = '\033[93m'
    BLUE = '\033[94m'
    END = '\033[0m'
    BOLD = '\033[1m'

def print_header(text):
    print(f"\n{Colors.BLUE}{Colors.BOLD}{'='*60}{Colors.END}")
    print(f"{Colors.BLUE}{Colors.BOLD}{text.center(60)}{Colors.END}")
    print(f"{Colors.BLUE}{Colors.BOLD}{'='*60}{Colors.END}\n")

def print_success(text):
    print(f"{Colors.GREEN}✓ {text}{Colors.END}")

def print_error(text):
    print(f"{Colors.RED}✗ {text}{Colors.END}")

def print_warning(text):
    print(f"{Colors.YELLOW}⚠ {text}{Colors.END}")

def check_python_version():
    print("\n[1] Checking Python Version...")
    version = sys.version_info
    if version.major >= 3 and version.minor >= 9:
        print_success(f"Python {version.major}.{version.minor}.{version.micro} (Required: 3.9+)")
        return True
    else:
        print_error(f"Python {version.major}.{version.minor} (Requires 3.9+)")
        return False

def check_required_files():
    print("\n[2] Checking Required Files...")
    required_files = [
        'app.py',
        'auth.py',
        'voice_qa_data.py',
        'requirements.txt',
        'templates/base.html',
        'templates/auth/login.html',
        'templates/admin_base.html',
        'static/css/style.css',
        'static/js/voice-assistant.js',
    ]
    
    all_good = True
    for file in required_files:
        if Path(file).exists():
            print_success(f"Found: {file}")
        else:
            print_error(f"Missing: {file}")
            all_good = False
    
    return all_good

def check_python_packages():
    print("\n[3] Checking Python Packages...")
    try:
        import flask
        print_success("Flask installed")
    except ImportError:
        print_error("Flask not installed")
        return False
    
    try:
        import mysql
        print_success("MySQL connector installed")
    except ImportError:
        print_warning("MySQL connector not installed (will install from requirements.txt)")
    
    return True

def check_requirements_file():
    print("\n[4] Checking requirements.txt...")
    if Path('requirements.txt').exists():
        with open('requirements.txt', 'r') as f:
            packages = [line.strip() for line in f if line.strip() and not line.startswith('#')]
        print_success(f"requirements.txt found with {len(packages)} packages")
        print(f"  Packages: {', '.join(packages[:3])}...")
        return True
    else:
        print_error("requirements.txt not found")
        return False

def check_database_config():
    print("\n[5] Checking Database Configuration...")
    
    # Check if .env exists
    if Path('.env').exists():
        with open('.env', 'r') as f:
            env_content = f.read()
            if 'DB_PASSWORD' in env_content:
                print_success(".env file found with database config")
                return True
            else:
                print_warning(".env file missing DB_PASSWORD")
                return False
    else:
        print_warning(".env file not found (will use default credentials)")
        return True

def check_mysql_connection():
    print("\n[6] Checking MySQL Connection...")
    try:
        import mysql.connector
        try:
            conn = mysql.connector.connect(
                host='localhost',
                user='root',
                password='Keerthipriya@789'
            )
            print_success("MySQL connection successful")
            
            # Check databases
            cursor = conn.cursor()
            cursor.execute("SHOW DATABASES")
            databases = [db[0] for db in cursor.fetchall()]
            
            if 'hyderabad_tourism' in databases:
                print_success("Database 'hyderabad_tourism' exists")
            else:
                print_error("Database 'hyderabad_tourism' not found")
                cursor.close()
                conn.close()
                return False
            
            if 'bharatnavx_auth' in databases:
                print_success("Database 'bharatnavx_auth' exists")
            else:
                print_error("Database 'bharatnavx_auth' not found")
                cursor.close()
                conn.close()
                return False
            
            # Check tourist places count
            cursor.execute("SELECT COUNT(*) FROM hyderabad_tourism.tourist_places")
            count = cursor.fetchone()[0]
            if count == 42:
                print_success(f"Tourist places loaded: {count}")
            else:
                print_warning(f"Tourist places: {count} (expected: 42)")
            
            cursor.close()
            conn.close()
            return True
            
        except mysql.connector.Error as err:
            print_error(f"MySQL connection failed: {err}")
            return False
            
    except ImportError:
        print_warning("MySQL connector not available, install via: pip install -r requirements.txt")
        return False

def check_flask_app_syntax():
    print("\n[7] Checking Flask App Syntax...")
    try:
        import py_compile
        py_compile.compile('app.py', doraise=True)
        print_success("app.py has valid Python syntax")
        return True
    except py_compile.PyCompileError as e:
        print_error(f"Syntax error in app.py: {e}")
        return False

def check_templates():
    print("\n[8] Checking HTML Templates...")
    template_files = list(Path('templates').glob('*.html')) + list(Path('templates').glob('*/*.html'))
    if template_files:
        print_success(f"Found {len(template_files)} template files")
        for template in template_files[:3]:
            print(f"  - {template}")
        if len(template_files) > 3:
            print(f"  ... and {len(template_files) - 3} more")
        return True
    else:
        print_error("No template files found")
        return False

def check_static_files():
    print("\n[9] Checking Static Files...")
    static_files = 0
    for ext in ['.css', '.js', '.png', '.jpg', '.gif']:
        files = list(Path('static').glob(f'**/*{ext}'))
        if files:
            static_files += len(files)
            print_success(f"Found {len(files)} {ext} files")
    
    if static_files > 0:
        return True
    else:
        print_error("No static files found")
        return False

def check_voice_assistant():
    print("\n[10] Checking Voice Assistant Components...")
    
    # Check JavaScript file
    if Path('static/js/voice-assistant.js').exists():
        with open('static/js/voice-assistant.js', 'r', encoding='utf-8') as f:
            content = f.read()
            if 'BharatNavXVoiceAssistant' in content:
                print_success("voice-assistant.js contains BharatNavXVoiceAssistant class")
            else:
                print_error("voice-assistant.js missing class definition")
                return False
    else:
        print_error("voice-assistant.js not found")
        return False
    
    # Check Python QA data
    if Path('voice_qa_data.py').exists():
        with open('voice_qa_data.py', 'r', encoding='utf-8') as f:
            content = f.read()
            if 'KNOWLEDGE_BASE' in content and 'def get_answer' in content:
                print_success("voice_qa_data.py contains knowledge base and get_answer function")
            else:
                print_error("voice_qa_data.py missing components")
                return False
    else:
        print_error("voice_qa_data.py not found")
        return False
    
    return True

def check_permissions():
    print("\n[11] Checking File Permissions...")
    critical_files = ['app.py', 'auth.py', 'voice_qa_data.py']
    all_readable = True
    
    for file in critical_files:
        if Path(file).exists() and os.access(file, os.R_OK):
            print_success(f"Can read: {file}")
        else:
            print_error(f"Cannot read: {file}")
            all_readable = False
    
    return all_readable

def check_disk_space():
    print("\n[12] Checking Disk Space...")
    try:
        import shutil
        disk_usage = shutil.disk_usage('.')
        free_gb = disk_usage.free / (1024**3)
        if free_gb > 1:
            print_success(f"Free disk space: {free_gb:.2f} GB")
            return True
        else:
            print_warning(f"Low disk space: {free_gb:.2f} GB (needed: > 1 GB)")
            return False
    except Exception as e:
        print_warning(f"Could not check disk space: {e}")
        return False

def generate_report(results):
    print("\n" + "="*60)
    print("VERIFICATION REPORT".center(60))
    print("="*60 + "\n")
    
    passed = sum(1 for r in results.values() if r)
    total = len(results)
    percentage = (passed / total) * 100
    
    print(f"Status: {passed}/{total} checks passed ({percentage:.0f}%)\n")
    
    for check_name, result in results.items():
        status = f"{Colors.GREEN}✓ PASS{Colors.END}" if result else f"{Colors.RED}✗ FAIL{Colors.END}"
        print(f"{status} - {check_name}")
    
    print(f"\n{'='*60}")
    
    if passed == total:
        print_success("ALL CHECKS PASSED - READY FOR DEPLOYMENT!")
    elif passed >= total * 0.8:
        print_warning(f"Most checks passed ({percentage:.0f}%) - Review issues before deployment")
    else:
        print_error(f"Critical checks failed ({percentage:.0f}%) - Fix issues before deployment")
    
    print(f"{'='*60}\n")
    
    return passed, total

def main():
    print_header("BharatNavX - Pre-Deployment Verification")
    
    print(f"{Colors.BOLD}Checking all components for production readiness...{Colors.END}")
    
    results = {
        "Python Version (3.9+)": check_python_version(),
        "Required Files": check_required_files(),
        "Python Packages": check_python_packages(),
        "Requirements File": check_requirements_file(),
        "Database Configuration": check_database_config(),
        "MySQL Connection": check_mysql_connection(),
        "Flask App Syntax": check_flask_app_syntax(),
        "HTML Templates": check_templates(),
        "Static Files": check_static_files(),
        "Voice Assistant": check_voice_assistant(),
        "File Permissions": check_permissions(),
        "Disk Space": check_disk_space(),
    }
    
    passed, total = generate_report(results)
    
    if passed == total:
        print(f"{Colors.GREEN}{Colors.BOLD}✓ YOUR APP IS READY FOR DEPLOYMENT!{Colors.END}\n")
        print("Next steps:")
        print("  1. Start app: python app.py")
        print("  2. Test all features")
        print("  3. See FINAL_DEPLOYMENT_GUIDE.md for production deployment")
        return 0
    else:
        print(f"{Colors.YELLOW}{Colors.BOLD}⚠ Please fix the {total-passed} failed check(s) before deploying{Colors.END}\n")
        return 1

if __name__ == "__main__":
    sys.exit(main())

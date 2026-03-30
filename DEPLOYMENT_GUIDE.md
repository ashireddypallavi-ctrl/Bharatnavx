# BharatNavX - Production Deployment Checklist

> **Complete guide to deploy BharatNavX as an official government tourism platform**

---

## ✅ Pre-Launch Verification

### 1. Environment Configuration
- [ ] Set `DEBUG = False` in app.py
- [ ] Configure production MySQL credentials in `.env`
- [ ] Generate strong `SECRET_KEY` (32+ characters)
- [ ] Set `FLASK_ENV=production`
- [ ] Enable HTTPS/SSL certificates (Let's Encrypt)

### 2. Database Verification
```bash
# Run schema setup
mysql -u root -p bharatnavx_auth < schema.sql
mysql -u root -p hyderabad_tourism < schema.sql

# Verify data
mysql -u root -p -e "SELECT COUNT(*) FROM hyderabad_tourism.tourist_places;"
# Expected: 100+

mysql -u root -p -e "SELECT COUNT(*) FROM hyderabad_tourism.areas;"
# Expected: 41+
```

### 3. Security Hardening
- [ ] Enable HTTP security headers (Content-Security-Policy, X-Frame-Options)
- [ ] Configure password requirements (minimum 8 characters, mixed case, numbers)
- [ ] Enable rate limiting on login attempts
- [ ] Set up DDoS protection
- [ ] Enable Web Application Firewall (WAF)
- [ ] Configure CORS properly (only trusted domains)

### 4. SEO & Google Integration
- [ ] Submit to Google Search Console
- [ ] Verify site via meta tag or DNS record
- [ ] Submit XML sitemap (`/sitemap.xml`)
- [ ] Request rich results review
- [ ] Enable Search Analytics
- [ ] Check for indexing issues
- [ ] Verify robots.txt accessibility

### 5. Performance Optimization
```bash
# Test with
curl -I https://bharatnavx.in

# Verify response headers:
# - Cache-Control: public, max-age=3600
# - X-Content-Type-Options: nosniff
# - X-Frame-Options: SAMEORIGIN
```

### 6. SSL Certificate Setup
```bash
# Generate Let's Encrypt certificate
sudo certbot certonly --webroot -w /var/www/bharatnavx -d bharatnavx.in -d www.bharatnavx.in

# Auto-renew
sudo certbot renew --dry-run
```

---

## 🚀 Server Deployment (Linux/Ubuntu)

### Install Dependencies
```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Python, PostgreSQL/MySQL
sudo apt install python3 python3-pip python3-venv -y
sudo apt install mysql-server -y
sudo apt install nginx -y
```

### Deploy Application
```bash
# Create app directory
sudo mkdir -p /var/www/bharatnavx
cd /var/www/bharatnavx

# Clone repository
sudo git clone https://github.com/smartcity/bharatnavx.git .

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Run migrations
python setup_comprehensive_hyderabad_data.py
```

### Configure Gunicorn
```bash
# Create gunicorn service
sudo nano /etc/systemd/system/bharatnavx.service
```

```ini
[Unit]
Description=BharatNavX Smart Tourism Platform
After=network.target

[Service]
User=www-data
WorkingDirectory=/var/www/bharatnavx
Environment="PATH=/var/www/bharatnavx/venv/bin"
ExecStart=/var/www/bharatnavx/venv/bin/gunicorn \
    --workers 4 \
    --worker-class sync \
    --bind unix:/var/www/bharatnavx/bharatnavx.sock \
    --access-logfile /var/log/bharatnavx/access.log \
    --error-logfile /var/log/bharatnavx/error.log \
    app:app

[Install]
WantedBy=multi-user.target
```

```bash
# Start service
sudo systemctl enable bharatnavx
sudo systemctl start bharatnavx
sudo systemctl status bharatnavx
```

### Configure Nginx Reverse Proxy
```bash
sudo nano /etc/nginx/sites-available/bharatnavx
```

```nginx
upstream bharatnavx_app {
    server unix:/var/www/bharatnavx/bharatnavx.sock fail_timeout=0;
}

server {
    listen 80;
    server_name bharatnavx.in www.bharatnavx.in;
    
    # Redirect to HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name bharatnavx.in www.bharatnavx.in;
    
    # SSL Configuration
    ssl_certificate /etc/letsencrypt/live/bharatnavx.in/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/bharatnavx.in/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    
    # Security Headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains; preload" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    add_header Permissions-Policy "geolocation=(), microphone=(), camera=()" always;
    
    # Gzip Compression
    gzip on;
    gzip_types text/plain text/css text/javascript application/json;
    gzip_min_length 1000;
    
    # Client body size limit
    client_max_body_size 5M;
    
    # Root directory
    root /var/www/bharatnavx;
    
    # Proxy to Gunicorn
    location / {
        proxy_pass http://bharatnavx_app;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;
    }
    
    # Static files
    location /static {
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
    
    # Robots and sitemap
    location /robots.txt {
        alias /var/www/bharatnavx/static/robots.txt;
    }
    
    location /sitemap.xml {
        alias /var/www/bharatnavx/static/sitemap.xml;
    }
}
```

```bash
# Enable site
sudo ln -s /etc/nginx/sites-available/bharatnavx /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

---

## 📊 Monitoring & Analytics

### Google Analytics Setup
1. Create Google Analytics account
2. Add property for bharatnavx.in
3. Add tracking code to `base.html`
4. Configure goals and conversions
5. Set up alerts for anomalies

### Application Monitoring
```bash
# Monitor logs
tail -f /var/log/bharatnavx/error.log
tail -f /var/log/bharatnavx/access.log

# Monitor database
mysqladmin ping -u root -p
mysql -u root -p -e "SHOW STATUS;"
```

### Uptime Monitoring
- Set up UptimeRobot (https://uptimerobot.com)
- Configure alerts for downtime
- Monitor response times

---

## 🔍 Google Search Console Actions

### 1. Add Property
```
https://search.google.com/search-console
→ New Property
→ Register Domain: bharatnavx.in
```

### 2. Verify Ownership
Option 1: Meta Tag
```html
<meta name="google-site-verification" content="VERIFICATION_CODE">
```

Option 2: DNS Record
```
Host: @
Type: TXT
Value: google-site-verification=VERIFICATION_CODE
```

### 3. Submit Sitemap
```
Sitemaps → New Sitemap
Submit: https://bharatnavx.in/sitemap.xml
```

### 4. Request Indexing
```
URL Inspection → Request Indexing
Enter: https://bharatnavx.in/home
```

### 5. Monitor Search Results
```
Performance
- Clicks
- Impressions
- Click-through rate (CTR)
- Average position
```

---

## 🧪 Testing Checklist

### Functionality Testing
- [ ] User registration works
- [ ] Login authentication works
- [ ] Trip planning generates day-by-day itinerary
- [ ] Voice assistant responds to commands
- [ ] Search filters work correctly
- [ ] Locality finder displays all 41 areas
- [ ] All 100+ places load without errors

### Performance Testing
```bash
# Test load time
curl -w "@curl-format.txt" -o /dev/null -s https://bharatnavx.in/home

# Test with Apache Bench
ab -n 1000 -c 10 https://bharatnavx.in/

# Test with wrk
wrk -t4 -c100 -d30s https://bharatnavx.in/
```

### Security Testing
- [ ] SQL injection prevention (test with ' OR '1'='1)
- [ ] XSS prevention (test with <script>alert('xss')</script>)
- [ ] CSRF token validation
- [ ] Password strength enforcement
- [ ] Permission validation for admin routes

### SEO Testing
```bash
# Check robots.txt
curl https://bharatnavx.in/robots.txt

# Check sitemap
curl https://bharatnavx.in/sitemap.xml

# Validate schema.org markup
# https://validator.schema.org
```

### Mobile Testing
- [ ] Responsive on iPhone SE (375px)
- [ ] Responsive on iPad (768px)
- [ ] Responsive on Desktop (1920px)
- [ ] Touch interactions work smoothly
- [ ] Voice assistant works on mobile browser

---

## 🚨 Post-Launch Monitoring

### Daily Checks
- [ ] Website is accessible (uptime monitoring)
- [ ] No new error logs
- [ ] Database backup completed
- [ ] SSL certificate is valid

### Weekly Checks
- [ ] Review Google Analytics
- [ ] Check Search Console for errors
- [ ] Monitor application performance
- [ ] Review user feedback

### Monthly Checks
- [ ] Security updates installed
- [ ] Database optimization
- [ ] Backup verification
- [ ] Performance optimization review

---

## 📞 Emergency Contacts

**Technical Support Team**
- Platform Admin: +91-XXXXXXXXXX
- Database Admin: +91-XXXXXXXXXX
- Security Team: security@bharatnavx.in

**Escalation Path**
1. Report issue to support@bharatnavx.in
2. Escalate to Technical Lead if critical
3. Escalate to CTO if infrastructure affected

---

## 🔄 Backup & Recovery

### Automated Backups
```bash
# Daily MySQL backup
0 2 * * * mysqldump -u root -p bharatnavx_auth | gzip > /backups/auth_$(date +\%Y\%m\%d).sql.gz
0 2 * * * mysqldump -u root -p hyderabad_tourism | gzip > /backups/tourism_$(date +\%Y\%m\%d).sql.gz

# Weekly file backup
0 3 * * 0 tar -czf /backups/app_$(date +\%Y\%m\%d).tar.gz /var/www/bharatnavx
```

### Disaster Recovery Procedure
1. Restore from latest backup
2. Verify data integrity
3. Test all critical functions
4. Update DNS if required
5. Notify users if affected

---

**Version:** 1.0.0  
**Last Updated:** March 28, 2026  
**Status:** Production Ready ✅

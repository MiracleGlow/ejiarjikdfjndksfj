# Panduan Deployment Production - Ozify

## Quick Start Production Deployment

### 1. Setup Environment

```bash
# Pastikan Python virtual environment aktif
python -m venv venv
source venv/bin/activate  # Linux/Mac
# atau
venv\Scripts\activate     # Windows

# Install dependencies
pip install -r requirements.txt
pip install gunicorn gevent  # Untuk production server
```

### 2. Konfigurasi Environment Variables

Buat atau update file `.env`:

```env
DB_HOST=localhost
DB_USER=root
DB_PASS=your_password
DB_NAME=ozify
DB_PORT=3306

SECRET_KEY=your-secret-key-here
FLASK_ENV=production

VAPID_PRIVATE_KEY=your-private-key
VAPID_PUBLIC_KEY=your-public-key
VAPID_CLAIM_EMAIL=mailto:admin@ozify.com
```

### 3. Generate VAPID Keys (First Time Only!)

```bash
# HANYA jalankan ini jika PERTAMA KALI setup atau keys bocor!
python generate_keys.py

# Copy output ke .env
# PENTING: Jangan generate ulang jika sudah ada production users!
```

### 4. Setup Database

```bash
# Jalankan schema SQL (first time)
mysql -u root -p ozify < schema.sql

# Jalankan migrations jika ada
mysql -u root -p ozify < migrate_calendar.sql
mysql -u root -p ozify < migrate_add_pengingat.sql
# dst...
```

### 5. Jalankan Aplikasi Production

#### Option A: Manual (untuk testing)

**Terminal 1 - Web Server:**
```bash
gunicorn -w 4 -k gevent -b 0.0.0.0:6700 "app:create_app()"
```

**Terminal 2 - Scheduler:**
```bash
python app/scheduler.py
```

#### Option B: Systemd (Recommended untuk Linux Server)

**Buat file `/etc/systemd/system/ozify-web.service`:**

```ini
[Unit]
Description=Ozify Web Application
After=network.target mysql.service

[Service]
Type=notify
User=www-data
Group=www-data
WorkingDirectory=/var/www/ozify
Environment="PATH=/var/www/ozify/venv/bin"
ExecStart=/var/www/ozify/venv/bin/gunicorn -w 4 -k gevent -b 0.0.0.0:6700 "app:create_app()"
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

**Buat file `/etc/systemd/system/ozify-scheduler.service`:**

```ini
[Unit]
Description=Ozify Calendar Reminder Scheduler
After=network.target mysql.service

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/var/www/ozify
Environment="PATH=/var/www/ozify/venv/bin"
ExecStart=/var/www/ozify/venv/bin/python app/scheduler.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

**Enable dan Start:**

```bash
sudo systemctl daemon-reload
sudo systemctl enable ozify-web ozify-scheduler
sudo systemctl start ozify-web ozify-scheduler
sudo systemctl status ozify-web ozify-scheduler
```

**Monitor Logs:**

```bash
# Real-time logs
sudo journalctl -u ozify-web -f
sudo journalctl -u ozify-scheduler -f

# Last 100 lines
sudo journalctl -u ozify-web -n 100
sudo journalctl -u ozify-scheduler -n 100
```

#### Option C: Supervisor (Alternative)

**Install Supervisor:**
```bash
sudo apt install supervisor  # Ubuntu/Debian
# atau
sudo yum install supervisor  # CentOS/RHEL
```

**Buat file `/etc/supervisor/conf.d/ozify.conf`:**

```ini
[program:ozify-web]
command=/var/www/ozify/venv/bin/gunicorn -w 4 -k gevent -b 0.0.0.0:6700 "app:create_app()"
directory=/var/www/ozify
user=www-data
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/ozify/web.log
stdout_logfile_maxbytes=50MB
stdout_logfile_backups=10

[program:ozify-scheduler]
command=/var/www/ozify/venv/bin/python app/scheduler.py
directory=/var/www/ozify
user=www-data
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/ozify/scheduler.log
stdout_logfile_maxbytes=50MB
stdout_logfile_backups=10
```

**Buat direktori logs:**
```bash
sudo mkdir -p /var/log/ozify
sudo chown www-data:www-data /var/log/ozify
```

**Start Services:**
```bash
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start ozify-web
sudo supervisorctl start ozify-scheduler
sudo supervisorctl status
```

**Monitor:**
```bash
sudo supervisorctl status
sudo supervisorctl tail -f ozify-web
sudo supervisorctl tail -f ozify-scheduler
```

### 6. Setup Nginx Reverse Proxy (Optional)

**Buat file `/etc/nginx/sites-available/ozify`:**

```nginx
server {
    listen 80;
    server_name ozify.yourdomain.com;

    location / {
        proxy_pass http://127.0.0.1:6700;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # WebSocket support
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
    }

    location /static {
        alias /var/www/ozify/static;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
```

**Enable site:**
```bash
sudo ln -s /etc/nginx/sites-available/ozify /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### 7. SSL/HTTPS dengan Let's Encrypt (Recommended)

```bash
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d ozify.yourdomain.com
sudo systemctl reload nginx
```

---

## Troubleshooting Production Issues

### Scheduler Tidak Jalan

**Check apakah proses berjalan:**
```bash
# Systemd
sudo systemctl status ozify-scheduler

# Supervisor
sudo supervisorctl status ozify-scheduler

# Manual check
ps aux | grep scheduler.py
```

**Check logs:**
```bash
# Systemd
sudo journalctl -u ozify-scheduler -n 50

# Supervisor
sudo tail -f /var/log/ozify/scheduler.log
```

**Restart scheduler:**
```bash
# Systemd
sudo systemctl restart ozify-scheduler

# Supervisor
sudo supervisorctl restart ozify-scheduler
```

### Webpush Tidak Bekerja

**Lihat section di README.md tentang webpush**

Quick fix:
```bash
# 1. Reset subscriptions
mysql -u root -p ozify < reset_push_subscriptions.sql

# 2. Restart web service
sudo systemctl restart ozify-web

# 3. Users will auto-resubscribe
```

### Database Connection Error

**Check MySQL service:**
```bash
sudo systemctl status mysql
sudo systemctl restart mysql
```

**Check credentials di .env:**
```bash
cat .env | grep DB_
```

**Test connection:**
```bash
mysql -u root -p -h localhost ozify
```

### Gunicorn Workers Died

**Check error logs:**
```bash
sudo journalctl -u ozify-web -n 100
```

**Common causes:**
- Out of memory (reduce workers: `-w 2`)
- Database connection pool exhausted
- Unhandled exceptions in code

**Restart service:**
```bash
sudo systemctl restart ozify-web
```

### Port Already in Use

**Find process using port 6700:**
```bash
sudo lsof -i :6700
# atau
sudo netstat -tlnp | grep 6700
```

**Kill process:**
```bash
sudo kill -9 PID
```

---

## Performance Tuning

### Gunicorn Workers

Rule of thumb: `(2 x CPU cores) + 1`

```bash
# Check CPU cores
nproc

# Example for 4 cores:
gunicorn -w 9 -k gevent -b 0.0.0.0:6700 "app:create_app()"
```

### Database Connection Pool

Tambahkan di `app/database.py` jika perlu connection pooling:

```python
# Untuk production besar, consider using SQLAlchemy + pool
```

### Static File Serving

- Use Nginx untuk serve static files (sudah di contoh config)
- Enable browser caching dengan expires headers
- Consider CDN untuk assets

---

## Monitoring & Maintenance

### Daily Checks

```bash
# Check services status
sudo systemctl status ozify-web ozify-scheduler

# Check disk space
df -h

# Check logs for errors
sudo journalctl -u ozify-web --since today | grep -i error
sudo journalctl -u ozify-scheduler --since today | grep -i error
```

### Weekly Maintenance

```bash
# Backup database
mysqldump -u root -p ozify > backup_$(date +%Y%m%d).sql

# Clean old reminder records (automated by scheduler, but verify)
mysql -u root -p ozify -e "SELECT COUNT(*) FROM calendar_reminders_sent;"

# Check disk usage of uploads
du -sh /var/www/ozify/static/uploads
```

### Log Rotation

Sudah handled by systemd atau supervisor config, tapi verify:

```bash
ls -lh /var/log/ozify/
```

---

## Backup Strategy

### Database Backup

**Manual:**
```bash
mysqldump -u root -p ozify > ozify_backup.sql
```

**Automated (crontab):**
```bash
crontab -e

# Add this line for daily backup at 2 AM:
0 2 * * * mysqldump -u root -pYOURPASSWORD ozify > /backups/ozify_$(date +\%Y\%m\%d).sql
```

### File Backup

```bash
# Backup uploads directory
tar -czf uploads_backup_$(date +%Y%m%d).tar.gz /var/www/ozify/static/uploads

# Full application backup (excluding venv)
tar --exclude='venv' --exclude='__pycache__' -czf ozify_full_$(date +%Y%m%d).tar.gz /var/www/ozify
```

---

## Security Checklist

- [ ] Change default SECRET_KEY di .env
- [ ] Use strong database password
- [ ] Enable firewall (ufw) dan hanya allow port 80, 443, 22
- [ ] Setup SSL/HTTPS dengan Let's Encrypt
- [ ] Regular updates: `apt update && apt upgrade`
- [ ] Protect .env file: `chmod 600 .env`
- [ ] Run web server as non-root user (www-data)
- [ ] Disable MySQL remote access jika tidak perlu
- [ ] Regular database backups
- [ ] Monitor logs untuk suspicious activity

---

## References

- [Gunicorn Documentation](https://docs.gunicorn.org/)
- [Systemd Service Units](https://www.freedesktop.org/software/systemd/man/systemd.service.html)
- [Supervisor Documentation](http://supervisord.org/)
- [Flask Production Best Practices](https://flask.palletsprojects.com/en/latest/deploying/)
- [Web Push Protocol](https://developers.google.com/web/fundamentals/push-notifications)

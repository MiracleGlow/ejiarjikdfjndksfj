# Analisis & Perbaikan: Scheduler Error & Webpush Issues

## 📋 Ringkasan Masalah

### 1. Scheduler Error dengan Gunicorn

**Root Cause:**
- Scheduler menggunakan `threading.Timer` yang hanya bekerja dalam satu process
- Gunicorn spawn multiple worker processes (misalnya `--workers 4`)
- Setiap worker memiliki memory space terpisah
- Global lock `_scheduler_lock` hanya mencegah multiple threads dalam satu process, bukan antar process
- Hasil: Setiap worker akan menjalankan scheduler sendiri → **duplicate reminders**
- Scheduler tidak diinisialisasi di `app/__init__.py`, hanya di `run.py` (development mode)

**Mengapa Gagal di Production:**
```
Development (run.py):
  └─ Flask Dev Server (single process)
      └─ Scheduler Thread ✓ Works!

Production (Gunicorn):
  ├─ Worker 1 → Scheduler Thread A
  ├─ Worker 2 → Scheduler Thread B  ❌ 4x duplicate reminders!
  ├─ Worker 3 → Scheduler Thread C
  └─ Worker 4 → Scheduler Thread D
```

### 2. Webpush Tidak Bekerja

**Root Cause:**
- VAPID keys adalah pasangan cryptographic keys (public + private)
- Browser subscriptions **terikat secara kriptografi** dengan public key tertentu
- Saat Anda regenerate keys dengan `generate_keys.py`:
  - Keys baru disimpan di `.env`
  - Subscriptions lama di database masih pakai public key lama
  - Private key baru tidak cocok dengan subscriptions lama
  - Result: **Crypto mismatch → Push fails**

**Sequence of Failure:**
```
1. User subscribe dengan PUBLIC_KEY_OLD
   └─ Subscription tersimpan di browser + database

2. Developer run generate_keys.py
   └─ Generate PUBLIC_KEY_NEW + PRIVATE_KEY_NEW

3. Update .env dengan keys baru
   └─ App restart, load keys baru

4. Send push notification:
   PRIVATE_KEY_NEW + subscription(PUBLIC_KEY_OLD) = ❌ FAIL
```

---

## ✅ Solusi yang Diterapkan

### 1. Scheduler: Standalone Process

**Perubahan di `app/scheduler.py`:**
- ✅ Tambahkan `if __name__ == "__main__":` block untuk standalone execution
- ✅ Ganti threading.Timer dengan infinite loop + time.sleep()
- ✅ Tambahkan graceful shutdown handler (SIGINT, SIGTERM)
- ✅ Tambahkan logging yang lebih informatif
- ✅ Keep backward compatibility untuk development mode

**Perubahan di `run.py`:**
- ✅ Hapus automatic scheduler initialization
- ✅ Tambahkan comment/instruksi cara enable scheduler di dev mode

**Cara Menggunakan:**

```bash
# Development Mode
Terminal 1: python run.py
Terminal 2: python app/scheduler.py  # Optional, jika ingin test reminders

# Production Mode
Terminal 1: gunicorn -w 4 -k gevent -b 0.0.0.0:6700 "app:create_app()"
Terminal 2: python app/scheduler.py  # WAJIB untuk reminders bekerja
```

**Production Setup (Systemd):**
- Dua services terpisah: `ozify-web.service` dan `ozify-scheduler.service`
- Auto-restart jika crash
- Logs via journalctl

### 2. Webpush: Reset Subscriptions

**File Baru: `reset_push_subscriptions.sql`:**
```sql
-- Clear semua subscriptions lama yang pakai key lama
TRUNCATE TABLE push_subscriptions;
```

**Auto-Resubscribe Mechanism:**
Sudah ada di `templates/base.html` (lines 180-228):
1. Service worker detect tidak ada subscription
2. Fetch public key baru dari `/api/push_key`
3. Subscribe otomatis dengan key baru
4. Send subscription info ke `/api/subscribe`

**Langkah Perbaikan:**
```bash
# Step 1: Generate keys baru (sudah dilakukan)
python generate_keys.py
# Copy output ke .env

# Step 2: Reset subscriptions
mysql -u root -p ozify < reset_push_subscriptions.sql

# Step 3: Restart aplikasi
sudo systemctl restart ozify-web  # atau restart run.py

# Step 4: User auto-resubscribe saat buka app
# Check browser console: "Subscribed to push notifications"
```

---

## 📁 File yang Diubah/Dibuat

### Modified Files

1. **`app/scheduler.py`**
   - Added standalone execution mode with `if __name__ == "__main__":`
   - Implemented infinite loop with time.sleep() instead of threading.Timer
   - Added signal handlers for graceful shutdown
   - Enhanced logging
   - Deprecated old `start_reminder_scheduler()` for production

2. **`run.py`**
   - Removed automatic scheduler initialization
   - Added comments for manual scheduler enable in dev mode
   - Cleaner code for development server

3. **`README.md`**
   - Added comprehensive production deployment section
   - Documented scheduler standalone process setup
   - Explained systemd and supervisor configurations
   - Added detailed webpush troubleshooting guide
   - Explained VAPID keys and why not to regenerate

### New Files

4. **`reset_push_subscriptions.sql`**
   - SQL script to clear old push subscriptions
   - Safe to run anytime after key regeneration
   - Includes verification queries

5. **`DEPLOYMENT.md`**
   - Complete production deployment guide
   - Systemd service file examples
   - Supervisor configuration examples
   - Nginx reverse proxy setup
   - SSL/HTTPS configuration
   - Troubleshooting common production issues
   - Performance tuning tips
   - Security checklist
   - Backup strategies
   - Monitoring recommendations

---

## 🚀 Next Steps untuk Deploy

### Immediate Actions:

1. **Reset Webpush Subscriptions**
   ```bash
   mysql -u root -p ozify < reset_push_subscriptions.sql
   ```

2. **Test Scheduler Standalone**
   ```bash
   python app/scheduler.py
   # Should see: "Starting Ozify Calendar Reminder Scheduler..."
   # Let it run for ~1 minute, check for errors
   # Ctrl+C to stop
   ```

3. **Test Gunicorn**
   ```bash
   gunicorn -w 2 -b 0.0.0.0:6700 "app:create_app()"
   # Open browser ke http://localhost:6700
   # Verify app works
   # Ctrl+C to stop
   ```

### Production Deployment:

4. **Setup Systemd Services** (Linux Server)
   - Copy service files dari DEPLOYMENT.md
   - Adjust paths sesuai lokasi install
   - Enable dan start services
   - Monitor logs

5. **Verify Everything Works**
   - Web app accessible
   - Login works
   - Check browser console: "Subscribed to push notifications"
   - Create test calendar event with reminder
   - Verify push notification arrives

6. **Monitor**
   ```bash
   sudo journalctl -u ozify-scheduler -f
   # Should see periodic "Reminder check completed" messages
   ```

---

## 🔍 Penjelasan Teknis Detail

### Mengapa Tidak Pakai APScheduler atau Celery?

**Pertimbangan:**
- APScheduler dengan database lock: Memerlukan SQLAlchemy, kompleksitas tambahan
- Celery + Redis: Overkill untuk project ini, butuh Redis/RabbitMQ, lebih kompleks
- **Standalone process**: Simple, reliable, cukup untuk use case ini

**Kapan Perlu Upgrade:**
- Jika ada BANYAK background tasks selain reminders
- Jika perlu distributed task processing
- Jika perlu task retry, priority queues, dll
- Untuk sekarang: standalone process sudah cukup

### Mengapa Auto-Resubscribe Bekerja?

**Flow di `templates/base.html`:**
```javascript
// 1. Check existing subscription
registration.pushManager.getSubscription()
  .then(subscription => {
    if (subscription) {
      return subscription;  // Already subscribed
    }
    
    // 2. No subscription? Subscribe dengan key baru
    return fetch('/api/push_key')  // Get new public key
      .then(response => response.json())
      .then(data => {
        const vapidPublicKey = data.publicKey;  // KEY BARU!
        return registration.pushManager.subscribe({
          userVisibleOnly: true,
          applicationServerKey: convertedVapidKey
        });
      });
  })
  .then(subscription => {
    // 3. Send subscription ke server
    fetch('/api/subscribe', {
      method: 'POST',
      body: JSON.stringify({ subscription_info: subscription })
    });
  });
```

**Mengapa Tidak Perlu Manual Intervention:**
- `getSubscription()` return `null` jika subscription lama invalid
- Browser automatic detect mismatch antara stored subscription dan new key
- Auto-trigger resubscription flow

### Threading vs Process-based Scheduler

**Threading (OLD - problematic dengan Gunicorn):**
```python
def start_reminder_scheduler():
    def run():
        check_and_send_reminders()
        timer = threading.Timer(60, run)
        timer.start()
```
❌ Problem: Each Gunicorn worker runs this independently

**Process-based (NEW - works with Gunicorn):**
```python
if __name__ == "__main__":
    while True:
        check_and_send_reminders()
        time.sleep(60)
```
✅ Solution: Single independent process, runs once globally

---

## ⚠️ Catatan Penting

### JANGAN Regenerate VAPID Keys Lagi!

**Except if:**
- Keys bocor ke public (security breach)
- Onboarding new server/environment
- Troubleshooting critical webpush issue

**If You Must Regenerate:**
1. Generate keys baru: `python generate_keys.py`
2. Update `.env`
3. **WAJIB run**: `mysql -u root -p ozify < reset_push_subscriptions.sql`
4. Restart aplikasi
5. Inform users bahwa mereka perlu refresh halaman

### Backup VAPID Keys

**Recommendations:**
- Backup `.env` file ke secure location
- Consider using secret management service (AWS Secrets Manager, etc)
- Document keys di password manager tim
- JANGAN commit .env ke git (sudah di .gitignore)

---

## 📊 Expected Behavior After Fix

### Scheduler:
```bash
# Logs di ozify-scheduler.service:
2026-02-13 10:00:15 [INFO] Starting Ozify Calendar Reminder Scheduler...
2026-02-13 10:00:30 [INFO] Initial startup delay completed. Beginning reminder checks...
2026-02-13 10:00:30 [DEBUG] Reminder check completed at 2026-02-13T10:00:30
2026-02-13 10:01:30 [DEBUG] Reminder check completed at 2026-02-13T10:01:30
# ... setiap 60 detik
```

### Webpush:
```javascript
// Browser console setelah login:
ServiceWorker registration successful
Subscribed to push notifications

// Database:
SELECT COUNT(*) FROM push_subscriptions;
-- Akan bertambah setiap user login pertama kali setelah reset
```

### Test Reminder:
1. Buat calendar event 5 menit dari sekarang
2. Set reminder 2 menit sebelum event
3. Tunggu 3 menit
4. Push notification harus muncul di browser

---

## 📞 Support

Jika ada masalah setelah implementasi:

1. **Check logs:**
   ```bash
   sudo journalctl -u ozify-scheduler -n 50
   sudo journalctl -u ozify-web -n 50
   ```

2. **Verify services running:**
   ```bash
   sudo systemctl status ozify-scheduler
   sudo systemctl status ozify-web
   ```

3. **Check database:**
   ```sql
   SELECT COUNT(*) FROM push_subscriptions;
   SELECT * FROM calendar_reminders_sent ORDER BY sent_at DESC LIMIT 10;
   ```

4. **Test webpush manually:**
   - Buat announcement atau calendar event
   - Verify push notification arrives

5. **Common issues ada di DEPLOYMENT.md** section "Troubleshooting"

---

Semua file sudah ready untuk production deployment! 🎉

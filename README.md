# ![OZIFY Logo](https://github.com/MiracleGlow/asset/blob/master/icon/ozify.png) OZIFY

 **Sistem Manajemen Organisasi - PWA · SPA · Monolitik**

---

## ✨ Pengertian, Fungsi, dan Tujuan

**OZIFY** adalah aplikasi sistem manajemen organisasi yang dirancang untuk membantu tim, UKM, organisasi siswa, dan komunitas dalam menjalankan kegiatan organisasi secara terpusat dan efisien. Aplikasi ini mencakup modul-modul inti seperti penjadwalan aktivitas, manajemen keuangan, pengumuman internal, dan pengelolaan izin (cuti/izin anggota).

Tujuan utama OZIFY:

* Memudahkan koordinasi antar anggota dan divisi.
* Menyederhanakan pencatatan keuangan organisasi dan pelaporan.
* Menyediakan pusat informasi (pengumuman) yang mudah diakses.
* Menyederhanakan proses pengajuan dan persetujuan izin.
* Menyediakan pengalaman modern (PWA/SPA) agar akses cepat melalui web dan perangkat mobile.

Fungsi inti OZIFY meliputi:

* Penjadwalan kegiatan (kalender, pengingat, sinkronisasi acara).
* Modul keuangan (pemasukan, pengeluaran, anggaran, laporan cepat).
* Pengumuman dan berita internal (publikasi dengan hak akses berdasarkan role).
* Sistem pengajuan izin dan approval workflow.
* Manajemen anggota dan role-based access control.

---

## 🚀 Fitur Utama

* **Dashboard ringkasan**: statistik kegiatan, saldo kas, pengumuman terbaru.
* **Kalender & Agenda**: buat, edit, dan bagikan event organisasi.
* **Keuangan terpusat**: catat transaksi, buat kategori, dan ekspor laporan.
* **Pengumuman bertarget**: kirim pengumuman ke seluruh anggota atau kelompok tertentu.
* **Izin & Persetujuan**: alur pengajuan izin online dengan notifikasi ke pemimpin.
* **Pencatatan aktivitas**: histori perubahan dan audit trail sederhana.
* **Responsif & Offline-capable**: sebagai PWA, aplikasi tetap bisa menampilkan konten dasar saat offline.

---

## 🛠️ Arsitektur & Pendekatan Teknis

OZIFY dibangun sebagai aplikasi **monolitik** dengan pendekatan **Single Page Application (SPA)** dan dukungan **Progressive Web App (PWA)**. Artinya kode backend dan frontend berada dalam satu proyek yang terintegrasi, memudahkan deploy untuk tim kecil, sementara pengalaman pengguna dioptimalkan layaknya aplikasi native melalui SPA + cache service worker.

Keuntungan pendekatan ini:

* Deploy lebih mudah untuk tim kecil atau lingkungan sekolah/komunitas.
* Interaksi UI lebih halus tanpa reload halaman penuh (SPA).
* Kemampuan offline dan instalasi ke homescreen (PWA).

---

## 🧩 Tech Stacks & Dependencies

Berikut ringkasan teknologi dan library yang digunakan di OZIFY (ikon disertakan untuk visual cepat):

* ![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square\&logo=python\&logoColor=white) **Python** — bahasa pemrograman utama.
* ![Flask](https://img.shields.io/badge/Flask-000000?style=flat-square\&logo=flask\&logoColor=white) **Flask** — web framework ringan untuk backend dan routing.
* ![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square\&logo=mysql\&logoColor=white) **MySQL (mysql-connector)** — database relasional; `mysql-connector` untuk koneksi langsung.
* ![Werkzeug](https://img.shields.io/badge/Werkzeug-4B8BBE?style=flat-square) **Werkzeug** — utilitas WSGI dan keamanan password (hashing).
* ![Jinja](https://img.shields.io/badge/Jinja2-B41717?style=flat-square\&logo=jinja\&logoColor=white) **Jinja** — template engine untuk rendering HTML.
* ![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=flat-square\&logo=html5\&logoColor=white) **HTML** — struktur halaman.
* ![CSS3](https://img.shields.io/badge/CSS3-1572B6?style=flat-square\&logo=css3\&logoColor=white) **CSS** — styling.
* ![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=flat-square\&logo=javascript\&logoColor=black) **JavaScript** — interaktivitas frontend.
* ![Chart.js](https://img.shields.io/badge/Chart.js-FF6384?style=flat-square) **Chart.js** — visualisasi grafik (laporan keuangan, statistik).
* ![Bootstrap](https://img.shields.io/badge/Bootstrap-7952B3?style=flat-square\&logo=bootstrap\&logoColor=white) **Bootstrap 5** — komponen UI responsif.
* ![VaniceUI](https://img.shields.io/badge/VaniceUI-00C3A4?style=flat-square) **VaniceUI** — library UI/komponen By MiracleGlow

> Catatan: `mysql-connector` dipilih untuk koneksi database yang ringan tanpa ORM. Untuk proyek berskala lebih besar atau kebutuhan migrasi/abstraksi, pertimbangkan menggunakan SQLAlchemy.

---

## 🎯 Target Pengguna & Skenario Pemakaian

OZIFY cocok untuk:

* Organisasi sekolah (OSIS, ekstrakurikuler).
* Komunitas lokal dan kelompok relawan.
* Unit kegiatan mahasiswa dan kelompok project.

Contoh skenario:

1. Bendahara mencatat pemasukan sumbangan dan membuat laporan bulanan.
2. Sekretaris menjadwalkan rapat dan mengirim pengumuman otomatis.
3. Anggota mengajukan izin hadir dan mendapatkan persetujuan dari ketua.

---

## 🔐 Keamanan & Privasi (ringkas)

* Autentikasi berbasis session/secure cookies (Werkzeug helpers untuk hashing password).
* Role-based access control: setiap fitur dibatasi berdasarkan peran (superadmin, main leader, secretary, finance, team leader, member).
* Data sensitif (password) disimpan dalam bentuk hash, bukan teks jelas.

---

---

## 📁 Struktur Proyek (Refactored)

```
/ozify
├── /app
│   ├── __init__.py          # App Factory & Konfigurasi Blueprint
│   ├── config.py            # Konfigurasi Environment & App
│   ├── database.py          # Koneksi Database
│   ├── helpers.py           # Fungsi Bantuan (Time, Notification Logic)
│   ├── decorators.py        # Decorator (Login, Role Check)
│   ├── scheduler.py         # Standalone Scheduler Process
│   └── /routes
│       ├── auth.py          # Login, Register, Logout
│       ├── main.py          # Dashboard, Profil, Chat, Calendar
│       ├── notifications.py # Logika & API Notifikasi
│       └── structure.py     # Logika Struktur Organisasi
├── /static                  # Assets (CSS, JS, Images, Uploads)
├── /templates               # Jinja2 Templates
├── run.py                   # Entry Point Aplikasi (Development)
├── generate_keys.py         # Generator VAPID Keys untuk Webpush
├── reset_push_subscriptions.sql # Reset Webpush Subscriptions
├── requirements.txt         # Daftar Library
└── README.md                # Dokumentasi
```

---

## 🚀 Deployment Production dengan Gunicorn

### Menjalankan Aplikasi

OZIFY dapat dijalankan dengan Gunicorn untuk production deployment. Karena **scheduler** membutuhkan proses terpisah untuk menghindari duplikasi di multi-worker environment, ikuti langkah berikut:

#### 1. Jalankan Web Server dengan Gunicorn

```bash
# Development mode (dengan Flask dev server)
python run.py

# Production mode (dengan Gunicorn)
gunicorn -w 4 -b 0.0.0.0:6700 "app:create_app()"

# Dengan worker class gevent untuk better concurrency
gunicorn -w 4 -k gevent -b 0.0.0.0:6700 "app:create_app()"
```

#### 2. Jalankan Scheduler sebagai Proses Terpisah

**PENTING:** Scheduler harus dijalankan sebagai proses independen saat menggunakan Gunicorn.

```bash
# Jalankan di terminal terpisah atau sebagai background service
python app/scheduler.py
```

**Mengapa Scheduler Harus Terpisah?**
- Gunicorn menggunakan multiple worker processes
- Setiap worker memiliki memory space terpisah
- Threading-based scheduler di setiap worker akan menyebabkan duplicate reminders
- Standalone process memastikan hanya satu scheduler instance yang berjalan

### Setup dengan systemd (Linux Production)

Buat dua service files:

**1. Web Application Service** (`/etc/systemd/system/ozify-web.service`):

```ini
[Unit]
Description=Ozify Web Application
After=network.target mysql.service

[Service]
Type=notify
User=www-data
Group=www-data
WorkingDirectory=/path/to/ozify
Environment="PATH=/path/to/venv/bin"
ExecStart=/path/to/venv/bin/gunicorn -w 4 -b 0.0.0.0:6700 "app:create_app()"
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

**2. Scheduler Service** (`/etc/systemd/system/ozify-scheduler.service`):

```ini
[Unit]
Description=Ozify Calendar Reminder Scheduler
After=network.target mysql.service

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/path/to/ozify
Environment="PATH=/path/to/venv/bin"
ExecStart=/path/to/venv/bin/python app/scheduler.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

**Aktifkan dan Jalankan Services:**

```bash
# Enable services untuk start on boot
sudo systemctl enable ozify-web
sudo systemctl enable ozify-scheduler

# Start services
sudo systemctl start ozify-web
sudo systemctl start ozify-scheduler

# Check status
sudo systemctl status ozify-web
sudo systemctl status ozify-scheduler

# View logs
sudo journalctl -u ozify-web -f
sudo journalctl -u ozify-scheduler -f
```

### Setup dengan Supervisor (Alternative)

**Buat config file** (`/etc/supervisor/conf.d/ozify.conf`):

```ini
[program:ozify-web]
command=/path/to/venv/bin/gunicorn -w 4 -b 0.0.0.0:6700 "app:create_app()"
directory=/path/to/ozify
user=www-data
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/ozify/web.log

[program:ozify-scheduler]
command=/path/to/venv/bin/python app/scheduler.py
directory=/path/to/ozify
user=www-data
autostart=true
autorestart=true
redirect_stderr=true
stdout_logfile=/var/log/ozify/scheduler.log
```

**Reload dan Start:**

```bash
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start ozify-web
sudo supervisorctl start ozify-scheduler
sudo supervisorctl status
```

---

## 🔔 Webpush Notifications & VAPID Keys

### Cara Kerja Webpush

OZIFY menggunakan **Web Push Protocol** dengan **VAPID keys** untuk mengirim notifikasi push ke browser. VAPID keys adalah pasangan kunci kriptografi (public/private) yang:

1. **Public Key**: Dikirim ke browser saat user subscribe
2. **Private Key**: Digunakan server untuk menandatangani push messages
3. **Cryptographically Bound**: Subscription terikat secara kriptografi dengan public key tertentu

### Generate VAPID Keys

```bash
python generate_keys.py
```

Script akan menghasilkan output:

```
VAPID_PRIVATE_KEY=xxxxx
VAPID_PUBLIC_KEY=yyyyy
```

**Copy keys ke file `.env`**:

```env
VAPID_PRIVATE_KEY=xxxxx
VAPID_PUBLIC_KEY=yyyyy
VAPID_CLAIM_EMAIL=mailto:admin@ozify.com
```

### ⚠️ PENTING: Jangan Regenerate Keys Sembarangan!

**Masalah yang Terjadi Saat Regenerate Keys:**

1. **Subscriptions Lama Menjadi Invalid**: Browser subscriptions terikat dengan public key lama
2. **Crypto Mismatch**: Private key baru tidak cocok dengan subscriptions lama
3. **Push Notifications Gagal**: Semua push akan fail dengan error authentication

**Kapan Boleh Regenerate Keys:**

- Keys pertama kali setup
- Keys bocor ke public (security breach)
- Troubleshooting webpush yang tidak bekerja

### Memperbaiki Webpush Setelah Regenerate Keys

Jika Anda sudah regenerate VAPID keys dan webpush tidak bekerja, ikuti langkah ini:

#### 1. Generate Keys Baru (jika belum)

```bash
python generate_keys.py
```

Copy output ke file `.env`

#### 2. Reset Push Subscriptions Database

```bash
# Jalankan SQL script untuk clear subscriptions lama
mysql -u root -p ozify < reset_push_subscriptions.sql

# Atau via MySQL client:
mysql -u root -p
USE ozify;
TRUNCATE TABLE push_subscriptions;
SELECT COUNT(*) FROM push_subscriptions; -- Harus 0
```

#### 3. Restart Aplikasi

```bash
# Development
# Restart run.py (Ctrl+C dan jalankan lagi)

# Production dengan systemd
sudo systemctl restart ozify-web

# Production dengan supervisor
sudo supervisorctl restart ozify-web
```

#### 4. User Auto-Resubscribe

Ketika user membuka aplikasi setelah restart:

1. Service worker akan detect tidak ada subscription
2. Fetch public key baru dari `/api/push_key`
3. Subscribe otomatis dengan key baru
4. Send subscription ke server via `/api/subscribe`

**Verifikasi di Browser Console:**

```
ServiceWorker registration successful
Subscribed to push notifications
```

**Verifikasi di Database:**

```sql
SELECT COUNT(*) FROM push_subscriptions;
-- Akan bertambah setiap user buka app
```

#### 5. Test Push Notification

Kirim notifikasi test dari aplikasi (misalnya buat announcement atau calendar reminder) dan verifikasi notifikasi push muncul di browser.

### Troubleshooting Webpush

**Push tidak muncul setelah reset subscriptions:**

1. Clear browser cache & data untuk aplikasi
2. Unregister service worker di DevTools → Application → Service Workers
3. Refresh halaman dan login lagi
4. Check console untuk error subscription
5. Verifikasi VAPID keys di `.env` tidak ada whitespace/newline

**Error "InvalidStateError" atau "Authentication failed":**

- Berarti masih ada subscription lama dengan key berbeda
- Solution: TRUNCATE push_subscriptions table lagi
- Clear browser data atau test di incognito/private window

**Subscriptions tidak tersimpan:**

- Check endpoint `/api/subscribe` di Network tab DevTools
- Verifikasi user sudah login (session active)
- Check MySQL error logs

---

## 🔧 Environment Variables

Buat file `.env` di root project:

```env
# Database Configuration
DB_HOST=localhost
DB_USER=root
DB_PASS=your_password
DB_NAME=ozify
DB_PORT=3306

# Flask Configuration
SECRET_KEY=your-secret-key-here
FLASK_ENV=production

# VAPID Keys for Webpush (JANGAN REGENERATE SEMBARANGAN!)
VAPID_PRIVATE_KEY=your-private-key
VAPID_PUBLIC_KEY=your-public-key
VAPID_CLAIM_EMAIL=mailto:admin@ozify.com
```

---

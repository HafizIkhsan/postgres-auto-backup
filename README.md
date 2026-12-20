# Automated PostgreSQL Backup, Audit & Restore Pipeline

Proyek otomatisasi **IT Infrastructure BAU** untuk melakukan backup terjadwal, kompresi, verifikasi integritas data (checksum SHA-256), manajemen retensi otomatis, dan uji coba pemulihan (*restore testing*) pada database PostgreSQL di dalam Docker.

Dirancang untuk mendukung kebutuhan **reliabilitas sistem, kepatuhan audit (Risk/Audit Compliance), dan efisiensi operasional**.

---

## Fitur Utama
- **Containerized Database:** Menjalankan PostgreSQL 18+ menggunakan Docker Compose lengkap dengan *healthcheck* dan *named volume*.
- **Automated Backup & Compression:** Script Bash (`backup.sh`) melakukan dump database via `pg_dump` dan kompresi otomatis menggunakan `gzip`.
- **Audit & Data Integrity:** Menghitung hash `SHA-256` untuk setiap file backup dan mencatat seluruh aktivitas serta status (Sukses/Gagal) ke dalam log terstruktur.
- **Retention Policy:** Menghapus otomatis file backup yang lebih tua dari 7 hari menggunakan `find` untuk mencegah penuhnya penyimpanan server.
- **Restore Verification:** Script `test_restore.sh` memverifikasi file backup terbaru dengan cara me-restore-nya ke database sementara (`temp_restore_db`), memvalidasi proses, lalu membersihkannya kembali.
- **Scheduled Automation:** Terintegrasi dengan Linux `cron` untuk eksekusi harian tanpa intervensi manual.

## Struktur Proyek
```text
postgres-auto-backup/
├── docker-compose.yml       # Konfigurasi container PostgreSQL 18+
├── .env.example             # Template environment variables (tanpa kredensial asli)
├── .gitignore               # Mencegah file sensitif, backup, & log ter-upload
├── scripts/
│   ├── backup.sh            # Script utama backup, gzip, checksum, & retensi
│   └── test_restore.sh      # Script simulasi restore ke database sementara
├── backups/                 # Direktori output file .sql.gz
└── logs/                    # Direktori catatan backup.log & restore.log
```

## Prasyarat
- Linux / WSL (Ubuntu)
- Docker & Docker Compose
- Bash & cron

## Cara Menjalankan
1. Konfigurasi Environment
Salin .env.example menjadi .env dan sesuaikan kredensialnya:
```Bash
cp .env.example .env
```
2. Jalankan Database Container
```Bash 
docker compose up -d
docker ps  # Pastikan status Up (healthy)
```
3. Beri Izin Eksekusi & Jalankan Backup Manual
```Bash
chmod +x scripts/backup.sh scripts/test_restore.sh
./scripts/backup.sh
```

Cek hasil backup dan log:
```Bash
ls -lh backups/
tail -n 20 logs/backup.log
```
4. Uji Coba Restore (Disaster Recovery Test)
``` Bash
./scripts/test_restore.sh
cat logs/restore.log
```
5. Jadwalkan Otomatis dengan Cron
Jalankan crontab -e dan tambahkan baris berikut (contoh berjalan setiap jam 02:00 pagi):
``` Bash
Cuplikan kode
0 2 * * * cd /path/ke/postgres-auto-backup-projects && ./scripts/backup.sh >> ./logs/cron.log 2>&1
```

## Catatan Keamanan
Tidak ada kredensial/password yang di-hardcode di dalam repository; seluruh konfigurasi sensitif dikelola melalui .env yang dikecualikan di .gitignore.

File backup terkompresi (.sql.gz) dan log eksekusi lokal tidak disimpan di version control.

## Disclaimer
Note: This repository is a personal learning and portfolio project using entirely fictional dummy data. It is intended for educational demonstration only and not directly for production use without proper security hardening.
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
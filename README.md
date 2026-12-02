# Aplikasi Manajemen Data Warga

Aplikasi mobile administrasi kependudukan berbasis **Flutter** dan **Laravel REST API** yang dikembangkan untuk kebutuhan **Technical Test Rekrutmen Mahasiswa PKL / Magang — PT Efea Inovasi Solusi**.

Aplikasi ini mengelola relasi master-transaksional antara **Kartu Keluarga (KK)** dan **Data Warga** dengan validasi ketat, kontrol akses berbasis peran (RBAC), visualisasi statistik real-time dari basis data, riwayat aktivitas otomatis, serta ekspor laporan PDF.

> **Kebijakan Data:** Seluruh data pada seeder, pengujian, dan contoh dokumentasi menggunakan **100% data dummy** (contoh NIK/Nomor KK: `3175000000000001`). Tidak ada data pribadi penduduk asli yang digunakan di repository ini.

---

## Dokumentasi Terkait

- **Entity Relationship Diagram & Skema Database:** [`docs/ERD.md`](docs/ERD.md)
- **Spesifikasi Lengkap REST API:** [`docs/API.md`](docs/API.md)
- **Dokumentasi OpenAPI Interaktif (saat backend berjalan):** `http://127.0.0.1:8000/docs/api`

---

## Tech Stack Aktual

### Backend (`backend/`)
- **Runtime & Framework:** PHP `^8.3`, Laravel `^13.17`
- **Database:** MySQL (utama) & SQLite in-memory (automated testing)
- **Autentikasi & Otorisasi:** Laravel Sanctum `^4.0` (Bearer Token) + Custom Role Middleware (`admin`, `petugas`)
- **PDF Export:** `barryvdh/laravel-dompdf` `^3.1`
- **OpenAPI Docs:** `dedoc/scramble` `^0.13.55`
- **Automated Testing:** PHPUnit `^12.5` (18 Feature Tests)
- **Containerization:** Docker (`php:8.3-cli-bookworm`, CA certificates TLS, `entrypoint.sh`)

### Frontend (`frontend/`)
- **Framework:** Flutter (Dart SDK `^3.14.0`, `material_ui: ^1.1.0`)
- **State Management:** `provider` `^6.1.5+1`
- **HTTP Client:** `dio` `^5.11.1` (JSON, multipart upload, binary PDF download)
- **Penyimpanan Lokal:** `shared_preferences` `^2.5.6` (token sesi, profil user, konfigurasi URL Server dinamis)
- **Visualisasi & Utilitas:** `fl_chart` `^1.3.2`, `google_fonts` `^9.0.0`, `intl` `^0.20.3`, `image_picker` `^1.2.4`, `printing` `^5.15.1`

---

## Fitur yang Terimplementasi

### Fitur Utama
1. **Modul Kartu Keluarga (Master Data — 4 Halaman)**
   - Daftar Kartu Keluarga dengan pencarian (`Nomor KK` / `Nama Kepala Keluarga`), jumlah anggota keluarga (`withCount`), dan pagination/load more.
   - Detail Kartu Keluarga lengkap (Nomor KK, Kepala Keluarga, alamat lengkap, RT/RW, Kelurahan, Kecamatan, Kota/Kabupaten, Provinsi, Kode Pos) beserta daftar anggota keluarga yang dapat diklik ke Detail Warga.
   - Form Tambah & Edit Kartu Keluarga dengan validasi ketat Nomor KK tepat 16 digit angka, unik, serta pemetaan error backend langsung ke field terkait.
   - Hapus Kartu Keluarga dengan dialog konfirmasi dan penolakan otomatis apabila masih memiliki anggota aktif.
2. **Modul Data Warga (Transactional Data — 4 Halaman)**
   - Daftar Warga dengan pencarian (`NIK` / `Nama Lengkap`, debounce 400ms), filter kombinasi (`Jenis Kelamin`, `Status Warga`, `Nomor KK` via searchable modal picker) + tombol Reset Filter, serta pagination/load more.
   - Detail Warga lengkap dengan foto profil (dapat diketuk untuk pratinjau layar penuh & zoom via `InteractiveViewer`), biodata kependudukan, dan kartu info Kartu Keluarga terkait.
   - Form Tambah & Edit Warga: memblokir input bila belum ada KK terdaftar (dilengkapi tombol pintas Tambah KK), pemilihan Nomor KK wajib dari modal picker terdaftar (tanpa teks bebas) + Card Preview Info KK, validasi NIK tepat 16 digit, DatePicker Tanggal Lahir & Tanggal Masuk, dukungan pindah KK tujuan saat Edit, serta sinkronisasi state otomatis ke Dashboard & Modul KK.
3. **Dashboard & Statistik Real-time**
   - Sapaan waktu otomatis + nama pengguna dan tanggal Indonesia, Hero Card ringkasan **Total Warga** & **Total KK**, 3 tombol **Aksi Cepat** (Tambah KK, Tambah Warga, Warga & PDF), ringkasan status (**Aktif**, **Pindah**, **Meninggal**), Donut Chart komposisi Jenis Kelamin, dan Bar Chart komposisi Status Warga yang dihitung langsung dari database.

### Fitur Bonus Terimplementasi
- **Autentikasi Sanctum & RBAC (`admin` vs `petugas`):** Halaman Login lengkap dengan tombol isi cepat akun demo; role `petugas` diizinkan melihat/menambah/mengubah/export data tetapi tombol Hapus disembunyikan di Flutter dan ditolak `403 Forbidden` di backend.
- **Upload Foto Profil Warga:** Unggah & ganti foto profil dari Galeri/Kamera (`image_picker` + `multipart/form-data`, `_method=PUT`), lengkap dengan rollback cleanup jika transaksi gagal dan hapus foto lama otomatis.
- **Export Laporan PDF:** Mengunduh laporan PDF daftar warga (A4 landscape) dari backend sesuai seluruh parameter pencarian & filter aktif, lalu menampilkan pratinjau/simpan (`Printing.layoutPdf`) atau bagikan (`Printing.sharePdf`).
- **Riwayat Aktivitas / Audit Log:** Pencatatan otomatis setiap operasi `created`, `updated`, dan `deleted` pada KK & Warga ke tabel `activity_logs`, tampil di kartu **Aktivitas Terbaru** pada Dashboard serta tersedia di endpoint paginated `GET /api/activity-logs`.
- **Pagination / Load More & Standar UX:** Loading state, empty state informatif, error state dengan tombol Coba Lagi (Retry), dan dialog konfirmasi hapus di seluruh halaman data.
- **Konfigurasi URL Server Dinamis di Aplikasi:** Memungkinkan pengujian pada Android Emulator maupun HP fisik melalui jaringan Wi-Fi tanpa perlu rebuild APK.
- **Dokumentasi OpenAPI (`/docs/api`) & Automated Feature Tests:** 18 test PHPUnit mencakup Auth, RBAC, validasi 16 digit/uniqueness, relasi KK–Warga, multipart upload, Dashboard, Audit Log, Export PDF, dan seeder idempotent.
- **Konfigurasi Docker Siap Produksi:** `backend/Dockerfile`, `backend/docker/entrypoint.sh`, dan `backend/.dockerignore`.

---

## Arsitektur & Keputusan Teknis

### Struktur Folder
```text
aplikasi-manajemen-data-warga/
├── backend/              # Laravel REST API (Controller -> Service -> Model, FormRequest, API Resource)
├── frontend/             # Flutter Mobile App (Feature-based screens, Provider, Dio, Clean Civic Utility theme)
├── docs/
│   ├── ERD.md            # Diagram ERD (Mermaid) & penjelasan relasi database
│   ├── API.md            # Dokumentasi lengkap seluruh endpoint REST API
│   └── screenshots/      # Folder tangkapan layar aplikasi
├── SPEC.md               # Spesifikasi awal proyek
└── README.md             # Dokumentasi utama & panduan setup
```

### Arsitektur Aplikasi
- **Backend:** Memisahkan tanggung jawab ke lapisan `Controller` (orkestrasi HTTP & response standar melalui `ApiResponse` trait), `FormRequest` (validasi & pesan error bahasa Indonesia), `Service Layer` (`KartuKeluargaService`, `WargaService`, `DashboardService`, `ActivityLogService` beserta `DB::transaction`), `Eloquent Model`, dan `API Resource`.
- **Frontend:** Menggunakan `Provider` (`AuthProvider`, `DashboardProvider`, `KartuKeluargaProvider`, `WargaProvider`) dengan `ApiClient` (`Dio`) terpusat yang mengelola Bearer Token, interceptor `401` otomatis, parsing JSON aman (`JsonParsers`), serta sinkronisasi state lintas modul setiap kali data KK/Warga berubah.

### Pendekatan Penghapusan Kartu Keluarga & Data Warga
- **Hapus Data Warga — Soft Delete (`deleted_at`):** Penghapusan warga menggunakan `SoftDeletes` agar riwayat administrasi kependudukan tetap terjaga sementara data terhapus otomatis keluar dari daftar aktif dan kalkulasi metrik Dashboard.
- **Hapus Kartu Keluarga — Restrict pada Anggota Aktif + Soft Delete:**
  - Di level database, foreign key `wargas.kartu_keluarga_id` menggunakan `ON DELETE RESTRICT` dan `ON UPDATE CASCADE`.
  - Di level aplikasi (`KartuKeluargaService::delete`), jika Kartu Keluarga masih memiliki warga aktif (`wargas()->count() > 0`), sistem **menolak penghapusan dengan HTTP `422 Unprocessable Entity`** dan pesan yang menyebutkan jumlah anggota aktif.
  - Apabila seluruh anggota aktif pada KK tersebut telah dihapus (`0` anggota aktif), Admin diizinkan menghapus KK melalui **Soft Delete** (`deleted_at`). Pendekatan ini memastikan KK yang sudah dikosongkan tetap dapat dihapus dari daftar aktif tanpa bentrok constraint foreign key MySQL dengan riwayat warga terarsip (`trashed`), sekaligus tetap menjaga integritas historis data.

---

## Panduan Menjalankan Aplikasi

### Prasyarat
- PHP `>= 8.3`, Composer `2.x`, MySQL `8.x` (atau Docker)
- Flutter SDK (Dart `>= 3.14.0`) & Android Emulator / perangkat Android fisik

### 1. Setup Backend — Mode Lokal

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
```

Sesuaikan koneksi database MySQL pada file `backend/.env` (gunakan kredensial lokal Anda):

```env
APP_NAME="Manajemen Data Warga"
APP_ENV=local
APP_DEBUG=true
APP_URL=http://127.0.0.1:8000

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=db_manajemen_warga
DB_USERNAME=your_db_username
DB_PASSWORD=your_db_password
```

Buat database `db_manajemen_warga` di MySQL, lalu jalankan migrasi, seeder data dummy, dan storage symlink:

```bash
php artisan migrate --seed
php artisan storage:link
```

Jalankan server backend:

```bash
# Untuk Android Emulator (10.0.2.2:8000) & localhost
php artisan serve --port=8000

# Atau bind ke semua interface Wi-Fi agar dapat diakses dari HP Android fisik
php artisan serve --host=0.0.0.0 --port=8000
```

Menjalankan automated tests backend:

```bash
php artisan test
```

### 2. Setup Backend — Mode Docker

`backend/Dockerfile` sudah dilengkapi PHP 8.3, `ca-certificates` (untuk koneksi MySQL TLS/SSL), ekstensi Laravel + DomPDF, dan `entrypoint.sh` otomatis (`storage:link`, `config:cache`, `route:cache`, `migrate --force`, serta seeder opsional saat `RUN_SEEDER=true`).

```bash
cd backend
docker build -t manajemen-data-warga-api .

docker run --rm -p 10000:10000 \
  -e APP_ENV=production \
  -e APP_DEBUG=false \
  -e APP_KEY="base64:your_app_key" \
  -e APP_URL="http://localhost:10000" \
  -e DB_CONNECTION=mysql \
  -e DB_HOST="your_db_host" \
  -e DB_PORT=3306 \
  -e DB_DATABASE="db_manajemen_warga" \
  -e DB_USERNAME="your_db_username" \
  -e DB_PASSWORD="your_db_password" \
  -e MYSQL_ATTR_SSL_CA="" \
  -e RUN_SEEDER=true \
  manajemen-data-warga-api
```

> Untuk koneksi database cloud yang mewajibkan TLS (seperti TiDB Cloud), isi `MYSQL_ATTR_SSL_CA=/etc/ssl/certs/ca-certificates.crt` dan sesuaikan `DB_PORT` sesuai layanan database Anda.

### 3. Setup Frontend Flutter

```bash
cd frontend
flutter pub get
flutter analyze
flutter run
```

#### Cara Mengubah `baseUrl` API
1. **Langsung di Aplikasi (Direkomendasikan):** Pada halaman **Login**, tekan tombol **"URL Server"** di bagian bawah layar, masukkan alamat API (misal `http://192.168.1.10:8000/api` untuk HP fisik dalam satu jaringan Wi-Fi, atau `http://10.0.2.2:8000/api` untuk Android Emulator), lalu tekan **Simpan**. Konfigurasi tersimpan otomatis di `SharedPreferences`.
2. **Mengubah Default di Kode:** Edit konstanta `AppConstants.defaultBaseUrl` pada [`frontend/lib/core/constants/app_constants.dart`](frontend/lib/core/constants/app_constants.dart).

---

## Akun Dummy Pengujian (Seeder)

Menjalankan `php artisan db:seed` (bersifat idempotent) akan membuat **2 akun demo**, **6 Kartu Keluarga dummy** (5 KK berpenghuni + 1 KK kosong `3175000000000006` untuk pengujian hapus KK), dan **15 Warga dummy** (8 Laki-laki, 7 Perempuan; 11 Aktif, 2 Pindah, 2 Meninggal).

| Role | Nama | Email | Password | Hak Akses |
| --- | --- | --- | --- | --- |
| `admin` | Admin Efea | `admin@efea.test` | `password` | Penuh (Create, Read, Update, Delete KK & Warga, Export PDF) |
| `petugas` | Petugas Efea | `petugas@efea.test` | `password` | Operasional (Create, Read, Update, Export PDF; **tidak dapat Delete**) |

> Pada halaman Login Flutter juga tersedia tombol isi cepat **Admin** dan **Petugas** untuk mempermudah pengujian RBAC.

---

## Catatan Deployment

Konfigurasi containerization (`backend/Dockerfile`, `backend/docker/entrypoint.sh`, `backend/.dockerignore`, dukungan `MYSQL_ATTR_SSL_CA`, `trustProxies`, dan `URL::forceScheme('https')` pada mode produksi) telah disiapkan agar backend siap di-deploy ke layanan PaaS seperti Render maupun Docker host lainnya. Namun, **deployment ke cloud (yang bersifat opsional) tidak dilakukan secara live** karena keterbatasan verifikasi kartu internasional pada layanan PaaS free tier, sehingga prioritas difokuskan pada stabilitas seluruh fitur inti, automated testing, dan kelengkapan dokumentasi teknis dalam tenggat waktu 2–3 hari.

---

## Screenshot Aplikasi

> Letakkan tangkapan layar aplikasi di folder `docs/screenshots/` sesuai nama file di bawah ini.

| Halaman | Preview |
| --- | --- |
| Login | ![Halaman Login](docs/screenshots/01-login.png) |
| Dashboard & Statistik | ![Halaman Dashboard](docs/screenshots/02-dashboard.png) |
| Daftar Kartu Keluarga | ![Daftar Kartu Keluarga](docs/screenshots/03-kk-list.png) |
| Detail & Form Kartu Keluarga | ![Detail Kartu Keluarga](docs/screenshots/04-kk-detail.png) |
| Daftar Warga & Filter | ![Daftar Warga](docs/screenshots/05-warga-list.png) |
| Detail Warga & Preview Foto | ![Detail Warga](docs/screenshots/06-warga-detail.png) |
| Form Tambah/Edit Warga | ![Form Warga](docs/screenshots/07-warga-form.png) |
| Hasil Export PDF | ![Export PDF](docs/screenshots/08-export-pdf.png) |

---

## Video Demo

- **Link Video Demo Aplikasi:** `[Tambahkan tautan Google Drive / YouTube / Loom demo aplikasi di sini]`

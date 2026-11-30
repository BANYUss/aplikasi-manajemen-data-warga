# SPEC.md — Aplikasi Manajemen Data Warga
**Acuan Resmi:** Technical Test Rekrutmen Mahasiswa PKL / Magang — PT Efea Inovasi Solusi

## 1. Informasi Project & Ketentuan Teknis (Bagian 1, 5, 6, 8)
- **Nama Project:** Aplikasi Manajemen Data Warga
- **Platform:** Mobile Application (Android)
- **Frontend:** Flutter (Feature-based Clean Structure, State Management: `provider`, HTTP Client: `dio`)
- **Backend:** Laravel REST API (Controller -> Service Layer -> Eloquent Model, FormRequest Validation, API Resource, Consistent JSON Response)
- **Database:** MySQL (Relational Database dengan Eloquent & Migration)
- **Version Control:** Git (Conventional Commits yang rapi per fitur)
- **Kebijakan Data (Bagian 8):** Wajib menggunakan **data dummy** (contoh NIK/No. KK 16 digit: `3175000000000001`). Dilarang keras menggunakan NIK, Nomor KK, atau data pribadi penduduk asli.

## 2. Struktur Folder Repository
```text
aplikasi-manajemen-data-warga/
├── backend/          # Laravel REST API
├── frontend/         # Flutter Mobile App
├── docs/             # ERD, Dokumentasi API, Screenshot Aplikasi
├── SPEC.md           # Kontrak Spesifikasi Utama
└── README.md         # Panduan Setup, Penjelasan Arsitektur, Relasi DB & Keputusan Teknis
```

## 3. Skema Database MySQL & Relasi (Bagian 4.A, 4.B, 4.D, 9)

### A. Tabel `users` (Bonus: Authentication, Sanctum & RBAC)
- `id`: bigint unsigned, PK, auto_increment
- `name`: varchar(150), not null
- `email`: varchar(150), unique, not null
- `password`: varchar(255), not null
- `role`: enum('admin', 'petugas'), not null, default 'admin'
- `created_at`, `updated_at`: timestamp

### B. Tabel `kartu_keluargas` (Master Data — Bagian 4.A)
- `id`: bigint unsigned, PK, auto_increment
- `nomor_kk`: varchar(16), unique, not null
- `nama_kepala_keluarga`: varchar(150), not null
- `alamat`: text, not null
- `rt`: varchar(5), not null
- `rw`: varchar(5), not null
- `kelurahan`: varchar(100), not null
- `kecamatan`: varchar(100), not null
- `kota_kabupaten`: varchar(100), not null
- `provinsi`: varchar(100), not null
- `kode_pos`: varchar(10), nullable
- `created_at`, `updated_at`: timestamp

### C. Tabel `wargas` (Transactional Data — Bagian 4.B & Bonus Foto Profil)
- `id`: bigint unsigned, PK, auto_increment
- `kartu_keluarga_id`: bigint unsigned, not null, FK -> `kartu_keluargas(id)` ON UPDATE CASCADE ON DELETE RESTRICT
- `nik`: varchar(16), unique, not null
- `nama_lengkap`: varchar(150), not null
- `hubungan_keluarga`: varchar(50), not null (Pilihan: `Kepala Keluarga`, `Istri`, `Anak`, `Lainnya`)
- `jenis_kelamin`: enum('Laki-laki', 'Perempuan'), not null
- `tempat_lahir`: varchar(100), not null
- `tanggal_lahir`: date, not null
- `agama`: varchar(50), not null
- `status_perkawinan`: varchar(50), not null
- `pendidikan`: varchar(50), not null
- `pekerjaan`: varchar(100), not null
- `no_telepon`: varchar(20), nullable
- `status_warga`: enum('Aktif', 'Pindah', 'Meninggal'), not null, default 'Aktif'
- `tanggal_masuk`: date, not null
- `foto_profil`: varchar(255), nullable
- `created_at`, `updated_at`, `deleted_at`: timestamp (SoftDeletes)

### D. Aturan Relasi Database (Bagian 4.D)
- **One-to-Many (`1:N`):** Satu `KartuKeluarga` memiliki banyak `Warga` (`hasMany`), dan setiap `Warga` terdaftar pada tepat satu `KartuKeluarga` (`belongsTo`).
- **Referential Integrity:** Data warga tidak boleh disimpan tanpa `kartu_keluarga_id` yang valid dan terdaftar di tabel `kartu_keluargas`.
- **Uniqueness:** `nomor_kk` dan `nik` wajib unik di level database (unique index) dan aplikasi.

## 4. Aturan Bisnis & Validasi Ketat (Bagian 4.A, 4.B, 4.E)
1. **Urutan Pengembangan:** Modul Kartu Keluarga dikembangkan terlebih dahulu sebagai master data sebelum Modul Data Warga.
2. **Penghapusan Kartu Keluarga (Bagian 4.A.5):**
   - Pendekatan: **Restrict / Tolak Hapus** apabila Kartu Keluarga masih memiliki data warga aktif (`wargas()->exists()`).
   - Backend wajib mengembalikan HTTP `422 Unprocessable Entity` dengan pesan jelas (contoh: *"Kartu Keluarga tidak dapat dihapus karena masih memiliki X anggota keluarga terdaftar"*).
3. **Penghapusan Data Warga (Bagian 4.B.5):**
   - Menggunakan **Soft Delete** (`deleted_at`) pada model `Warga` untuk menjaga riwayat administrasi kependudukan.
4. **Aturan Form Tambah & Edit Warga (Bagian 4.B.2 & 4.B.4):**
   - Pengguna **tidak dapat** membuka/menambah data warga apabila belum ada satu pun data Kartu Keluarga terdaftar (tampilkan peringatan & arahkan untuk membuat KK dulu).
   - `Nomor KK` wajib dipilih dari dropdown/picker daftar KK terdaftar (dilarang input teks bebas).
   - Setelah KK dipilih pada form, UI wajib menampilkan card preview informasi KK terkait (`Nama Kepala Keluarga` dan `Alamat`).
   - Edit warga mendukung perubahan referensi `kartu_keluarga_id` ke KK lain yang terdaftar.
5. **Validasi Frontend & Backend (Bagian 4.E):**
   - **Kartu Keluarga:** `nomor_kk` wajib, tepat 16 digit angka (`digits:16`), unik; `nama_kepala_keluarga`, `alamat`, `rt`, `rw`, `kelurahan`, `kecamatan`, `kota_kabupaten`, `provinsi` wajib diisi; `kode_pos` opsional.
   - **Data Warga:** `kartu_keluarga_id` wajib dipilih & valid (`exists:kartu_keluargas,id`); `nik` wajib, tepat 16 digit angka (`digits:16`), unik; `nama_lengkap`, `hubungan_keluarga`, `jenis_kelamin`, `tempat_lahir`, `tanggal_lahir` (format tanggal valid), `agama`, `status_perkawinan`, `pendidikan`, `pekerjaan`, `status_warga`, `tanggal_masuk` wajib diisi; `no_telepon` dan `foto_profil` opsional.
6. **Role-Based Access Control (Bonus Bagian 9):**
   - `admin`: Akses penuh (Create, Read, Update, Delete, Export).
   - `petugas`: Akses operasional (Create, Read, Update, Export), dilarang menghapus data KK maupun Warga (Backend return HTTP `403`, tombol Hapus di Flutter disembunyikan).

## 5. Kontrak REST API (`/api`) (Bagian 5 & 9)
Seluruh response API wajib memakai struktur JSON konsisten:
```json
{
  "status": true,
  "message": "Pesan deskriptif",
  "data": {},
  "meta": null
}
```
- **Auth (Sanctum):**
  - `POST /api/login` (email, password -> return token & user role)
  - `POST /api/logout` (revoke token)
  - `GET /api/me` (profil user login)
- **Dashboard (Bagian 4.C — wajib hitung langsung dari DB, bukan statis):**
  - `GET /api/dashboard` -> `{ total_kk, total_warga, total_laki_laki, total_perempuan, total_aktif, total_pindah, total_meninggal }`
- **Kartu Keluarga (Bagian 4.A):**
  - `GET /api/kartu-keluarga` -> Query: `?search=` (cari berdasarkan `nomor_kk` atau `nama_kepala_keluarga`), `?per_page=10`, `?all=true` (untuk dropdown form warga). Item mengembalikan field KK + `jumlah_anggota` (`withCount('wargas')`).
  - `POST /api/kartu-keluarga` -> Tambah KK baru.
  - `GET /api/kartu-keluarga/{id}` -> Detail KK lengkap beserta array `wargas` (anggota keluarga).
  - `PUT /api/kartu-keluarga/{id}` -> Update data KK.
  - `DELETE /api/kartu-keluarga/{id}` -> Hapus KK (hanya `admin`, ditolak `422` jika masih ada warga).
- **Data Warga (Bagian 4.B):**
  - `GET /api/warga` -> Query: `?search=` (cari berdasarkan `nik` atau `nama_lengkap`), `?jenis_kelamin=`, `?status_warga=`, `?kartu_keluarga_id=`, `?per_page=10`. Eager load `kartuKeluarga`.
  - `POST /api/warga` -> Tambah Warga (mendukung `multipart/form-data` untuk `foto_profil`).
  - `GET /api/warga/{id}` -> Detail Warga lengkap beserta object `kartu_keluarga`.
  - `POST /api/warga/{id}` (dengan `_method=PUT`) / `PUT /api/warga/{id}` -> Update Warga & referensi KK.
  - `DELETE /api/warga/{id}` -> Soft delete Warga (hanya `admin`).
  - `GET /api/warga/export/pdf` -> Download laporan daftar warga format PDF (mendukung filter aktif).
- **Dokumentasi OpenAPI (Bonus Bagian 9):**
  - `/docs/api` via `dedoc/scramble`.

## 6. Spesifikasi Halaman Frontend Flutter (Bagian 6, 7 & 9)
Aplikasi minimal memiliki **10 halaman** (9 halaman wajib dokumen + 1 halaman Login):
1. **Halaman Login:** Input email & password, simpan token Sanctum, tombol isi cepat akun demo (`admin` / `petugas`) untuk mempermudah pengujian.
2. **Dashboard / Summary Data:** Menampilkan 7 kartu ringkasan wajib (`Total KK`, `Total Warga`, `Laki-laki`, `Perempuan`, `Aktif`, `Pindah`, `Meninggal`) + Grafik visual (`fl_chart`) komposisi Jenis Kelamin & Status Warga.
3. **Daftar Kartu Keluarga:** Menampilkan `Nomor KK`, `Nama Kepala Keluarga`, `Alamat`, `RT/RW`, `Jumlah anggota keluarga`. Fitur: Search (`Nomor KK` / `Nama Kepala Keluarga`), buka Detail, Tambah, Edit, Hapus (dengan dialog konfirmasi).
4. **Detail Kartu Keluarga:** Menampilkan seluruh field KK (`Nomor KK`, `Nama Kepala Keluarga`, `Alamat lengkap`, `RT/RW`, `Kelurahan`, `Kecamatan`, `Kota/Kabupaten`, `Provinsi`, `Kode Pos`) + daftar anggota keluarga terdaftar pada KK tersebut.
5. **Form Tambah Kartu Keluarga:** Validasi input 16 digit Nomor KK & field wajib.
6. **Form Edit Kartu Keluarga:** Pre-fill data KK yang dipilih.
7. **Daftar Warga:** Menampilkan `NIK`, `Nama lengkap`, `Jenis kelamin`, `Nomor KK`, `Nama Kepala Keluarga`, `Alamat`, `RT/RW`, `Status warga`. Fitur: Search (`NIK` / `Nama`), Filter (`Jenis Kelamin`, `Status Warga`, `Nomor KK`), Pagination / Load More, tombol Export PDF, aksi Detail, Tambah, Edit, Hapus (dengan dialog konfirmasi).
8. **Detail Warga:** Menampilkan foto profil (atau avatar default), `NIK`, `Nama lengkap`, `Hubungan dalam keluarga`, `Jenis kelamin`, `Tempat dan tanggal lahir`, `Agama`, `Status perkawinan`, `Pendidikan`, `Pekerjaan`, `Nomor telepon`, `Status warga`, `Tanggal masuk`, serta info KK (`Nomor KK`, `Nama Kepala Keluarga`, `Alamat`, `RT/RW`).
9. **Form Tambah Warga:** Blokir jika data KK kosong; Dropdown/Modal Picker KK terdaftar; tampilkan box info `Nama Kepala Keluarga` & `Alamat` setelah KK dipilih; picker tanggal lahir & tanggal masuk; picker foto profil opsional.
10. **Form Edit Warga:** Pre-fill seluruh data warga, mendukung penggantian KK tujuan & pembaruan foto profil.

**Standar UX Wajib di Semua Halaman Data:**
- Loading indicator saat memuat data.
- Empty state informatif saat data kosong.
- Error state dengan pesan jelas dan tombol **Coba Lagi (Retry)**.
- Dialog konfirmasi sebelum menghapus data KK maupun Warga.

## 7. Deliverables & Dokumentasi Wajib (Bagian 10 & 13)
- `backend/tests/Feature/`: Automated API/Feature tests untuk validasi KK/Warga, relasi, tolak hapus KK berpenghuni, RBAC, dan perhitungan Dashboard.
- `docs/ERD.md`: Diagram ERD (Mermaid) & penjelasan struktur tabel serta relasi `kartu_keluargas` dan `wargas`.
- `docs/API_DOCUMENTATION.md`: Ringkasan daftar endpoint, parameter request, dan contoh response JSON.
- `README.md`: Penjelasan arsitektur aplikasi, alasan pemilihan pendekatan hapus KK (Restrict) & hapus Warga (Soft Delete), daftar akun login dummy, serta langkah menjalankan backend Laravel dan frontend Flutter dari awal.
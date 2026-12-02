# Entity Relationship Diagram (ERD) — Aplikasi Manajemen Data Warga

Dokumen ini mendokumentasikan skema basis data aktual berdasarkan file migrasi Laravel di `backend/database/migrations/` serta relasi model Eloquent di `backend/app/Models/`.

> **Catatan Kebijakan Data:** Seluruh data yang digunakan pada seeder maupun pengujian menggunakan **100% data dummy** (contoh NIK/Nomor KK 16 digit: `3175000000000001`).

---

## 1. Diagram ERD (Mermaid)

```mermaid
erDiagram
    users {
        bigint id PK "AUTO_INCREMENT"
        varchar name "NOT NULL, max 150"
        varchar email UK "NOT NULL, UNIQUE, max 150"
        timestamp email_verified_at "NULLABLE"
        varchar password "NOT NULL, bcrypt hash"
        enum role "NOT NULL, admin | petugas, default admin"
        varchar remember_token "NULLABLE, max 100"
        timestamp created_at "NULLABLE"
        timestamp updated_at "NULLABLE"
    }

    personal_access_tokens {
        bigint id PK "AUTO_INCREMENT"
        varchar tokenable_type "NOT NULL, morph index"
        bigint tokenable_id "NOT NULL, morph index -> users.id"
        text name "NOT NULL"
        varchar token UK "NOT NULL, UNIQUE, max 64"
        text abilities "NULLABLE"
        timestamp last_used_at "NULLABLE"
        timestamp expires_at "NULLABLE, indexed"
        timestamp created_at "NULLABLE"
        timestamp updated_at "NULLABLE"
    }

    kartu_keluargas {
        bigint id PK "AUTO_INCREMENT"
        varchar nomor_kk "NOT NULL, 16 digit, indexed, unique aktif"
        varchar nama_kepala_keluarga "NOT NULL, max 150"
        text alamat "NOT NULL"
        varchar rt "NOT NULL, max 5"
        varchar rw "NOT NULL, max 5"
        varchar kelurahan "NOT NULL, max 100"
        varchar kecamatan "NOT NULL, max 100"
        varchar kota_kabupaten "NOT NULL, max 100"
        varchar provinsi "NOT NULL, max 100"
        varchar kode_pos "NULLABLE, max 10"
        timestamp created_at "NULLABLE"
        timestamp updated_at "NULLABLE"
        timestamp deleted_at "NULLABLE, SoftDeletes"
    }

    wargas {
        bigint id PK "AUTO_INCREMENT"
        bigint kartu_keluarga_id FK "NOT NULL -> kartu_keluargas.id"
        varchar nik UK "NOT NULL, UNIQUE, 16 digit"
        varchar nama_lengkap "NOT NULL, max 150"
        varchar hubungan_keluarga "NOT NULL, max 50"
        enum jenis_kelamin "NOT NULL, Laki-laki | Perempuan, indexed"
        varchar tempat_lahir "NOT NULL, max 100"
        date tanggal_lahir "NOT NULL"
        varchar agama "NOT NULL, max 50"
        varchar status_perkawinan "NOT NULL, max 50"
        varchar pendidikan "NOT NULL, max 50"
        varchar pekerjaan "NOT NULL, max 100"
        varchar no_telepon "NULLABLE, max 20"
        enum status_warga "NOT NULL, Aktif | Pindah | Meninggal, indexed"
        date tanggal_masuk "NOT NULL"
        varchar foto_profil "NULLABLE, max 255"
        timestamp created_at "NULLABLE"
        timestamp updated_at "NULLABLE"
        timestamp deleted_at "NULLABLE, SoftDeletes"
    }

    activity_logs {
        bigint id PK "AUTO_INCREMENT"
        bigint user_id FK "NULLABLE -> users.id, ON DELETE SET NULL"
        varchar action "NOT NULL, created | updated | deleted"
        varchar entity_type "NOT NULL, kartu_keluarga | warga"
        bigint entity_id "NOT NULL, composite index"
        varchar description "NOT NULL, max 255"
        timestamp created_at "NOT NULL, default CURRENT_TIMESTAMP, indexed"
    }

    kartu_keluargas ||--o{ wargas : "memiliki (1:N)"
    users ||--o{ personal_access_tokens : "memiliki token (1:N)"
    users |o--o{ activity_logs : "mencatat aktivitas (1:N)"
```

---

## 2. Detail Struktur Tabel Utama

### A. `users`
- **Migrasi:** `0001_01_01_000000_create_users_table.php` & `2026_11_30_080001_add_role_to_users_table.php`
- **Fungsi:** Menyimpan akun pengguna sistem beserta peran RBAC (`admin` atau `petugas`).
- **Constraint:** `email` bersifat `UNIQUE` (maks. 150 karakter); `role` bertipe `ENUM('admin', 'petugas')` dengan nilai default `'admin'`.

### B. `personal_access_tokens`
- **Migrasi:** `2026_11_30_075839_create_personal_access_tokens_table.php`
- **Fungsi:** Tabel bawaan Laravel Sanctum untuk menyimpan Bearer Token autentikasi API secara polimorfik (`tokenable_type`, `tokenable_id` merujuk ke `users.id`).
- **Constraint:** `token` bersifat `UNIQUE` (64 karakter); `expires_at` terindeks.

### C. `kartu_keluargas` (Master Data)
- **Migrasi:** `2026_11_30_080002_create_kartu_keluargas_table.php` & `2026_12_02_000001_add_soft_deletes_to_kartu_keluargas_table.php`
- **Fungsi:** Master data Kartu Keluarga yang wajib tersedia sebelum data warga dapat didaftarkan.
- **Kolom Khusus:**
  - `nomor_kk`: `VARCHAR(16)`, terindeks (`kartu_keluargas_nomor_kk_index`). Keunikan data aktif dijaga di layer aplikasi melalui `Rule::unique('kartu_keluargas', 'nomor_kk')->withoutTrashed()`, sehingga Nomor KK yang sudah di-soft-delete dapat didaftarkan ulang bila diperlukan.
  - `kode_pos`: `VARCHAR(10)`, opsional (`NULLABLE`).
  - `deleted_at`: `TIMESTAMP NULLABLE` (`SoftDeletes`).

### D. `wargas` (Transactional Data)
- **Migrasi:** `2026_11_30_080003_create_wargas_table.php`
- **Fungsi:** Menyimpan biodata lengkap setiap anggota penduduk yang terhubung ke satu Kartu Keluarga.
- **Kolom & Constraint:**
  - `kartu_keluarga_id`: `BIGINT UNSIGNED NOT NULL`, Foreign Key ke `kartu_keluargas(id)` dengan `ON UPDATE CASCADE` dan `ON DELETE RESTRICT`.
  - `nik`: `VARCHAR(16)`, `UNIQUE` di level database dan divalidasi tepat 16 digit angka (`digits:16`) di aplikasi.
  - `hubungan_keluarga`: `VARCHAR(50)` (pilihan aplikasi: `Kepala Keluarga`, `Istri`, `Anak`, `Lainnya`).
  - `jenis_kelamin`: `ENUM('Laki-laki', 'Perempuan')`, terindeks untuk mempercepat filter dan agregasi dashboard.
  - `status_warga`: `ENUM('Aktif', 'Pindah', 'Meninggal')`, default `'Aktif'`, terindeks untuk filter dan grafik statistik.
  - `no_telepon` (`VARCHAR(20)`) dan `foto_profil` (`VARCHAR(255)`, path relatif di disk `public`) bersifat opsional (`NULLABLE`).
  - `deleted_at`: `TIMESTAMP NULLABLE` (`SoftDeletes`) untuk menjaga riwayat administrasi kependudukan.

### E. `activity_logs` (Audit Log)
- **Migrasi:** `2026_12_02_000002_create_activity_logs_table.php`
- **Fungsi:** Mencatat otomatis setiap aksi mutasi (`created`, `updated`, `deleted`) pada entitas `kartu_keluarga` maupun `warga`.
- **Kolom & Constraint:**
  - `user_id`: `BIGINT UNSIGNED NULLABLE`, Foreign Key ke `users(id)` dengan `ON DELETE SET NULL`.
  - `action`: `VARCHAR(20)` (`created`, `updated`, `deleted`).
  - `entity_type`: `VARCHAR(50)` (`kartu_keluarga`, `warga`) & `entity_id` (`BIGINT UNSIGNED`) dengan composite index `(entity_type, entity_id)`.
  - `created_at`: `TIMESTAMP` terindeks untuk pengurutan kronologis aktivitas terbaru.

> **Tabel Pendukung Laravel:** Selain tabel domain di atas, migrasi standar Laravel juga membuat tabel infrastruktur `password_reset_tokens`, `sessions`, `cache`, `cache_locks`, `jobs`, `job_batches`, dan `failed_jobs`.

---

## 3. Penjelasan Relasi & Konsistensi Data

1. **Relasi One-to-Many (`1:N`) — `kartu_keluargas` -> `wargas`**
   - Satu `KartuKeluarga` dapat memiliki nol atau banyak `Warga` (`KartuKeluarga::wargas()` -> `hasMany`).
   - Setiap `Warga` wajib terdaftar pada tepat satu `KartuKeluarga` yang masih aktif (`Warga::kartuKeluarga()` -> `belongsTo`, divalidasi dengan `Rule::exists('kartu_keluargas', 'id')->withoutTrashed()`).
   - Perubahan KK tujuan pada halaman Edit Warga didukung dengan memperbarui kolom `kartu_keluarga_id` ke ID Kartu Keluarga aktif lainnya.

2. **Keunikan Identitas (`nik` & `nomor_kk`)**
   - `wargas.nik` memiliki **unique index** langsung di MySQL serta validasi `digits:16` dan `Rule::unique('wargas', 'nik')` (dengan `->ignore($id)` saat update).
   - `kartu_keluargas.nomor_kk` memiliki index di MySQL dan validasi `digits:16` serta `Rule::unique('kartu_keluargas', 'nomor_kk')->withoutTrashed()` (dengan `->ignore($id)` saat update), selaras dengan penerapan `SoftDeletes`.

3. **Penanganan Konsistensi Data saat Hapus Kartu Keluarga & Hapus Warga**
   - **Hapus Warga (Soft Delete):** Menghapus warga melalui `DELETE /api/warga/{id}` mengisi kolom `deleted_at` agar riwayat kependudukan tetap tersimpan, sementara warga terhapus otomatis tidak dihitung dalam daftar aktif maupun ringkasan metrik Dashboard.
   - **Hapus Kartu Keluarga (Restrict pada Anggota Aktif + Soft Delete):**
     - Di level database, foreign key `wargas.kartu_keluarga_id` memakai `ON DELETE RESTRICT` untuk mencegah hard-delete yang memutus integritas referensial.
     - Di level service (`KartuKeluargaService::delete`), sistem memeriksa jumlah anggota aktif (`$kartuKeluarga->wargas()->count()`). Jika masih lebih dari `0`, penghapusan **ditolak dengan HTTP `422 Unprocessable Entity`** dan pesan deskriptif (*"Kartu Keluarga tidak dapat dihapus karena masih memiliki X anggota keluarga terdaftar."*).
     - Apabila seluruh anggota aktif pada KK tersebut sudah dihapus (`0` anggota aktif), Admin diizinkan menghapus KK melalui **Soft Delete** (`deleted_at`). Pendekatan ini menjaga agar KK yang sudah kosong tetap dapat dibersihkan dari daftar aktif tanpa bentrok foreign key MySQL dengan arsip warga yang sudah di-soft-delete.
   - **Pencatatan Audit Atomik:** Seluruh operasi `create`, `update`, dan `delete` pada `KartuKeluargaService` dan `WargaService` dibungkus dalam `DB::transaction(...)` bersama pencatatan `ActivityLog` (serta pembersihan file foto bila transaksi gagal), sehingga data utama dan log aktivitas selalu konsisten.

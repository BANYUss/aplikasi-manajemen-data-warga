# Dokumentasi REST API — Aplikasi Manajemen Data Warga

Dokumen ini merupakan spesifikasi aktual seluruh endpoint REST API pada folder `backend/` berdasarkan `backend/routes/api.php`, Controller, FormRequest, API Resource, dan Exception Handler di `backend/bootstrap/app.php`.

---

## 1. Informasi Umum & Autentikasi

- **Base URL (Lokal):** `http://127.0.0.1:8000/api`
- **Base URL (Android Emulator):** `http://10.0.2.2:8000/api`
- **Base URL (Docker):** `http://localhost:10000/api`
- **Dokumentasi OpenAPI Interaktif (Scramble):** `GET /docs/api` (skema JSON di `GET /docs/api.json`)
- **Health Check:** `GET /up`

### Format Autentikasi
Semua endpoint (kecuali `POST /api/login`) dilindungi middleware `auth:sanctum` dan wajib mengirimkan header berikut:

```http
Accept: application/json
Authorization: Bearer <your_sanctum_token>
```

Untuk request body JSON tambahkan `Content-Type: application/json`, sedangkan untuk upload foto profil warga gunakan `Content-Type: multipart/form-data`.

### Hak Akses Role (RBAC)
- **`admin`**: Akses penuh seluruh endpoint (`GET`, `POST`, `PUT`, `DELETE`, Export PDF, Activity Logs).
- **`petugas`**: Akses operasional (`GET`, `POST`, `PUT`, Export PDF, Activity Logs), **ditolak (`403 Forbidden`)** pada endpoint `DELETE /api/kartu-keluarga/{id}` dan `DELETE /api/warga/{id}`.

---

## 2. Format Response Standar

Seluruh response JSON mengikuti struktur konsisten melalui trait `App\Traits\ApiResponse`:

### A. Sukses (Single Resource / Aksi)
```json
{
  "status": true,
  "message": "Pesan deskriptif",
  "data": {},
  "meta": null
}
```

### B. Sukses Terpaginasi
```json
{
  "status": true,
  "message": "Daftar data berhasil diambil.",
  "data": [],
  "meta": {
    "current_page": 1,
    "last_page": 2,
    "per_page": 10,
    "total": 15,
    "from": 1,
    "to": 10
  }
}
```

### C. Error Validasi (`422 Unprocessable Entity`)
```json
{
  "status": false,
  "message": "Validasi gagal. Periksa kembali data yang dikirim.",
  "data": {
    "nik": [
      "NIK harus terdiri dari tepat 16 digit angka."
    ]
  },
  "meta": null
}
```

### D. Error Aturan Bisnis / Auth / RBAC / Not Found
| HTTP Status | Kondisi | Contoh `message` |
| --- | --- | --- |
| `401` | Belum login / token tidak valid / kredensial salah | `"Unauthenticated. Silakan login terlebih dahulu."` |
| `403` | Role tidak memiliki izin (misal `petugas` memanggil `DELETE`) | `"Akses ditolak. Anda tidak memiliki izin untuk melakukan aksi ini."` |
| `404` | Endpoint atau data tidak ditemukan | `"Data atau endpoint tidak ditemukan."` |
| `422` | Aturan bisnis dilanggar (misal hapus KK yang masih punya warga aktif) | `"Kartu Keluarga tidak dapat dihapus karena masih memiliki 4 anggota keluarga terdaftar."` |

---

## 3. Ringkasan Daftar Endpoint

| Modul | Method | Endpoint | Akses Role | Deskripsi |
| --- | --- | --- | --- | --- |
| Auth | `POST` | `/api/login` | Publik | Login & mendapatkan Bearer Token Sanctum |
| Auth | `POST` | `/api/logout` | `admin`, `petugas` | Mencabut (revoke) token sesi aktif |
| Auth | `GET` | `/api/me` | `admin`, `petugas` | Mengambil profil user yang sedang login |
| Dashboard | `GET` | `/api/dashboard` | `admin`, `petugas` | Ringkasan statistik aktual + 8 aktivitas terbaru |
| Dashboard | `GET` | `/api/dashboard/summary` | `admin`, `petugas` | Alias untuk `GET /api/dashboard` |
| Audit Log | `GET` | `/api/activity-logs` | `admin`, `petugas` | Daftar riwayat aktivitas CRUD (terpaginasi) |
| Kartu Keluarga | `GET` | `/api/kartu-keluarga` | `admin`, `petugas` | Daftar KK (search, pagination, atau `all=true`) |
| Kartu Keluarga | `POST` | `/api/kartu-keluarga` | `admin`, `petugas` | Menambahkan data Kartu Keluarga baru |
| Kartu Keluarga | `GET` | `/api/kartu-keluarga/{kartu_keluarga}` | `admin`, `petugas` | Detail lengkap KK beserta daftar `wargas` |
| Kartu Keluarga | `PUT` | `/api/kartu-keluarga/{kartu_keluarga}` | `admin`, `petugas` | Memperbarui data Kartu Keluarga |
| Kartu Keluarga | `DELETE` | `/api/kartu-keluarga/{kartu_keluarga}` | **`admin`** | Soft delete KK (ditolak `422` jika masih ada warga aktif) |
| Data Warga | `GET` | `/api/warga` | `admin`, `petugas` | Daftar warga (search, filter, pagination) |
| Data Warga | `POST` | `/api/warga` | `admin`, `petugas` | Tambah warga (mendukung `multipart/form-data` untuk foto) |
| Data Warga | `GET` | `/api/warga/{warga}` | `admin`, `petugas` | Detail lengkap warga beserta objek `kartu_keluarga` |
| Data Warga | `PUT` / `POST` (`_method=PUT`) | `/api/warga/{warga}` | `admin`, `petugas` | Update warga, ganti KK tujuan, & unggah foto baru |
| Data Warga | `DELETE` | `/api/warga/{warga}` | **`admin`** | Soft delete data warga |
| Data Warga | `GET` | `/api/warga/export/pdf` | `admin`, `petugas` | Unduh laporan daftar warga format PDF (mengikuti filter aktif) |

---

## 4. Detail Endpoint per Modul

### Modul 1 — Autentikasi (Auth)

#### 1.1 Login
- **Endpoint:** `POST /api/login`
- **Akses:** Publik
- **Request Body (`application/json`):**
```json
{
  "email": "admin@efea.test",
  "password": "your_password"
}
```
- **Response (`200 OK`):**
```json
{
  "status": true,
  "message": "Login berhasil.",
  "data": {
    "token": "1|your_sanctum_plain_text_token",
    "token_type": "Bearer",
    "user": {
      "id": 1,
      "name": "Admin Efea",
      "email": "admin@efea.test",
      "role": "admin",
      "created_at": "2026-11-30T08:00:00.000000Z",
      "updated_at": "2026-11-30T08:00:00.000000Z"
    }
  },
  "meta": null
}
```

#### 1.2 Profil Pengguna Aktif
- **Endpoint:** `GET /api/me`
- **Akses:** `admin`, `petugas`
- **Response (`200 OK`):**
```json
{
  "status": true,
  "message": "Profil pengguna berhasil diambil.",
  "data": {
    "id": 1,
    "name": "Admin Efea",
    "email": "admin@efea.test",
    "role": "admin",
    "created_at": "2026-11-30T08:00:00.000000Z",
    "updated_at": "2026-11-30T08:00:00.000000Z"
  },
  "meta": null
}
```

#### 1.3 Logout
- **Endpoint:** `POST /api/logout`
- **Akses:** `admin`, `petugas`
- **Response (`200 OK`):**
```json
{
  "status": true,
  "message": "Logout berhasil.",
  "data": null,
  "meta": null
}
```

---

### Modul 2 — Dashboard & Riwayat Aktivitas (Audit Log)

#### 2.1 Ringkasan Dashboard
- **Endpoint:** `GET /api/dashboard` *(atau alias `GET /api/dashboard/summary`)*
- **Akses:** `admin`, `petugas`
- **Catatan:** Seluruh angka dihitung langsung dari database (mengabaikan record yang sudah di-soft-delete), ditambah 8 log aktivitas terbaru (`recent_activities`).
- **Response (`200 OK`):**
```json
{
  "status": true,
  "message": "Data ringkasan dashboard berhasil diambil.",
  "data": {
    "total_kk": 6,
    "total_warga": 15,
    "total_laki_laki": 8,
    "total_perempuan": 7,
    "total_aktif": 11,
    "total_pindah": 2,
    "total_meninggal": 2,
    "recent_activities": [
      {
        "id": 12,
        "user_id": 1,
        "user_name": "Admin Efea",
        "user_role": "admin",
        "action": "created",
        "entity_type": "warga",
        "entity_id": 16,
        "description": "Menambahkan data warga Andi Wijaya",
        "created_at": "2026-12-02T07:10:00.000000Z"
      }
    ]
  },
  "meta": null
}
```

#### 2.2 Daftar Riwayat Aktivitas (Paginated)
- **Endpoint:** `GET /api/activity-logs`
- **Akses:** `admin`, `petugas`
- **Query Parameters:**
  - `page` *(int, opsional, default `1`)*
  - `per_page` *(int, opsional, default `15`, min `1`, maks `100`)*
- **Response (`200 OK`):**
```json
{
  "status": true,
  "message": "Daftar riwayat aktivitas berhasil diambil.",
  "data": [
    {
      "id": 12,
      "user_id": 1,
      "user_name": "Admin Efea",
      "user_role": "admin",
      "action": "created",
      "entity_type": "warga",
      "entity_id": 16,
      "description": "Menambahkan data warga Andi Wijaya",
      "created_at": "2026-12-02T07:10:00.000000Z"
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 1,
    "per_page": 15,
    "total": 1,
    "from": 1,
    "to": 1
  }
}
```

---

### Modul 3 — Kartu Keluarga (Master Data)

#### 3.1 Daftar Kartu Keluarga
- **Endpoint:** `GET /api/kartu-keluarga`
- **Akses:** `admin`, `petugas`
- **Query Parameters:**
  - `search` *(string, opsional)* — mencari berdasarkan `nomor_kk` atau `nama_kepala_keluarga`
  - `page` *(int, opsional, default `1`)*
  - `per_page` *(int, opsional, default `10`, min `1`, maks `100`)*
  - `all` *(boolean: `true`/`false`, opsional)* — jika `true`, mengembalikan seluruh KK aktif tanpa pagination (diurutkan berdasarkan `nama_kepala_keluarga`) untuk kebutuhan modal picker di Form Warga dan Filter Warga
- **Response (`200 OK` — mode terpaginasi):**
```json
{
  "status": true,
  "message": "Daftar Kartu Keluarga berhasil diambil.",
  "data": [
    {
      "id": 1,
      "nomor_kk": "3175000000000001",
      "nama_kepala_keluarga": "Budi Santoso",
      "alamat": "Jl. Melati Contoh No. 10",
      "rt": "001",
      "rw": "002",
      "kelurahan": "Cempaka Contoh",
      "kecamatan": "Matraman Contoh",
      "kota_kabupaten": "Jakarta Timur",
      "provinsi": "DKI Jakarta",
      "kode_pos": "13110",
      "jumlah_anggota": 4,
      "created_at": "2026-11-30T08:00:00.000000Z",
      "updated_at": "2026-11-30T08:00:00.000000Z"
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 1,
    "per_page": 10,
    "total": 6,
    "from": 1,
    "to": 6
  }
}
```

#### 3.2 Tambah Kartu Keluarga
- **Endpoint:** `POST /api/kartu-keluarga`
- **Akses:** `admin`, `petugas`
- **Validasi:** `nomor_kk` wajib tepat 16 digit angka (`digits:16`) & unik pada data aktif (`withoutTrashed`); `nama_kepala_keluarga` (max 150), `alamat`, `rt` (max 5), `rw` (max 5), `kelurahan` (max 100), `kecamatan` (max 100), `kota_kabupaten` (max 100), `provinsi` (max 100) wajib diisi; `kode_pos` (max 10) opsional.
- **Request Body (`application/json`):**
```json
{
  "nomor_kk": "3175000000000007",
  "nama_kepala_keluarga": "Andi Wijaya",
  "alamat": "Jl. Mawar Contoh No. 12",
  "rt": "003",
  "rw": "004",
  "kelurahan": "Cempaka Contoh",
  "kecamatan": "Matraman Contoh",
  "kota_kabupaten": "Jakarta Timur",
  "provinsi": "DKI Jakarta",
  "kode_pos": "13110"
}
```
- **Response (`201 Created`):**
```json
{
  "status": true,
  "message": "Data Kartu Keluarga berhasil ditambahkan.",
  "data": {
    "id": 7,
    "nomor_kk": "3175000000000007",
    "nama_kepala_keluarga": "Andi Wijaya",
    "alamat": "Jl. Mawar Contoh No. 12",
    "rt": "003",
    "rw": "004",
    "kelurahan": "Cempaka Contoh",
    "kecamatan": "Matraman Contoh",
    "kota_kabupaten": "Jakarta Timur",
    "provinsi": "DKI Jakarta",
    "kode_pos": "13110",
    "jumlah_anggota": 0,
    "created_at": "2026-12-02T07:15:00.000000Z",
    "updated_at": "2026-12-02T07:15:00.000000Z"
  },
  "meta": null
}
```

#### 3.3 Detail Kartu Keluarga
- **Endpoint:** `GET /api/kartu-keluarga/{kartu_keluarga}`
- **Akses:** `admin`, `petugas`
- **Response (`200 OK`):** Mengembalikan seluruh field Kartu Keluarga, `jumlah_anggota`, beserta array `wargas` (daftar anggota keluarga aktif pada KK tersebut).
```json
{
  "status": true,
  "message": "Detail Kartu Keluarga berhasil diambil.",
  "data": {
    "id": 1,
    "nomor_kk": "3175000000000001",
    "nama_kepala_keluarga": "Budi Santoso",
    "alamat": "Jl. Melati Contoh No. 10",
    "rt": "001",
    "rw": "002",
    "kelurahan": "Cempaka Contoh",
    "kecamatan": "Matraman Contoh",
    "kota_kabupaten": "Jakarta Timur",
    "provinsi": "DKI Jakarta",
    "kode_pos": "13110",
    "jumlah_anggota": 1,
    "wargas": [
      {
        "id": 1,
        "kartu_keluarga_id": 1,
        "nik": "3175000000000101",
        "nama_lengkap": "Budi Santoso",
        "hubungan_keluarga": "Kepala Keluarga",
        "jenis_kelamin": "Laki-laki",
        "tempat_lahir": "Jakarta",
        "tanggal_lahir": "1980-05-12",
        "agama": "Islam",
        "status_perkawinan": "Kawin",
        "pendidikan": "S1",
        "pekerjaan": "Karyawan Swasta",
        "no_telepon": "081200000101",
        "status_warga": "Aktif",
        "tanggal_masuk": "2015-01-10",
        "foto_profil": null,
        "foto_profil_url": null,
        "created_at": "2026-11-30T08:00:00.000000Z",
        "updated_at": "2026-11-30T08:00:00.000000Z"
      }
    ],
    "created_at": "2026-11-30T08:00:00.000000Z",
    "updated_at": "2026-11-30T08:00:00.000000Z"
  },
  "meta": null
}
```

#### 3.4 Update Kartu Keluarga
- **Endpoint:** `PUT /api/kartu-keluarga/{kartu_keluarga}`
- **Akses:** `admin`, `petugas`
- **Request Body:** Sama dengan `POST /api/kartu-keluarga` (`nomor_kk` mengabaikan ID record sendiri pada validasi unique).
- **Response (`200 OK`):** `"Data Kartu Keluarga berhasil diperbarui."` beserta objek KK terbaru.

#### 3.5 Hapus Kartu Keluarga
- **Endpoint:** `DELETE /api/kartu-keluarga/{kartu_keluarga}`
- **Akses:** **`admin` saja** (`petugas` mendapat `403 Forbidden`)
- **Aturan Bisnis:** Ditolak `422` jika masih memiliki warga aktif (`wargas()->count() > 0`). Jika 0 anggota aktif, KK di-soft-delete (`deleted_at`).
- **Response Sukses (`200 OK`):**
```json
{
  "status": true,
  "message": "Data Kartu Keluarga berhasil dihapus.",
  "data": null,
  "meta": null
}
```
- **Response Ditolak (`422 Unprocessable Entity`):**
```json
{
  "status": false,
  "message": "Kartu Keluarga tidak dapat dihapus karena masih memiliki 4 anggota keluarga terdaftar.",
  "data": null,
  "meta": null
}
```

---

### Modul 4 — Data Warga (Transactional Data)

#### 4.1 Daftar Data Warga
- **Endpoint:** `GET /api/warga`
- **Akses:** `admin`, `petugas`
- **Query Parameters:**
  - `search` *(string, opsional)* — mencari berdasarkan `nik` atau `nama_lengkap`
  - `jenis_kelamin` *(string, opsional)* — `Laki-laki` atau `Perempuan`
  - `status_warga` *(string, opsional)* — `Aktif`, `Pindah`, atau `Meninggal`
  - `kartu_keluarga_id` *(int, opsional)* — filter berdasarkan ID Kartu Keluarga terdaftar
  - `page` *(int, opsional, default `1`)*
  - `per_page` *(int, opsional, default `10`, min `1`, maks `100`)*
- **Response (`200 OK`):** Setiap item eager-load objek `kartu_keluarga`.
```json
{
  "status": true,
  "message": "Daftar data warga berhasil diambil.",
  "data": [
    {
      "id": 1,
      "kartu_keluarga_id": 1,
      "nik": "3175000000000101",
      "nama_lengkap": "Budi Santoso",
      "hubungan_keluarga": "Kepala Keluarga",
      "jenis_kelamin": "Laki-laki",
      "tempat_lahir": "Jakarta",
      "tanggal_lahir": "1980-05-12",
      "agama": "Islam",
      "status_perkawinan": "Kawin",
      "pendidikan": "S1",
      "pekerjaan": "Karyawan Swasta",
      "no_telepon": "081200000101",
      "status_warga": "Aktif",
      "tanggal_masuk": "2015-01-10",
      "foto_profil": "foto-profil/contoh.jpg",
      "foto_profil_url": "http://127.0.0.1:8000/storage/foto-profil/contoh.jpg",
      "kartu_keluarga": {
        "id": 1,
        "nomor_kk": "3175000000000001",
        "nama_kepala_keluarga": "Budi Santoso",
        "alamat": "Jl. Melati Contoh No. 10",
        "rt": "001",
        "rw": "002",
        "kelurahan": "Cempaka Contoh",
        "kecamatan": "Matraman Contoh",
        "kota_kabupaten": "Jakarta Timur",
        "provinsi": "DKI Jakarta",
        "kode_pos": "13110",
        "created_at": "2026-11-30T08:00:00.000000Z",
        "updated_at": "2026-11-30T08:00:00.000000Z"
      },
      "created_at": "2026-11-30T08:00:00.000000Z",
      "updated_at": "2026-11-30T08:00:00.000000Z"
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 2,
    "per_page": 10,
    "total": 15,
    "from": 1,
    "to": 10
  }
}
```

#### 4.2 Tambah Data Warga
- **Endpoint:** `POST /api/warga`
- **Akses:** `admin`, `petugas`
- **Content-Type:** `application/json` atau `multipart/form-data` *(disarankan `multipart/form-data` jika menyertakan `foto_profil`)*
- **Aturan Validasi:**
  - `kartu_keluarga_id`: wajib, integer, terdaftar pada KK aktif (`exists:kartu_keluargas,id` + `withoutTrashed`)
  - `nik`: wajib, tepat 16 digit angka (`digits:16`), unik pada tabel `wargas`
  - `nama_lengkap`: wajib, string, maks 150
  - `hubungan_keluarga`: wajib, salah satu dari `Kepala Keluarga`, `Istri`, `Anak`, `Lainnya`
  - `jenis_kelamin`: wajib, `Laki-laki` atau `Perempuan`
  - `tempat_lahir`: wajib, string, maks 100
  - `tanggal_lahir`: wajib, format tanggal valid (`YYYY-MM-DD`)
  - `agama`, `status_perkawinan`, `pendidikan`: wajib, string, maks 50
  - `pekerjaan`: wajib, string, maks 100
  - `no_telepon`: opsional, string, maks 20
  - `status_warga`: wajib, salah satu dari `Aktif`, `Pindah`, `Meninggal`
  - `tanggal_masuk`: wajib, format tanggal valid (`YYYY-MM-DD`)
  - `foto_profil`: opsional, file gambar (`jpg`, `jpeg`, `png`, `webp`), maks `2048 KB` (2 MB)
- **Contoh Request Body (`application/json` atau fields `multipart/form-data`):**
```json
{
  "kartu_keluarga_id": 1,
  "nik": "3175000000000116",
  "nama_lengkap": "Bagus Pratama",
  "hubungan_keluarga": "Anak",
  "jenis_kelamin": "Laki-laki",
  "tempat_lahir": "Jakarta",
  "tanggal_lahir": "2002-04-15",
  "agama": "Islam",
  "status_perkawinan": "Belum Kawin",
  "pendidikan": "S1",
  "pekerjaan": "Mahasiswa",
  "no_telepon": "081200000116",
  "status_warga": "Aktif",
  "tanggal_masuk": "2024-01-15"
}
```
- **Response (`201 Created`):** Mengembalikan data warga lengkap beserta `foto_profil_url` dan relasi `kartu_keluarga`.

#### 4.3 Detail Data Warga
- **Endpoint:** `GET /api/warga/{warga}`
- **Akses:** `admin`, `petugas`
- **Response (`200 OK`):** Mengembalikan seluruh atribut warga, `foto_profil_url`, dan objek `kartu_keluarga` terkait.

#### 4.4 Update Data Warga (Termasuk Pindah KK & Ganti Foto)
- **Endpoint:** `PUT /api/warga/{warga}` *(untuk JSON)* atau `POST /api/warga/{warga}` dengan field `_method=PUT` *(untuk `multipart/form-data` saat mengganti `foto_profil`)*
- **Akses:** `admin`, `petugas`
- **Catatan:** Mendukung perubahan `kartu_keluarga_id` ke Kartu Keluarga aktif lain. Jika `foto_profil` baru diunggah, foto lama otomatis dihapus dari storage setelah transaksi database berhasil commit.
- **Response (`200 OK`):** `"Data warga berhasil diperbarui."` beserta objek warga terbaru.

#### 4.5 Hapus Data Warga (Soft Delete)
- **Endpoint:** `DELETE /api/warga/{warga}`
- **Akses:** **`admin` saja** (`petugas` mendapat `403 Forbidden`)
- **Response (`200 OK`):**
```json
{
  "status": true,
  "message": "Data warga berhasil dihapus.",
  "data": null,
  "meta": null
}
```

#### 4.6 Export Laporan Data Warga ke PDF
- **Endpoint:** `GET /api/warga/export/pdf`
- **Akses:** `admin`, `petugas`
- **Query Parameters (opsional — mengikuti filter aktif):**
  - `search`, `jenis_kelamin`, `status_warga`, `kartu_keluarga_id`
- **Response (`200 OK`):**
  - Header `Content-Type: application/pdf`
  - Header `Content-Disposition: attachment; filename="laporan-data-warga-YYYYMMDD-HHMMSS.pdf"`
  - Body berupa binary PDF (A4 landscape) berisi tabel data warga sesuai filter aktif, ringkasan filter, dan waktu cetak WIB.

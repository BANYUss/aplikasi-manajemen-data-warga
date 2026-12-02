<?php

namespace Database\Seeders;

use App\Models\KartuKeluarga;
use App\Models\User;
use App\Models\Warga;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database menggunakan 100% data dummy.
     */
    public function run(): void
    {
        // 1. Akun Demo (Admin & Petugas) — idempotent agar aman dijalankan ulang
        User::query()->firstOrCreate(
            ['email' => 'admin@efea.test'],
            [
                'name' => 'Admin Efea',
                'password' => Hash::make('password'),
                'role' => 'admin',
            ],
        );

        User::query()->firstOrCreate(
            ['email' => 'petugas@efea.test'],
            [
                'name' => 'Petugas Efea',
                'password' => Hash::make('password'),
                'role' => 'petugas',
            ],
        );

        // 2. 6 Kartu Keluarga Dummy (5 KK berpenghuni + 1 KK kosong untuk pengujian hapus KK)
        $kk1 = KartuKeluarga::withTrashed()->firstOrCreate(
            ['nomor_kk' => '3175000000000001'],
            [
                'nama_kepala_keluarga' => 'Budi Santoso',
                'alamat' => 'Jl. Melati Contoh No. 10',
                'rt' => '001',
                'rw' => '002',
                'kelurahan' => 'Cempaka Contoh',
                'kecamatan' => 'Matraman Contoh',
                'kota_kabupaten' => 'Jakarta Timur',
                'provinsi' => 'DKI Jakarta',
                'kode_pos' => '13110',
            ],
        );

        $kk2 = KartuKeluarga::withTrashed()->firstOrCreate(
            ['nomor_kk' => '3175000000000002'],
            [
                'nama_kepala_keluarga' => 'Ahmad Fauzi',
                'alamat' => 'Jl. Kenanga Contoh No. 24',
                'rt' => '002',
                'rw' => '002',
                'kelurahan' => 'Cempaka Contoh',
                'kecamatan' => 'Matraman Contoh',
                'kota_kabupaten' => 'Jakarta Timur',
                'provinsi' => 'DKI Jakarta',
                'kode_pos' => '13110',
            ],
        );

        $kk3 = KartuKeluarga::withTrashed()->firstOrCreate(
            ['nomor_kk' => '3175000000000003'],
            [
                'nama_kepala_keluarga' => 'Hendra Wijaya',
                'alamat' => 'Jl. Flamboyan Contoh No. 7',
                'rt' => '003',
                'rw' => '004',
                'kelurahan' => 'Utan Kayu Contoh',
                'kecamatan' => 'Matraman Contoh',
                'kota_kabupaten' => 'Jakarta Timur',
                'provinsi' => 'DKI Jakarta',
                'kode_pos' => '13120',
            ],
        );

        $kk4 = KartuKeluarga::withTrashed()->firstOrCreate(
            ['nomor_kk' => '3175000000000004'],
            [
                'nama_kepala_keluarga' => 'Dedi Kurniawan',
                'alamat' => 'Jl. Anggrek Contoh Blok B No. 5',
                'rt' => '004',
                'rw' => '005',
                'kelurahan' => 'Rawamangun Contoh',
                'kecamatan' => 'Pulo Gadung Contoh',
                'kota_kabupaten' => 'Jakarta Timur',
                'provinsi' => 'DKI Jakarta',
                'kode_pos' => '13220',
            ],
        );

        $kk5 = KartuKeluarga::withTrashed()->firstOrCreate(
            ['nomor_kk' => '3175000000000005'],
            [
                'nama_kepala_keluarga' => 'Rina Marlina',
                'alamat' => 'Jl. Dahlia Contoh No. 18',
                'rt' => '005',
                'rw' => '003',
                'kelurahan' => 'Kayu Putih Contoh',
                'kecamatan' => 'Pulo Gadung Contoh',
                'kota_kabupaten' => 'Jakarta Timur',
                'provinsi' => 'DKI Jakarta',
                'kode_pos' => '13210',
            ],
        );

        // KK ke-6 sengaja kosong tanpa warga untuk pengujian fitur hapus KK
        KartuKeluarga::withTrashed()->firstOrCreate(
            ['nomor_kk' => '3175000000000006'],
            [
                'nama_kepala_keluarga' => 'Slamet Raharjo',
                'alamat' => 'Jl. Cendana Contoh No. 99',
                'rt' => '006',
                'rw' => '003',
                'kelurahan' => 'Kayu Putih Contoh',
                'kecamatan' => 'Pulo Gadung Contoh',
                'kota_kabupaten' => 'Jakarta Timur',
                'provinsi' => 'DKI Jakarta',
                'kode_pos' => '13210',
            ],
        );

        // 3. 15 Warga Dummy pada 5 KK (8 Laki-laki, 7 Perempuan; 11 Aktif, 2 Pindah, 2 Meninggal)
        $wargas = [
            // KK 1 — 4 Warga
            [
                'kartu_keluarga_id' => $kk1->id,
                'nik' => '3175000000000101',
                'nama_lengkap' => 'Budi Santoso',
                'hubungan_keluarga' => 'Kepala Keluarga',
                'jenis_kelamin' => 'Laki-laki',
                'tempat_lahir' => 'Jakarta',
                'tanggal_lahir' => '1980-05-12',
                'agama' => 'Islam',
                'status_perkawinan' => 'Kawin',
                'pendidikan' => 'S1',
                'pekerjaan' => 'Karyawan Swasta',
                'no_telepon' => '081200000101',
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2015-01-10',
                'foto_profil' => null,
            ],
            [
                'kartu_keluarga_id' => $kk1->id,
                'nik' => '3175000000000102',
                'nama_lengkap' => 'Siti Aminah',
                'hubungan_keluarga' => 'Istri',
                'jenis_kelamin' => 'Perempuan',
                'tempat_lahir' => 'Bandung',
                'tanggal_lahir' => '1983-08-21',
                'agama' => 'Islam',
                'status_perkawinan' => 'Kawin',
                'pendidikan' => 'D3',
                'pekerjaan' => 'Ibu Rumah Tangga',
                'no_telepon' => '081200000102',
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2015-01-10',
                'foto_profil' => null,
            ],
            [
                'kartu_keluarga_id' => $kk1->id,
                'nik' => '3175000000000103',
                'nama_lengkap' => 'Dimas Pratama',
                'hubungan_keluarga' => 'Anak',
                'jenis_kelamin' => 'Laki-laki',
                'tempat_lahir' => 'Jakarta',
                'tanggal_lahir' => '2007-03-14',
                'agama' => 'Islam',
                'status_perkawinan' => 'Belum Kawin',
                'pendidikan' => 'SMA',
                'pekerjaan' => 'Pelajar/Mahasiswa',
                'no_telepon' => '081200000103',
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2015-01-10',
                'foto_profil' => null,
            ],
            [
                'kartu_keluarga_id' => $kk1->id,
                'nik' => '3175000000000104',
                'nama_lengkap' => 'Nadia Putri',
                'hubungan_keluarga' => 'Anak',
                'jenis_kelamin' => 'Perempuan',
                'tempat_lahir' => 'Jakarta',
                'tanggal_lahir' => '2012-11-05',
                'agama' => 'Islam',
                'status_perkawinan' => 'Belum Kawin',
                'pendidikan' => 'SMP',
                'pekerjaan' => 'Pelajar/Mahasiswa',
                'no_telepon' => null,
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2015-01-10',
                'foto_profil' => null,
            ],

            // KK 2 — 3 Warga
            [
                'kartu_keluarga_id' => $kk2->id,
                'nik' => '3175000000000105',
                'nama_lengkap' => 'Ahmad Fauzi',
                'hubungan_keluarga' => 'Kepala Keluarga',
                'jenis_kelamin' => 'Laki-laki',
                'tempat_lahir' => 'Semarang',
                'tanggal_lahir' => '1978-02-19',
                'agama' => 'Islam',
                'status_perkawinan' => 'Kawin',
                'pendidikan' => 'S1',
                'pekerjaan' => 'Wiraswasta',
                'no_telepon' => '081200000105',
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2016-06-01',
                'foto_profil' => null,
            ],
            [
                'kartu_keluarga_id' => $kk2->id,
                'nik' => '3175000000000106',
                'nama_lengkap' => 'Dewi Lestari',
                'hubungan_keluarga' => 'Istri',
                'jenis_kelamin' => 'Perempuan',
                'tempat_lahir' => 'Yogyakarta',
                'tanggal_lahir' => '1981-09-30',
                'agama' => 'Islam',
                'status_perkawinan' => 'Kawin',
                'pendidikan' => 'S1',
                'pekerjaan' => 'Guru',
                'no_telepon' => '081200000106',
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2016-06-01',
                'foto_profil' => null,
            ],
            [
                'kartu_keluarga_id' => $kk2->id,
                'nik' => '3175000000000107',
                'nama_lengkap' => 'Fajar Nugroho',
                'hubungan_keluarga' => 'Anak',
                'jenis_kelamin' => 'Laki-laki',
                'tempat_lahir' => 'Jakarta',
                'tanggal_lahir' => '2001-07-22',
                'agama' => 'Islam',
                'status_perkawinan' => 'Belum Kawin',
                'pendidikan' => 'S1',
                'pekerjaan' => 'Programmer',
                'no_telepon' => '081200000107',
                'status_warga' => 'Pindah',
                'tanggal_masuk' => '2016-06-01',
                'foto_profil' => null,
            ],

            // KK 3 — 3 Warga
            [
                'kartu_keluarga_id' => $kk3->id,
                'nik' => '3175000000000108',
                'nama_lengkap' => 'Hendra Wijaya',
                'hubungan_keluarga' => 'Kepala Keluarga',
                'jenis_kelamin' => 'Laki-laki',
                'tempat_lahir' => 'Surabaya',
                'tanggal_lahir' => '1975-12-03',
                'agama' => 'Kristen',
                'status_perkawinan' => 'Kawin',
                'pendidikan' => 'S2',
                'pekerjaan' => 'Pegawai BUMN',
                'no_telepon' => '081200000108',
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2018-03-15',
                'foto_profil' => null,
            ],
            [
                'kartu_keluarga_id' => $kk3->id,
                'nik' => '3175000000000109',
                'nama_lengkap' => 'Ratna Sari',
                'hubungan_keluarga' => 'Istri',
                'jenis_kelamin' => 'Perempuan',
                'tempat_lahir' => 'Malang',
                'tanggal_lahir' => '1979-04-17',
                'agama' => 'Kristen',
                'status_perkawinan' => 'Kawin',
                'pendidikan' => 'S1',
                'pekerjaan' => 'Akuntan',
                'no_telepon' => '081200000109',
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2018-03-15',
                'foto_profil' => null,
            ],
            [
                'kartu_keluarga_id' => $kk3->id,
                'nik' => '3175000000000110',
                'nama_lengkap' => 'Suyono',
                'hubungan_keluarga' => 'Lainnya',
                'jenis_kelamin' => 'Laki-laki',
                'tempat_lahir' => 'Solo',
                'tanggal_lahir' => '1948-01-25',
                'agama' => 'Kristen',
                'status_perkawinan' => 'Cerai Mati',
                'pendidikan' => 'SMA',
                'pekerjaan' => 'Pensiunan',
                'no_telepon' => null,
                'status_warga' => 'Meninggal',
                'tanggal_masuk' => '2018-03-15',
                'foto_profil' => null,
            ],

            // KK 4 — 3 Warga
            [
                'kartu_keluarga_id' => $kk4->id,
                'nik' => '3175000000000111',
                'nama_lengkap' => 'Dedi Kurniawan',
                'hubungan_keluarga' => 'Kepala Keluarga',
                'jenis_kelamin' => 'Laki-laki',
                'tempat_lahir' => 'Bogor',
                'tanggal_lahir' => '1986-06-08',
                'agama' => 'Islam',
                'status_perkawinan' => 'Kawin',
                'pendidikan' => 'SMA',
                'pekerjaan' => 'Teknisi',
                'no_telepon' => '081200000111',
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2020-02-01',
                'foto_profil' => null,
            ],
            [
                'kartu_keluarga_id' => $kk4->id,
                'nik' => '3175000000000112',
                'nama_lengkap' => 'Yuli Astuti',
                'hubungan_keluarga' => 'Istri',
                'jenis_kelamin' => 'Perempuan',
                'tempat_lahir' => 'Depok',
                'tanggal_lahir' => '1988-10-11',
                'agama' => 'Islam',
                'status_perkawinan' => 'Kawin',
                'pendidikan' => 'D3',
                'pekerjaan' => 'Perawat',
                'no_telepon' => '081200000112',
                'status_warga' => 'Pindah',
                'tanggal_masuk' => '2020-02-01',
                'foto_profil' => null,
            ],
            [
                'kartu_keluarga_id' => $kk4->id,
                'nik' => '3175000000000113',
                'nama_lengkap' => 'Rizky Ramadhan',
                'hubungan_keluarga' => 'Anak',
                'jenis_kelamin' => 'Laki-laki',
                'tempat_lahir' => 'Jakarta',
                'tanggal_lahir' => '2015-07-04',
                'agama' => 'Islam',
                'status_perkawinan' => 'Belum Kawin',
                'pendidikan' => 'SD',
                'pekerjaan' => 'Pelajar/Mahasiswa',
                'no_telepon' => null,
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2020-02-01',
                'foto_profil' => null,
            ],

            // KK 5 — 2 Warga
            [
                'kartu_keluarga_id' => $kk5->id,
                'nik' => '3175000000000114',
                'nama_lengkap' => 'Rina Marlina',
                'hubungan_keluarga' => 'Kepala Keluarga',
                'jenis_kelamin' => 'Perempuan',
                'tempat_lahir' => 'Padang',
                'tanggal_lahir' => '1984-09-16',
                'agama' => 'Islam',
                'status_perkawinan' => 'Cerai Hidup',
                'pendidikan' => 'S1',
                'pekerjaan' => 'Pengusaha Kuliner',
                'no_telepon' => '081200000114',
                'status_warga' => 'Aktif',
                'tanggal_masuk' => '2021-08-12',
                'foto_profil' => null,
            ],
            [
                'kartu_keluarga_id' => $kk5->id,
                'nik' => '3175000000000115',
                'nama_lengkap' => 'Kartini',
                'hubungan_keluarga' => 'Lainnya',
                'jenis_kelamin' => 'Perempuan',
                'tempat_lahir' => 'Bukittinggi',
                'tanggal_lahir' => '1952-04-21',
                'agama' => 'Islam',
                'status_perkawinan' => 'Cerai Mati',
                'pendidikan' => 'SMP',
                'pekerjaan' => 'Ibu Rumah Tangga',
                'no_telepon' => null,
                'status_warga' => 'Meninggal',
                'tanggal_masuk' => '2021-08-12',
                'foto_profil' => null,
            ],
        ];

        foreach ($wargas as $warga) {
            Warga::withTrashed()->firstOrCreate(
                ['nik' => $warga['nik']],
                $warga,
            );
        }
    }
}

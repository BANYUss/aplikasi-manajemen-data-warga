<?php

namespace Tests\Feature;

use App\Models\KartuKeluarga;
use App\Models\User;
use App\Models\Warga;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class DashboardAndExportApiTest extends TestCase
{
    use RefreshDatabase;

    private function seedSampleData(): array
    {
        $kk1 = KartuKeluarga::create([
            'nomor_kk' => '3175000000000301',
            'nama_kepala_keluarga' => 'Hendra Wijaya Dummy',
            'alamat' => 'Jl. Anggrek Dummy No. 11',
            'rt' => '001',
            'rw' => '002',
            'kelurahan' => 'Rawamangun',
            'kecamatan' => 'Pulo Gadung',
            'kota_kabupaten' => 'Jakarta Timur',
            'provinsi' => 'DKI Jakarta',
            'kode_pos' => '13220',
        ]);

        $kk2 = KartuKeluarga::create([
            'nomor_kk' => '3175000000000302',
            'nama_kepala_keluarga' => 'Ratna Sari Dummy',
            'alamat' => 'Jl. Kenanga Dummy No. 22',
            'rt' => '003',
            'rw' => '004',
            'kelurahan' => 'Kayu Putih',
            'kecamatan' => 'Pulo Gadung',
            'kota_kabupaten' => 'Jakarta Timur',
            'provinsi' => 'DKI Jakarta',
            'kode_pos' => '13210',
        ]);

        // 2 Laki-laki (1 Aktif, 1 Pindah), 2 Perempuan (1 Aktif, 1 Meninggal)
        Warga::create([
            'kartu_keluarga_id' => $kk1->id,
            'nik' => '3175000000004001',
            'nama_lengkap' => 'Hendra Wijaya Dummy',
            'hubungan_keluarga' => 'Kepala Keluarga',
            'jenis_kelamin' => 'Laki-laki',
            'tempat_lahir' => 'Jakarta',
            'tanggal_lahir' => '1980-01-10',
            'agama' => 'Islam',
            'status_perkawinan' => 'Kawin',
            'pendidikan' => 'S1',
            'pekerjaan' => 'Wiraswasta',
            'status_warga' => 'Aktif',
            'tanggal_masuk' => '2024-01-01',
        ]);

        Warga::create([
            'kartu_keluarga_id' => $kk1->id,
            'nik' => '3175000000004002',
            'nama_lengkap' => 'Rizky Pratama Dummy',
            'hubungan_keluarga' => 'Anak',
            'jenis_kelamin' => 'Laki-laki',
            'tempat_lahir' => 'Jakarta',
            'tanggal_lahir' => '2004-06-15',
            'agama' => 'Islam',
            'status_perkawinan' => 'Belum Kawin',
            'pendidikan' => 'SMA',
            'pekerjaan' => 'Mahasiswa',
            'status_warga' => 'Pindah',
            'tanggal_masuk' => '2024-01-01',
        ]);

        Warga::create([
            'kartu_keluarga_id' => $kk2->id,
            'nik' => '3175000000004003',
            'nama_lengkap' => 'Ratna Sari Dummy',
            'hubungan_keluarga' => 'Kepala Keluarga',
            'jenis_kelamin' => 'Perempuan',
            'tempat_lahir' => 'Semarang',
            'tanggal_lahir' => '1984-09-20',
            'agama' => 'Kristen',
            'status_perkawinan' => 'Kawin',
            'pendidikan' => 'S1',
            'pekerjaan' => 'Guru',
            'status_warga' => 'Aktif',
            'tanggal_masuk' => '2024-02-01',
        ]);

        Warga::create([
            'kartu_keluarga_id' => $kk2->id,
            'nik' => '3175000000004004',
            'nama_lengkap' => 'Nenek Aminah Dummy',
            'hubungan_keluarga' => 'Lainnya',
            'jenis_kelamin' => 'Perempuan',
            'tempat_lahir' => 'Solo',
            'tanggal_lahir' => '1945-04-05',
            'agama' => 'Islam',
            'status_perkawinan' => 'Cerai Mati',
            'pendidikan' => 'SD',
            'pekerjaan' => 'Pensiunan',
            'status_warga' => 'Meninggal',
            'tanggal_masuk' => '2023-05-01',
        ]);

        // 1 Warga yang di-soft delete (tidak boleh masuk hitungan dashboard)
        $deletedWarga = Warga::create([
            'kartu_keluarga_id' => $kk1->id,
            'nik' => '3175000000004005',
            'nama_lengkap' => 'Warga Terhapus Dummy',
            'hubungan_keluarga' => 'Lainnya',
            'jenis_kelamin' => 'Laki-laki',
            'tempat_lahir' => 'Jakarta',
            'tanggal_lahir' => '1999-02-02',
            'agama' => 'Islam',
            'status_perkawinan' => 'Belum Kawin',
            'pendidikan' => 'SMA',
            'pekerjaan' => 'Pelajar',
            'status_warga' => 'Aktif',
            'tanggal_masuk' => '2024-01-02',
        ]);
        $deletedWarga->delete();

        return [$kk1, $kk2];
    }

    public function test_dashboard_menghitung_jumlah_aktual_dari_database(): void
    {
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));
        $this->seedSampleData();

        $this->getJson('/api/dashboard')
            ->assertStatus(200)
            ->assertJsonPath('status', true)
            ->assertJsonPath('data', [
                'total_kk' => 2,
                'total_warga' => 4,
                'total_laki_laki' => 2,
                'total_perempuan' => 2,
                'total_aktif' => 2,
                'total_pindah' => 1,
                'total_meninggal' => 1,
            ]);
    }

    public function test_export_pdf_mengembalikan_status_200_dan_content_type_application_pdf(): void
    {
        [$kk1] = $this->seedSampleData();

        // Tanpa autentikasi harus ditolak 401
        $this->get('/api/warga/export/pdf', ['Accept' => 'application/json'])
            ->assertStatus(401);

        // Petugas maupun admin diizinkan mengakses export PDF
        Sanctum::actingAs(User::factory()->create(['role' => 'petugas']));

        $response = $this->get('/api/warga/export/pdf');
        $response->assertStatus(200)
            ->assertHeader('content-type', 'application/pdf');
        $this->assertStringStartsWith('%PDF-', $response->getContent());

        // Export PDF dengan seluruh parameter filter aktif
        $filteredResponse = $this->get("/api/warga/export/pdf?search=Hendra&jenis_kelamin=Laki-laki&status_warga=Aktif&kartu_keluarga_id={$kk1->id}");
        $filteredResponse->assertStatus(200)
            ->assertHeader('content-type', 'application/pdf');
        $this->assertStringStartsWith('%PDF-', $filteredResponse->getContent());
    }

    public function test_dokumentasi_openapi_scramble_dapat_diakses(): void
    {
        $this->get('/docs/api')
            ->assertStatus(200);

        $this->get('/docs/api.json')
            ->assertStatus(200)
            ->assertJsonStructure(['openapi', 'info', 'paths']);
    }
}

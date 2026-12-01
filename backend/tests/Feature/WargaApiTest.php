<?php

namespace Tests\Feature;

use App\Models\KartuKeluarga;
use App\Models\User;
use App\Models\Warga;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class WargaApiTest extends TestCase
{
    use RefreshDatabase;

    private function createKk(string $nomorKk, string $kepala): KartuKeluarga
    {
        return KartuKeluarga::create([
            'nomor_kk' => $nomorKk,
            'nama_kepala_keluarga' => $kepala,
            'alamat' => 'Jl. Dummy Kependudukan No. 1',
            'rt' => '001',
            'rw' => '001',
            'kelurahan' => 'Duren Sawit',
            'kecamatan' => 'Duren Sawit',
            'kota_kabupaten' => 'Jakarta Timur',
            'provinsi' => 'DKI Jakarta',
            'kode_pos' => '13440',
        ]);
    }

    private function sampleWargaPayload(int $kkId, array $overrides = []): array
    {
        return array_merge([
            'kartu_keluarga_id' => $kkId,
            'nik' => '3175000000003001',
            'nama_lengkap' => 'Dewi Lestari Dummy',
            'hubungan_keluarga' => 'Istri',
            'jenis_kelamin' => 'Perempuan',
            'tempat_lahir' => 'Surabaya',
            'tanggal_lahir' => '1993-08-17',
            'agama' => 'Islam',
            'status_perkawinan' => 'Kawin',
            'pendidikan' => 'S1',
            'pekerjaan' => 'Akuntan',
            'no_telepon' => '081200000301',
            'status_warga' => 'Aktif',
            'tanggal_masuk' => '2024-03-01',
        ], $overrides);
    }

    public function test_crud_warga_pindah_kk_dan_soft_delete(): void
    {
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $kkAsal = $this->createKk('3175000000000201', 'Kepala Keluarga Asal');
        $kkTujuan = $this->createKk('3175000000000202', 'Kepala Keluarga Tujuan');

        // Create Warga
        $createResponse = $this->postJson('/api/warga', $this->sampleWargaPayload($kkAsal->id));
        $createResponse->assertStatus(201)
            ->assertJsonPath('status', true)
            ->assertJsonPath('data.nik', '3175000000003001')
            ->assertJsonPath('data.kartu_keluarga.nomor_kk', '3175000000000201')
            ->assertJsonPath('data.foto_profil_url', null);

        $wargaId = $createResponse->json('data.id');

        // List dengan search & filter
        $this->getJson("/api/warga?search=Dewi&jenis_kelamin=Perempuan&status_warga=Aktif&kartu_keluarga_id={$kkAsal->id}")
            ->assertStatus(200)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $wargaId);

        // Detail Warga
        $this->getJson("/api/warga/{$wargaId}")
            ->assertStatus(200)
            ->assertJsonPath('data.kartu_keluarga_id', $kkAsal->id)
            ->assertJsonPath('data.kartu_keluarga.id', $kkAsal->id);

        // Edit Warga + Pindah KK ke $kkTujuan
        $this->putJson("/api/warga/{$wargaId}", $this->sampleWargaPayload($kkTujuan->id, [
            'nama_lengkap' => 'Dewi Lestari Pindah KK',
            'hubungan_keluarga' => 'Kepala Keluarga',
            'status_warga' => 'Pindah',
        ]))->assertStatus(200)
            ->assertJsonPath('data.kartu_keluarga_id', $kkTujuan->id)
            ->assertJsonPath('data.kartu_keluarga.nomor_kk', '3175000000000202')
            ->assertJsonPath('data.nama_lengkap', 'Dewi Lestari Pindah KK')
            ->assertJsonPath('data.status_warga', 'Pindah');

        $this->assertDatabaseHas('wargas', [
            'id' => $wargaId,
            'kartu_keluarga_id' => $kkTujuan->id,
        ]);

        // Soft Delete Warga
        $this->deleteJson("/api/warga/{$wargaId}")
            ->assertStatus(200)
            ->assertJsonPath('status', true);

        $this->assertSoftDeleted('wargas', ['id' => $wargaId]);

        // Warga yang sudah soft-deleted tidak muncul di listing aktif
        $this->getJson('/api/warga')
            ->assertStatus(200)
            ->assertJsonCount(0, 'data');
    }

    public function test_validasi_nik_16_digit_unik_dan_kartu_keluarga_id_harus_valid(): void
    {
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $kk = $this->createKk('3175000000000203', 'Kepala Validasi');

        // Tolak jika kartu_keluarga_id tidak terdaftar
        $this->postJson('/api/warga', $this->sampleWargaPayload(999999, [
            'nik' => '3175000000003010',
        ]))->assertStatus(422)
            ->assertJsonPath('status', false)
            ->assertJsonStructure(['status', 'message', 'data' => ['kartu_keluarga_id']]);

        // Tolak jika NIK kurang dari 16 digit
        $this->postJson('/api/warga', $this->sampleWargaPayload($kk->id, [
            'nik' => '317500000003',
        ]))->assertStatus(422)
            ->assertJsonPath('status', false)
            ->assertJsonStructure(['status', 'message', 'data' => ['nik']]);

        // Tolak jika NIK bukan angka semua
        $this->postJson('/api/warga', $this->sampleWargaPayload($kk->id, [
            'nik' => '317500000000301X',
        ]))->assertStatus(422)
            ->assertJsonPath('status', false)
            ->assertJsonStructure(['status', 'message', 'data' => ['nik']]);

        // Simpan warga valid pertama
        $this->postJson('/api/warga', $this->sampleWargaPayload($kk->id, [
            'nik' => '3175000000003011',
        ]))->assertStatus(201);

        // Tolak NIK duplikat
        $this->postJson('/api/warga', $this->sampleWargaPayload($kk->id, [
            'nik' => '3175000000003011',
            'nama_lengkap' => 'Warga Duplikat',
        ]))->assertStatus(422)
            ->assertJsonPath('status', false)
            ->assertJsonStructure(['status', 'message', 'data' => ['nik']]);
    }

    public function test_create_dan_update_warga_multipart_dengan_foto_profil_mengembalikan_tipe_konsisten(): void
    {
        Storage::fake('public');
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $kk1 = $this->createKk('3175000000000204', 'Kepala Multipart Satu');
        $kk2 = $this->createKk('3175000000000205', 'Kepala Multipart Dua');

        // Simulasikan multipart/form-data dari Flutter (kartu_keluarga_id dikirim sebagai string)
        $photo1 = UploadedFile::fake()->create('profil1.jpg', 120, 'image/jpeg');
        $createResponse = $this->post('/api/warga', $this->sampleWargaPayload($kk1->id, [
            'kartu_keluarga_id' => (string) $kk1->id,
            'nik' => '3175000000003020',
            'foto_profil' => $photo1,
        ]), ['Accept' => 'application/json']);

        $createResponse->assertStatus(201)
            ->assertJsonPath('status', true)
            ->assertJsonPath('data.nik', '3175000000003020')
            ->assertJsonPath('data.kartu_keluarga.nomor_kk', '3175000000000204');

        $this->assertIsInt($createResponse->json('data.id'));
        $this->assertSame($kk1->id, $createResponse->json('data.kartu_keluarga_id'));
        $this->assertSame($kk1->id, $createResponse->json('data.kartu_keluarga.id'));

        $storedPhoto1 = $createResponse->json('data.foto_profil');
        $this->assertNotEmpty($storedPhoto1);
        $this->assertStringContainsString($storedPhoto1, (string) $createResponse->json('data.foto_profil_url'));
        Storage::disk('public')->assertExists($storedPhoto1);

        $wargaId = $createResponse->json('data.id');

        // Update multipart dengan _method=PUT, pindah KK, dan ganti foto profil
        $photo2 = UploadedFile::fake()->create('profil2.png', 150, 'image/png');
        $updateResponse = $this->post("/api/warga/{$wargaId}", $this->sampleWargaPayload($kk2->id, [
            '_method' => 'PUT',
            'kartu_keluarga_id' => (string) $kk2->id,
            'nik' => '3175000000003020',
            'nama_lengkap' => 'Dewi Multipart Updated',
            'foto_profil' => $photo2,
        ]), ['Accept' => 'application/json']);

        $updateResponse->assertStatus(200)
            ->assertJsonPath('status', true)
            ->assertJsonPath('data.nama_lengkap', 'Dewi Multipart Updated')
            ->assertJsonPath('data.kartu_keluarga.nomor_kk', '3175000000000205');

        $this->assertSame($kk2->id, $updateResponse->json('data.kartu_keluarga_id'));

        $storedPhoto2 = $updateResponse->json('data.foto_profil');
        $this->assertNotEmpty($storedPhoto2);
        $this->assertNotSame($storedPhoto1, $storedPhoto2);
        Storage::disk('public')->assertMissing($storedPhoto1);
        Storage::disk('public')->assertExists($storedPhoto2);
    }
}

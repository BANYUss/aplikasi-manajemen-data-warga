<?php

namespace Tests\Feature;

use App\Models\KartuKeluarga;
use App\Models\User;
use App\Models\Warga;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class KartuKeluargaApiTest extends TestCase
{
    use RefreshDatabase;

    private function sampleKkPayload(array $overrides = []): array
    {
        return array_merge([
            'nomor_kk' => '3175000000000101',
            'nama_kepala_keluarga' => 'Ahmad Santoso Dummy',
            'alamat' => 'Jl. Melati Dummy No. 10',
            'rt' => '001',
            'rw' => '005',
            'kelurahan' => 'Klender',
            'kecamatan' => 'Duren Sawit',
            'kota_kabupaten' => 'Jakarta Timur',
            'provinsi' => 'DKI Jakarta',
            'kode_pos' => '13470',
        ], $overrides);
    }

    public function test_crud_kartu_keluarga_berhasil(): void
    {
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        // Create
        $createResponse = $this->postJson('/api/kartu-keluarga', $this->sampleKkPayload());
        $createResponse->assertStatus(201)
            ->assertJsonPath('status', true)
            ->assertJsonPath('data.nomor_kk', '3175000000000101')
            ->assertJsonPath('data.jumlah_anggota', 0);

        $kkId = $createResponse->json('data.id');

        // Read List + Search + Mode all=true
        $this->getJson('/api/kartu-keluarga?search=3175000000000101')
            ->assertStatus(200)
            ->assertJsonPath('status', true)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('meta.total', 1);

        $this->getJson('/api/kartu-keluarga?all=true')
            ->assertStatus(200)
            ->assertJsonPath('status', true)
            ->assertJsonCount(1, 'data');

        // Read Detail
        $this->getJson("/api/kartu-keluarga/{$kkId}")
            ->assertStatus(200)
            ->assertJsonPath('data.id', $kkId)
            ->assertJsonPath('data.wargas', []);

        // Update (mempertahankan nomor_kk yang sama harus lolos unique ignore)
        $this->putJson("/api/kartu-keluarga/{$kkId}", $this->sampleKkPayload([
            'nama_kepala_keluarga' => 'Ahmad Santoso Updated',
            'rt' => '002',
        ]))->assertStatus(200)
            ->assertJsonPath('data.nama_kepala_keluarga', 'Ahmad Santoso Updated')
            ->assertJsonPath('data.rt', '002');

        // Delete KK kosong
        $this->deleteJson("/api/kartu-keluarga/{$kkId}")
            ->assertStatus(200)
            ->assertJsonPath('status', true);

        $this->assertDatabaseMissing('kartu_keluargas', ['id' => $kkId]);
    }

    public function test_validasi_nomor_kk_wajib_16_digit_dan_tidak_boleh_duplikat(): void
    {
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        // Kurang dari 16 digit
        $this->postJson('/api/kartu-keluarga', $this->sampleKkPayload([
            'nomor_kk' => '317500000001',
        ]))->assertStatus(422)
            ->assertJsonPath('status', false)
            ->assertJsonStructure(['status', 'message', 'data' => ['nomor_kk']]);

        // Mengandung huruf (bukan 16 digit angka)
        $this->postJson('/api/kartu-keluarga', $this->sampleKkPayload([
            'nomor_kk' => '317500000000010A',
        ]))->assertStatus(422)
            ->assertJsonPath('status', false)
            ->assertJsonStructure(['status', 'message', 'data' => ['nomor_kk']]);

        // Simpan KK pertama yang valid
        $this->postJson('/api/kartu-keluarga', $this->sampleKkPayload([
            'nomor_kk' => '3175000000000102',
        ]))->assertStatus(201);

        // Duplikat Nomor KK harus ditolak 422
        $this->postJson('/api/kartu-keluarga', $this->sampleKkPayload([
            'nomor_kk' => '3175000000000102',
            'nama_kepala_keluarga' => 'Kepala Keluarga Duplikat',
        ]))->assertStatus(422)
            ->assertJsonPath('status', false)
            ->assertJsonStructure(['status', 'message', 'data' => ['nomor_kk']]);
    }

    public function test_hapus_kk_yang_masih_memiliki_warga_ditolak_422_dan_kk_kosong_berhasil(): void
    {
        Sanctum::actingAs(User::factory()->create(['role' => 'admin']));

        $kkBerpenghuni = KartuKeluarga::create($this->sampleKkPayload([
            'nomor_kk' => '3175000000000103',
        ]));

        Warga::create([
            'kartu_keluarga_id' => $kkBerpenghuni->id,
            'nik' => '3175000000002001',
            'nama_lengkap' => 'Anggota Keluarga Dummy',
            'hubungan_keluarga' => 'Kepala Keluarga',
            'jenis_kelamin' => 'Laki-laki',
            'tempat_lahir' => 'Jakarta',
            'tanggal_lahir' => '1985-03-20',
            'agama' => 'Islam',
            'status_perkawinan' => 'Kawin',
            'pendidikan' => 'S1',
            'pekerjaan' => 'Pegawai Swasta',
            'status_warga' => 'Aktif',
            'tanggal_masuk' => '2024-01-10',
        ]);

        // Tolak hapus KK yang masih punya warga aktif
        $this->deleteJson("/api/kartu-keluarga/{$kkBerpenghuni->id}")
            ->assertStatus(422)
            ->assertJsonPath('status', false);

        $this->assertDatabaseHas('kartu_keluargas', ['id' => $kkBerpenghuni->id]);

        // Hapus KK kosong berhasil
        $kkKosong = KartuKeluarga::create($this->sampleKkPayload([
            'nomor_kk' => '3175000000000104',
            'nama_kepala_keluarga' => 'Kepala Keluarga Kosong',
        ]));

        $this->deleteJson("/api/kartu-keluarga/{$kkKosong->id}")
            ->assertStatus(200)
            ->assertJsonPath('status', true);

        $this->assertDatabaseMissing('kartu_keluargas', ['id' => $kkKosong->id]);
    }
}

<?php

namespace Tests\Feature;

use App\Models\KartuKeluarga;
use App\Models\User;
use App\Models\Warga;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AuthAndRbacTest extends TestCase
{
    use RefreshDatabase;

    public function test_login_sanctum_berhasil_mengembalikan_token_dan_role(): void
    {
        $admin = User::factory()->create([
            'name' => 'Admin Kependudukan',
            'email' => 'admin@warga.test',
            'password' => Hash::make('password123'),
            'role' => 'admin',
        ]);

        $response = $this->postJson('/api/login', [
            'email' => 'admin@warga.test',
            'password' => 'password123',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('status', true)
            ->assertJsonPath('data.token_type', 'Bearer')
            ->assertJsonPath('data.user.id', $admin->id)
            ->assertJsonPath('data.user.email', 'admin@warga.test')
            ->assertJsonPath('data.user.role', 'admin')
            ->assertJsonStructure([
                'status',
                'message',
                'data' => ['token', 'token_type', 'user' => ['id', 'name', 'email', 'role']],
                'meta',
            ]);

        $token = $response->json('data.token');

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->getJson('/api/me')
            ->assertStatus(200)
            ->assertJsonPath('data.email', 'admin@warga.test');

        $this->withHeader('Authorization', 'Bearer '.$token)
            ->postJson('/api/logout')
            ->assertStatus(200)
            ->assertJsonPath('status', true);
    }

    public function test_login_sanctum_gagal_dengan_kredensial_salah(): void
    {
        User::factory()->create([
            'email' => 'admin@warga.test',
            'password' => Hash::make('password123'),
            'role' => 'admin',
        ]);

        $this->postJson('/api/login', [
            'email' => 'admin@warga.test',
            'password' => 'salah-password',
        ])->assertStatus(401)
            ->assertJsonPath('status', false);

        $this->postJson('/api/login', [
            'email' => 'tidakada@warga.test',
            'password' => 'password123',
        ])->assertStatus(401)
            ->assertJsonPath('status', false);
    }

    public function test_endpoint_terproteksi_menolak_akses_tanpa_token(): void
    {
        $this->getJson('/api/dashboard')
            ->assertStatus(401)
            ->assertJsonPath('status', false);
    }

    public function test_rbac_petugas_ditolak_403_saat_delete_kk_dan_warga(): void
    {
        $petugas = User::factory()->create(['role' => 'petugas']);
        Sanctum::actingAs($petugas);

        $kkKosong = KartuKeluarga::create([
            'nomor_kk' => '3175000000000091',
            'nama_kepala_keluarga' => 'Budi Dummy',
            'alamat' => 'Jl. Dummy No. 1',
            'rt' => '001',
            'rw' => '002',
            'kelurahan' => 'Cakung Timur',
            'kecamatan' => 'Cakung',
            'kota_kabupaten' => 'Jakarta Timur',
            'provinsi' => 'DKI Jakarta',
            'kode_pos' => '13910',
        ]);

        $kkDenganWarga = KartuKeluarga::create([
            'nomor_kk' => '3175000000000092',
            'nama_kepala_keluarga' => 'Siti Dummy',
            'alamat' => 'Jl. Dummy No. 2',
            'rt' => '002',
            'rw' => '003',
            'kelurahan' => 'Cakung Barat',
            'kecamatan' => 'Cakung',
            'kota_kabupaten' => 'Jakarta Timur',
            'provinsi' => 'DKI Jakarta',
            'kode_pos' => '13910',
        ]);

        $warga = Warga::create([
            'kartu_keluarga_id' => $kkDenganWarga->id,
            'nik' => '3175000000001001',
            'nama_lengkap' => 'Siti Dummy',
            'hubungan_keluarga' => 'Kepala Keluarga',
            'jenis_kelamin' => 'Perempuan',
            'tempat_lahir' => 'Jakarta',
            'tanggal_lahir' => '1990-05-10',
            'agama' => 'Islam',
            'status_perkawinan' => 'Kawin',
            'pendidikan' => 'S1',
            'pekerjaan' => 'Wiraswasta',
            'no_telepon' => '081200000001',
            'status_warga' => 'Aktif',
            'tanggal_masuk' => '2024-01-15',
        ]);

        $this->deleteJson("/api/kartu-keluarga/{$kkKosong->id}")
            ->assertStatus(403)
            ->assertJsonPath('status', false);

        $this->deleteJson("/api/warga/{$warga->id}")
            ->assertStatus(403)
            ->assertJsonPath('status', false);

        $this->assertDatabaseHas('kartu_keluargas', ['id' => $kkKosong->id]);
        $this->assertDatabaseHas('wargas', ['id' => $warga->id, 'deleted_at' => null]);
    }

    public function test_rbac_admin_diizinkan_menghapus_kk_kosong_dan_warga(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        Sanctum::actingAs($admin);

        $kkKosong = KartuKeluarga::create([
            'nomor_kk' => '3175000000000093',
            'nama_kepala_keluarga' => 'Andi Dummy',
            'alamat' => 'Jl. Dummy No. 3',
            'rt' => '003',
            'rw' => '004',
            'kelurahan' => 'Penggilingan',
            'kecamatan' => 'Cakung',
            'kota_kabupaten' => 'Jakarta Timur',
            'provinsi' => 'DKI Jakarta',
            'kode_pos' => '13940',
        ]);

        $kkWarga = KartuKeluarga::create([
            'nomor_kk' => '3175000000000094',
            'nama_kepala_keluarga' => 'Rina Dummy',
            'alamat' => 'Jl. Dummy No. 4',
            'rt' => '004',
            'rw' => '005',
            'kelurahan' => 'Penggilingan',
            'kecamatan' => 'Cakung',
            'kota_kabupaten' => 'Jakarta Timur',
            'provinsi' => 'DKI Jakarta',
            'kode_pos' => '13940',
        ]);

        $warga = Warga::create([
            'kartu_keluarga_id' => $kkWarga->id,
            'nik' => '3175000000001002',
            'nama_lengkap' => 'Rina Dummy',
            'hubungan_keluarga' => 'Kepala Keluarga',
            'jenis_kelamin' => 'Perempuan',
            'tempat_lahir' => 'Bandung',
            'tanggal_lahir' => '1992-07-12',
            'agama' => 'Islam',
            'status_perkawinan' => 'Kawin',
            'pendidikan' => 'SMA',
            'pekerjaan' => 'Karyawan Swasta',
            'status_warga' => 'Aktif',
            'tanggal_masuk' => '2024-02-01',
        ]);

        $this->deleteJson("/api/kartu-keluarga/{$kkKosong->id}")
            ->assertStatus(200)
            ->assertJsonPath('status', true);

        $this->deleteJson("/api/warga/{$warga->id}")
            ->assertStatus(200)
            ->assertJsonPath('status', true);

        $this->assertDatabaseMissing('kartu_keluargas', ['id' => $kkKosong->id]);
        $this->assertSoftDeleted('wargas', ['id' => $warga->id]);
    }
}

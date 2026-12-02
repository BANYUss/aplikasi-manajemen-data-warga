<?php

namespace App\Services;

use App\Models\Warga;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Throwable;

class WargaService
{
    public function __construct(
        private readonly ActivityLogService $activityLogService,
    ) {}
    /**
     * Bangun query daftar warga dengan eager loading kartuKeluarga & filter aktif.
     *
     * @param  array<string, mixed>  $filters
     * @return Builder<Warga>
     */
    public function buildFilteredQuery(array $filters = []): Builder
    {
        $query = Warga::query()->with('kartuKeluarga');

        $search = isset($filters['search']) ? trim((string) $filters['search']) : '';
        if ($search !== '') {
            $query->where(function (Builder $q) use ($search): void {
                $q->where('nik', 'like', "%{$search}%")
                    ->orWhere('nama_lengkap', 'like', "%{$search}%");
            });
        }

        $jenisKelamin = isset($filters['jenis_kelamin']) ? trim((string) $filters['jenis_kelamin']) : '';
        if ($jenisKelamin !== '') {
            $query->where('jenis_kelamin', $jenisKelamin);
        }

        $statusWarga = isset($filters['status_warga']) ? trim((string) $filters['status_warga']) : '';
        if ($statusWarga !== '') {
            $query->where('status_warga', $statusWarga);
        }

        if (! empty($filters['kartu_keluarga_id'])) {
            $query->where('kartu_keluarga_id', (int) $filters['kartu_keluarga_id']);
        }

        return $query->latest('id');
    }

    /**
     * Ambil daftar warga terpaginasi.
     *
     * @param  array<string, mixed>  $filters
     * @return LengthAwarePaginator<int, Warga>
     */
    public function list(array $filters = []): LengthAwarePaginator
    {
        $perPage = (int) ($filters['per_page'] ?? 10);
        $perPage = max(1, min($perPage, 100));

        return $this->buildFilteredQuery($filters)->paginate($perPage);
    }

    /**
     * Ambil seluruh data warga sesuai filter aktif (untuk keperluan laporan/export).
     *
     * @param  array<string, mixed>  $filters
     * @return Collection<int, Warga>
     */
    public function listAllForExport(array $filters = []): Collection
    {
        return $this->buildFilteredQuery($filters)->get();
    }

    /**
     * Simpan data warga baru (mendukung upload foto_profil opsional) dalam transaksi atomik.
     *
     * @param  array<string, mixed>  $data
     */
    public function create(array $data, ?UploadedFile $fotoProfil = null): Warga
    {
        unset($data['foto_profil']);
        if (isset($data['kartu_keluarga_id'])) {
            $data['kartu_keluarga_id'] = (int) $data['kartu_keluarga_id'];
        }

        $uploadedPath = null;

        try {
            return DB::transaction(function () use ($data, $fotoProfil, &$uploadedPath): Warga {
                if ($fotoProfil !== null) {
                    $uploadedPath = $fotoProfil->store('foto-profil', 'public');
                    $data['foto_profil'] = $uploadedPath;
                }

                $warga = Warga::create($data);

                $this->activityLogService->record(
                    action: 'created',
                    entityType: 'warga',
                    entityId: (int) $warga->id,
                    description: "Menambahkan data warga {$warga->nama_lengkap}",
                );

                return $warga->refresh()->load('kartuKeluarga');
            });
        } catch (Throwable $e) {
            if ($uploadedPath !== null && Storage::disk('public')->exists($uploadedPath)) {
                Storage::disk('public')->delete($uploadedPath);
            }

            throw $e;
        }
    }

    /**
     * Ambil detail warga lengkap dengan relasi kartuKeluarga.
     */
    public function getDetail(Warga $warga): Warga
    {
        return $warga->load('kartuKeluarga');
    }

    /**
     * Perbarui data warga (termasuk perubahan kartu_keluarga_id & upload foto_profil baru) dalam transaksi atomik.
     *
     * @param  array<string, mixed>  $data
     */
    public function update(Warga $warga, array $data, ?UploadedFile $fotoProfil = null): Warga
    {
        unset($data['foto_profil']);
        if (isset($data['kartu_keluarga_id'])) {
            $data['kartu_keluarga_id'] = (int) $data['kartu_keluarga_id'];
        }

        $oldPhoto = $warga->foto_profil;
        $uploadedPath = null;

        try {
            $updated = DB::transaction(function () use ($warga, $data, $fotoProfil, &$uploadedPath): Warga {
                if ($fotoProfil !== null) {
                    $uploadedPath = $fotoProfil->store('foto-profil', 'public');
                    $data['foto_profil'] = $uploadedPath;
                }

                $warga->update($data);

                $this->activityLogService->record(
                    action: 'updated',
                    entityType: 'warga',
                    entityId: (int) $warga->id,
                    description: "Memperbarui data warga {$warga->nama_lengkap}",
                );

                return $warga->refresh()->load('kartuKeluarga');
            });
        } catch (Throwable $e) {
            if ($uploadedPath !== null && Storage::disk('public')->exists($uploadedPath)) {
                Storage::disk('public')->delete($uploadedPath);
            }

            throw $e;
        }

        if ($uploadedPath !== null && $oldPhoto && Storage::disk('public')->exists($oldPhoto)) {
            Storage::disk('public')->delete($oldPhoto);
        }

        return $updated;
    }

    /**
     * Hapus data warga menggunakan Soft Delete untuk menjaga riwayat administrasi.
     */
    public function delete(Warga $warga): void
    {
        $id = (int) $warga->id;
        $namaLengkap = $warga->nama_lengkap;

        DB::transaction(function () use ($warga, $id, $namaLengkap): void {
            $warga->delete();

            $this->activityLogService->record(
                action: 'deleted',
                entityType: 'warga',
                entityId: $id,
                description: "Menghapus data warga {$namaLengkap}",
            );
        });
    }
}

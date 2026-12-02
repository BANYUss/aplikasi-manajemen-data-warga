<?php

namespace App\Services;

use App\Exceptions\BusinessRuleException;
use App\Models\KartuKeluarga;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;

class KartuKeluargaService
{
    public function __construct(
        private readonly ActivityLogService $activityLogService,
    ) {}
    /**
     * Ambil daftar Kartu Keluarga (mendukung pencarian, pagination, atau mode all=true untuk dropdown).
     *
     * @param  array<string, mixed>  $filters
     * @return LengthAwarePaginator<int, KartuKeluarga>|Collection<int, KartuKeluarga>
     */
    public function list(array $filters = []): LengthAwarePaginator|Collection
    {
        $query = KartuKeluarga::query()->withCount('wargas');

        $search = isset($filters['search']) ? trim((string) $filters['search']) : '';
        if ($search !== '') {
            $query->where(function ($q) use ($search): void {
                $q->where('nomor_kk', 'like', "%{$search}%")
                    ->orWhere('nama_kepala_keluarga', 'like', "%{$search}%");
            });
        }

        $returnAll = filter_var($filters['all'] ?? false, FILTER_VALIDATE_BOOLEAN);
        if ($returnAll) {
            return $query->orderBy('nama_kepala_keluarga')->get();
        }

        $perPage = (int) ($filters['per_page'] ?? 10);
        $perPage = max(1, min($perPage, 100));

        return $query->latest('id')->paginate($perPage);
    }

    /**
     * Simpan Kartu Keluarga baru.
     *
     * @param  array<string, mixed>  $data
     */
    public function create(array $data): KartuKeluarga
    {
        return DB::transaction(function () use ($data): KartuKeluarga {
            $kartuKeluarga = KartuKeluarga::create($data);
            $kartuKeluarga->loadCount('wargas');

            $this->activityLogService->record(
                action: 'created',
                entityType: 'kartu_keluarga',
                entityId: (int) $kartuKeluarga->id,
                description: "Menambahkan Kartu Keluarga {$kartuKeluarga->nomor_kk} ({$kartuKeluarga->nama_kepala_keluarga})",
            );

            return $kartuKeluarga;
        });
    }

    /**
     * Ambil detail Kartu Keluarga lengkap dengan daftar anggota keluarga.
     */
    public function getDetail(KartuKeluarga $kartuKeluarga): KartuKeluarga
    {
        return $kartuKeluarga
            ->loadCount('wargas')
            ->load(['wargas' => fn ($q) => $q->orderBy('id')]);
    }

    /**
     * Perbarui data Kartu Keluarga.
     *
     * @param  array<string, mixed>  $data
     */
    public function update(KartuKeluarga $kartuKeluarga, array $data): KartuKeluarga
    {
        return DB::transaction(function () use ($kartuKeluarga, $data): KartuKeluarga {
            $kartuKeluarga->update($data);
            $kartuKeluarga->loadCount('wargas');

            $this->activityLogService->record(
                action: 'updated',
                entityType: 'kartu_keluarga',
                entityId: (int) $kartuKeluarga->id,
                description: "Memperbarui Kartu Keluarga {$kartuKeluarga->nomor_kk} ({$kartuKeluarga->nama_kepala_keluarga})",
            );

            return $kartuKeluarga;
        });
    }

    /**
     * Hapus Kartu Keluarga (soft delete) dengan aturan Restrict apabila masih memiliki anggota warga aktif.
     */
    public function delete(KartuKeluarga $kartuKeluarga): void
    {
        $activeWargaCount = $kartuKeluarga->wargas()->count();
        if ($activeWargaCount > 0) {
            throw new BusinessRuleException(
                "Kartu Keluarga tidak dapat dihapus karena masih memiliki {$activeWargaCount} anggota keluarga terdaftar.",
                422,
            );
        }

        $id = (int) $kartuKeluarga->id;
        $nomorKk = $kartuKeluarga->nomor_kk;
        $namaKepala = $kartuKeluarga->nama_kepala_keluarga;

        DB::transaction(function () use ($kartuKeluarga, $id, $nomorKk, $namaKepala): void {
            $kartuKeluarga->delete();

            $this->activityLogService->record(
                action: 'deleted',
                entityType: 'kartu_keluarga',
                entityId: $id,
                description: "Menghapus Kartu Keluarga {$nomorKk} ({$namaKepala})",
            );
        });
    }
}

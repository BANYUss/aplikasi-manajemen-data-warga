<?php

namespace App\Services;

use App\Exceptions\BusinessRuleException;
use App\Models\KartuKeluarga;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Collection;

class KartuKeluargaService
{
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
        $kartuKeluarga = KartuKeluarga::create($data);
        $kartuKeluarga->loadCount('wargas');

        return $kartuKeluarga;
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
        $kartuKeluarga->update($data);
        $kartuKeluarga->loadCount('wargas');

        return $kartuKeluarga;
    }

    /**
     * Hapus Kartu Keluarga dengan aturan Restrict apabila masih memiliki anggota warga.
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

        $archivedWargaCount = $kartuKeluarga->wargas()->onlyTrashed()->count();
        if ($archivedWargaCount > 0) {
            throw new BusinessRuleException(
                "Kartu Keluarga tidak dapat dihapus karena masih memiliki {$archivedWargaCount} riwayat warga terarsip yang terhubung.",
                422,
            );
        }

        $kartuKeluarga->delete();
    }
}

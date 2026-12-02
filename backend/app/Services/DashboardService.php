<?php

namespace App\Services;

use App\Http\Resources\ActivityLogResource;
use App\Models\KartuKeluarga;
use App\Models\Warga;

class DashboardService
{
    public function __construct(
        private readonly ActivityLogService $activityLogService,
    ) {}

    /**
     * Hitung seluruh ringkasan data kependudukan langsung dari database + aktivitas terbaru.
     *
     * @return array<string, mixed>
     */
    public function getSummary(): array
    {
        $totalKk = KartuKeluarga::query()->count();

        $wargaStats = Warga::query()
            ->selectRaw("
                COUNT(*) AS total_warga,
                SUM(CASE WHEN jenis_kelamin = 'Laki-laki' THEN 1 ELSE 0 END) AS total_laki_laki,
                SUM(CASE WHEN jenis_kelamin = 'Perempuan' THEN 1 ELSE 0 END) AS total_perempuan,
                SUM(CASE WHEN status_warga = 'Aktif' THEN 1 ELSE 0 END) AS total_aktif,
                SUM(CASE WHEN status_warga = 'Pindah' THEN 1 ELSE 0 END) AS total_pindah,
                SUM(CASE WHEN status_warga = 'Meninggal' THEN 1 ELSE 0 END) AS total_meninggal
            ")
            ->first();

        $recentActivities = ActivityLogResource::collection(
            $this->activityLogService->recent(8),
        )->resolve();

        return [
            'total_kk' => (int) $totalKk,
            'total_warga' => (int) ($wargaStats->total_warga ?? 0),
            'total_laki_laki' => (int) ($wargaStats->total_laki_laki ?? 0),
            'total_perempuan' => (int) ($wargaStats->total_perempuan ?? 0),
            'total_aktif' => (int) ($wargaStats->total_aktif ?? 0),
            'total_pindah' => (int) ($wargaStats->total_pindah ?? 0),
            'total_meninggal' => (int) ($wargaStats->total_meninggal ?? 0),
            'recent_activities' => $recentActivities,
        ];
    }
}

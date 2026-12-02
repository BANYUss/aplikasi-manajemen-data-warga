<?php

namespace App\Services;

use App\Models\ActivityLog;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\Auth;

class ActivityLogService
{
    /**
     * Catat aktivitas CRUD baru secara terstruktur.
     */
    public function record(
        string $action,
        string $entityType,
        int $entityId,
        string $description,
        ?int $userId = null,
    ): ActivityLog {
        return ActivityLog::query()->create([
            'user_id' => $userId ?? Auth::id(),
            'action' => $action,
            'entity_type' => $entityType,
            'entity_id' => $entityId,
            'description' => $description,
            'created_at' => now(),
        ]);
    }

    /**
     * Ambil beberapa aktivitas terbaru untuk ringkasan dashboard.
     *
     * @return Collection<int, ActivityLog>
     */
    public function recent(int $limit = 8): Collection
    {
        return ActivityLog::query()
            ->with('user:id,name,role')
            ->latest('id')
            ->limit(max(1, min($limit, 20)))
            ->get();
    }

    /**
     * Ambil seluruh riwayat aktivitas secara terpaginasi.
     *
     * @return LengthAwarePaginator<int, ActivityLog>
     */
    public function paginate(int $perPage = 15): LengthAwarePaginator
    {
        $cleanPerPage = max(1, min($perPage, 100));

        return ActivityLog::query()
            ->with('user:id,name,role')
            ->latest('id')
            ->paginate($cleanPerPage);
    }
}

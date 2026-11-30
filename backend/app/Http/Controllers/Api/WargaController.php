<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreWargaRequest;
use App\Http\Requests\UpdateWargaRequest;
use App\Http\Resources\WargaResource;
use App\Models\Warga;
use App\Services\WargaService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class WargaController extends Controller
{
    use ApiResponse;

    public function __construct(
        private readonly WargaService $wargaService,
    ) {}

    public function index(Request $request): JsonResponse
    {
        $paginator = $this->wargaService->list(
            $request->only(['search', 'jenis_kelamin', 'status_warga', 'kartu_keluarga_id', 'per_page']),
        );

        return $this->paginatedResponse(
            $paginator,
            WargaResource::collection($paginator->items()),
            'Daftar data warga berhasil diambil.',
        );
    }

    public function store(StoreWargaRequest $request): JsonResponse
    {
        $warga = $this->wargaService->create(
            $request->validated(),
            $request->file('foto_profil'),
        );

        return $this->successResponse(
            new WargaResource($warga),
            'Data warga berhasil ditambahkan.',
            201,
        );
    }

    public function show(Warga $warga): JsonResponse
    {
        $detail = $this->wargaService->getDetail($warga);

        return $this->successResponse(
            new WargaResource($detail),
            'Detail data warga berhasil diambil.',
        );
    }

    public function update(UpdateWargaRequest $request, Warga $warga): JsonResponse
    {
        $updated = $this->wargaService->update(
            $warga,
            $request->validated(),
            $request->file('foto_profil'),
        );

        return $this->successResponse(
            new WargaResource($updated),
            'Data warga berhasil diperbarui.',
        );
    }

    public function destroy(Warga $warga): JsonResponse
    {
        $this->wargaService->delete($warga);

        return $this->successResponse(
            null,
            'Data warga berhasil dihapus.',
        );
    }
}

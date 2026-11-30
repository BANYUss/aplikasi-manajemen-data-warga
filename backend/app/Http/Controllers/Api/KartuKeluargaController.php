<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreKartuKeluargaRequest;
use App\Http\Requests\UpdateKartuKeluargaRequest;
use App\Http\Resources\KartuKeluargaResource;
use App\Models\KartuKeluarga;
use App\Services\KartuKeluargaService;
use App\Traits\ApiResponse;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class KartuKeluargaController extends Controller
{
    use ApiResponse;

    public function __construct(
        private readonly KartuKeluargaService $kartuKeluargaService,
    ) {}

    public function index(Request $request): JsonResponse
    {
        $result = $this->kartuKeluargaService->list($request->only(['search', 'per_page', 'all']));

        if ($result instanceof LengthAwarePaginator) {
            return $this->paginatedResponse(
                $result,
                KartuKeluargaResource::collection($result->items()),
                'Daftar Kartu Keluarga berhasil diambil.',
            );
        }

        return $this->successResponse(
            KartuKeluargaResource::collection($result),
            'Daftar seluruh Kartu Keluarga berhasil diambil.',
        );
    }

    public function store(StoreKartuKeluargaRequest $request): JsonResponse
    {
        $kartuKeluarga = $this->kartuKeluargaService->create($request->validated());

        return $this->successResponse(
            new KartuKeluargaResource($kartuKeluarga),
            'Data Kartu Keluarga berhasil ditambahkan.',
            201,
        );
    }

    public function show(KartuKeluarga $kartuKeluarga): JsonResponse
    {
        $detail = $this->kartuKeluargaService->getDetail($kartuKeluarga);

        return $this->successResponse(
            new KartuKeluargaResource($detail),
            'Detail Kartu Keluarga berhasil diambil.',
        );
    }

    public function update(UpdateKartuKeluargaRequest $request, KartuKeluarga $kartuKeluarga): JsonResponse
    {
        $updated = $this->kartuKeluargaService->update($kartuKeluarga, $request->validated());

        return $this->successResponse(
            new KartuKeluargaResource($updated),
            'Data Kartu Keluarga berhasil diperbarui.',
        );
    }

    public function destroy(KartuKeluarga $kartuKeluarga): JsonResponse
    {
        $this->kartuKeluargaService->delete($kartuKeluarga);

        return $this->successResponse(
            null,
            'Data Kartu Keluarga berhasil dihapus.',
        );
    }
}

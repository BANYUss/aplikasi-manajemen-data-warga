<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreWargaRequest;
use App\Http\Requests\UpdateWargaRequest;
use App\Http\Resources\WargaResource;
use App\Models\KartuKeluarga;
use App\Models\Warga;
use App\Services\WargaService;
use App\Traits\ApiResponse;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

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

    /**
     * Export daftar data warga ke format PDF dengan dukungan filter aktif.
     */
    public function exportPdf(Request $request): Response
    {
        $filters = $request->only(['search', 'jenis_kelamin', 'status_warga', 'kartu_keluarga_id']);
        $wargas = $this->wargaService->listAllForExport($filters);

        $activeFilters = [];
        if (! empty(trim((string) ($filters['search'] ?? '')))) {
            $activeFilters[] = 'Pencarian: "'.trim((string) $filters['search']).'"';
        }
        if (! empty(trim((string) ($filters['jenis_kelamin'] ?? '')))) {
            $activeFilters[] = 'Jenis Kelamin: '.trim((string) $filters['jenis_kelamin']);
        }
        if (! empty(trim((string) ($filters['status_warga'] ?? '')))) {
            $activeFilters[] = 'Status: '.trim((string) $filters['status_warga']);
        }
        if (! empty($filters['kartu_keluarga_id'])) {
            $kk = KartuKeluarga::query()->find((int) $filters['kartu_keluarga_id']);
            $activeFilters[] = $kk
                ? "No. KK: {$kk->nomor_kk} ({$kk->nama_kepala_keluarga})"
                : 'ID KK: '.(int) $filters['kartu_keluarga_id'];
        }

        $printedAt = now()->timezone('Asia/Jakarta')->format('d/m/Y H:i').' WIB';
        $filename = 'laporan-data-warga-'.now()->timezone('Asia/Jakarta')->format('Ymd-His').'.pdf';

        $pdf = Pdf::loadView('exports.warga_pdf', [
            'wargas' => $wargas,
            'printedAt' => $printedAt,
            'filterSummary' => empty($activeFilters) ? 'Semua Data Warga' : implode(' | ', $activeFilters),
        ])->setPaper('a4', 'landscape');

        return $pdf->download($filename);
    }
}

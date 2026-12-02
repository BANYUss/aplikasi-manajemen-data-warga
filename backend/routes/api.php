<?php

use App\Http\Controllers\Api\ActivityLogController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\DashboardController;
use App\Http\Controllers\Api\KartuKeluargaController;
use App\Http\Controllers\Api\WargaController;
use Illuminate\Support\Facades\Route;

Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function (): void {
    // Auth
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);

    // Dashboard & Activity Logs
    Route::get('/dashboard', [DashboardController::class, 'index']);
    Route::get('/dashboard/summary', [DashboardController::class, 'index']);
    Route::get('/activity-logs', [ActivityLogController::class, 'index']);

    // Kartu Keluarga (Master Data)
    Route::get('/kartu-keluarga', [KartuKeluargaController::class, 'index']);
    Route::post('/kartu-keluarga', [KartuKeluargaController::class, 'store']);
    Route::get('/kartu-keluarga/{kartu_keluarga}', [KartuKeluargaController::class, 'show']);
    Route::put('/kartu-keluarga/{kartu_keluarga}', [KartuKeluargaController::class, 'update']);
    Route::delete('/kartu-keluarga/{kartu_keluarga}', [KartuKeluargaController::class, 'destroy'])
        ->middleware('role:admin');

    // Data Warga (Transactional Data)
    Route::get('/warga/export/pdf', [WargaController::class, 'exportPdf']);
    Route::get('/warga', [WargaController::class, 'index']);
    Route::post('/warga', [WargaController::class, 'store']);
    Route::get('/warga/{warga}', [WargaController::class, 'show']);
    Route::put('/warga/{warga}', [WargaController::class, 'update']);
    Route::delete('/warga/{warga}', [WargaController::class, 'destroy'])
        ->middleware('role:admin');
});

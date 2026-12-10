<?php

use App\Http\Controllers\Api\Admin\PerangkatDaerahController as ApiAdminPerangkatDaerahController;
use App\Http\Controllers\Api\Admin\UserController as ApiAdminUserController;
use App\Http\Controllers\Api\AuthController as ApiAuthController;
use App\Http\Controllers\Api\DashboardController as ApiDashboardController;
use App\Http\Controllers\Api\LampiranController as ApiLampiranController;
use App\Http\Controllers\Api\PermintaanAksiController as ApiPermintaanAksiController;
use App\Http\Controllers\Api\PermintaanController as ApiPermintaanController;
use App\Http\Controllers\Api\PilihanController as ApiPilihanController;
use Illuminate\Support\Facades\Route;

Route::post('/login', [ApiAuthController::class, 'login'])->middleware('throttle:10,1');

Route::middleware(['auth:sanctum', 'throttle:60,1'])->group(function () {
    Route::post('/logout', [ApiAuthController::class, 'logout']);
    Route::get('/me', [ApiAuthController::class, 'me']);

    Route::get('/ringkasan', ApiDashboardController::class);
    Route::get('/pilihan', ApiPilihanController::class);

    Route::get('/permintaan', [ApiPermintaanController::class, 'index']);
    Route::post('/permintaan', [ApiPermintaanController::class, 'store']);
    Route::get('/permintaan/{id}', [ApiPermintaanController::class, 'show'])->whereNumber('id');
    Route::put('/permintaan/{permintaan}', [ApiPermintaanController::class, 'update'])->whereNumber('permintaan');
    Route::delete('/permintaan/{permintaan}', [ApiPermintaanController::class, 'destroy'])->whereNumber('permintaan');
    Route::post('/permintaan/{permintaan}/lampiran', [ApiPermintaanController::class, 'unggahLampiran'])
        ->whereNumber('permintaan');

    Route::post('/permintaan/{permintaan}/verifikasi', [ApiPermintaanAksiController::class, 'verifikasi'])
        ->whereNumber('permintaan');
    Route::post('/permintaan/{permintaan}/tolak', [ApiPermintaanAksiController::class, 'tolak'])
        ->whereNumber('permintaan');
    Route::post('/permintaan/{permintaan}/setujui', [ApiPermintaanAksiController::class, 'setujui'])
        ->whereNumber('permintaan');
    Route::post('/permintaan/{permintaan}/kerjakan', [ApiPermintaanAksiController::class, 'kerjakan'])
        ->whereNumber('permintaan');
    Route::post('/permintaan/{permintaan}/progres', [ApiPermintaanAksiController::class, 'progres'])
        ->whereNumber('permintaan');
    Route::post('/permintaan/{permintaan}/selesai', [ApiPermintaanAksiController::class, 'selesai'])
        ->whereNumber('permintaan');

    Route::get('/lampiran/{lampiran}', [ApiLampiranController::class, 'unduh'])->whereNumber('lampiran');

    Route::prefix('admin')->middleware('peran:admin')->group(function () {
        Route::get('/users', [ApiAdminUserController::class, 'index']);
        Route::post('/users', [ApiAdminUserController::class, 'store']);
        Route::get('/users/{user}', [ApiAdminUserController::class, 'show'])->whereNumber('user');
        Route::put('/users/{user}', [ApiAdminUserController::class, 'update'])->whereNumber('user');
        Route::delete('/users/{user}', [ApiAdminUserController::class, 'destroy'])->whereNumber('user');

        Route::get('/perangkat-daerah', [ApiAdminPerangkatDaerahController::class, 'index']);
        Route::post('/perangkat-daerah', [ApiAdminPerangkatDaerahController::class, 'store']);
        Route::get('/perangkat-daerah/{perangkat_daerah}', [ApiAdminPerangkatDaerahController::class, 'show'])
            ->whereNumber('perangkat_daerah');
        Route::put('/perangkat-daerah/{perangkat_daerah}', [ApiAdminPerangkatDaerahController::class, 'update'])
            ->whereNumber('perangkat_daerah');
        Route::delete('/perangkat-daerah/{perangkat_daerah}', [ApiAdminPerangkatDaerahController::class, 'destroy'])
            ->whereNumber('perangkat_daerah');
    });
});
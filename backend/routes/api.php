<?php

use App\Http\Controllers\Api\AuthController as ApiAuthController;
use App\Http\Controllers\Api\PermintaanAksiController as ApiPermintaanAksiController;
use App\Http\Controllers\Api\PermintaanController as ApiPermintaanController;
use Illuminate\Support\Facades\Route;

Route::post('/login', [ApiAuthController::class, 'login'])->middleware('throttle:10,1');

Route::middleware(['auth:sanctum', 'throttle:60,1'])->group(function () {
    Route::post('/logout', [ApiAuthController::class, 'logout']);
    Route::get('/me', [ApiAuthController::class, 'me']);

    Route::get('/permintaan', [ApiPermintaanController::class, 'index']);
    Route::get('/permintaan/{id}', [ApiPermintaanController::class, 'show'])->whereNumber('id');

    Route::post('/permintaan/{permintaan}/kerjakan', [ApiPermintaanAksiController::class, 'kerjakan'])
        ->whereNumber('permintaan');
    Route::post('/permintaan/{permintaan}/progres', [ApiPermintaanAksiController::class, 'progres'])
        ->whereNumber('permintaan');
    Route::post('/permintaan/{permintaan}/selesai', [ApiPermintaanAksiController::class, 'selesai'])
        ->whereNumber('permintaan');
});

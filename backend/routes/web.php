<?php

use App\Http\Controllers\Admin\PerangkatDaerahController;
use App\Http\Controllers\Admin\UserController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\LampiranController;
use App\Http\Controllers\PermintaanAksiController;
use App\Http\Controllers\PermintaanController;
use Illuminate\Support\Facades\Route;

Route::middleware('guest')->group(function () {
    Route::get('/login', [AuthController::class, 'showLogin'])->name('login');
    Route::post('/login', [AuthController::class, 'login'])->name('login.attempt');
});

Route::middleware('auth')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout'])->name('logout');

    Route::get('/', DashboardController::class)->name('dashboard');

    Route::get('/permintaan/data', [PermintaanController::class, 'data'])->name('permintaan.data');
    Route::resource('permintaan', PermintaanController::class);

    Route::post('/permintaan/{permintaan}/verifikasi', [PermintaanAksiController::class, 'verifikasi'])->name('permintaan.verifikasi');
    Route::post('/permintaan/{permintaan}/tolak', [PermintaanAksiController::class, 'tolak'])->name('permintaan.tolak');
    Route::post('/permintaan/{permintaan}/setujui', [PermintaanAksiController::class, 'setujui'])->name('permintaan.setujui');
    Route::post('/permintaan/{permintaan}/kerjakan', [PermintaanAksiController::class, 'kerjakan'])->name('permintaan.kerjakan');
    Route::post('/permintaan/{permintaan}/selesai', [PermintaanAksiController::class, 'selesai'])->name('permintaan.selesai');
    Route::post('/permintaan/{permintaan}/progres', [PermintaanAksiController::class, 'progres'])->name('permintaan.progres');

    Route::get('/lampiran/{lampiran}', [LampiranController::class, 'unduh'])->name('lampiran.unduh');

    Route::prefix('admin')->name('admin.')->middleware('peran:admin')->group(function () {
        Route::resource('users', UserController::class)->except(['show']);
        Route::resource('perangkat-daerah', PerangkatDaerahController::class)
            ->except(['show'])
            ->parameters(['perangkat-daerah' => 'perangkatDaerah']);
    });
});

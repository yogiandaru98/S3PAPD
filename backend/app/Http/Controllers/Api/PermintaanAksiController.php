<?php

namespace App\Http\Controllers\Api;

use App\Enums\StatusPermintaan;
use App\Http\Controllers\Controller;
use App\Http\Requests\KerjakanPermintaanRequest;
use App\Http\Requests\ProgresPekerjaanRequest;
use App\Http\Requests\SelesaikanPermintaanRequest;
use App\Http\Resources\PermintaanDetailResource;
use App\Models\Permintaan;
use App\Models\ProgresPekerjaan;
use App\Services\StatusTransitionService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;

class PermintaanAksiController extends Controller
{
    public function __construct(private readonly StatusTransitionService $transisi)
    {
    }

    public function kerjakan(KerjakanPermintaanRequest $request, Permintaan $permintaan): JsonResponse
    {
        $this->transisi->transisi($permintaan, StatusPermintaan::Dikerjakan, $request->user(), [
            'catatan' => $request->validated('catatan'),
        ]);

        return $this->detail($permintaan, 'Permintaan mulai dikerjakan.');
    }

    public function progres(ProgresPekerjaanRequest $request, Permintaan $permintaan): JsonResponse
    {
        $data = $request->validated();

        ProgresPekerjaan::create([
            'permintaan_id' => $permintaan->id,
            'user_id' => $request->user()->id,
            'catatan' => $data['catatan'],
            'persentase' => $data['persentase'] ?? null,
            'created_at' => now(),
        ]);

        return $this->detail($permintaan, 'Catatan progres berhasil ditambahkan.');
    }

    public function selesai(SelesaikanPermintaanRequest $request, Permintaan $permintaan): JsonResponse
    {
        $this->transisi->transisi($permintaan, StatusPermintaan::Selesai, $request->user(), [
            'catatan' => $request->validated('catatan'),
        ]);

        return $this->detail($permintaan, 'Permintaan telah diselesaikan.');
    }

    private function detail(Permintaan $permintaan, string $message): JsonResponse
    {
        $permintaan->refresh()->load([
            'perangkatDaerah',
            'pemohon',
            'developer',
            'riwayatStatus.user',
            'progresPekerjaan.user',
            'lampiran',
        ]);

        return ApiResponse::sukses(
            (new PermintaanDetailResource($permintaan))->resolve(),
            $message,
        );
    }
}
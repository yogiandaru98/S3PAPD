<?php

namespace App\Http\Controllers\Api;

use App\Enums\StatusPermintaan;
use App\Http\Controllers\Controller;
use App\Http\Requests\KerjakanPermintaanRequest;
use App\Http\Requests\ProgresPekerjaanRequest;
use App\Http\Requests\SelesaikanPermintaanRequest;
use App\Http\Requests\SetujuiPermintaanRequest;
use App\Http\Requests\TolakPermintaanRequest;
use App\Http\Requests\VerifikasiPermintaanRequest;
use App\Models\Permintaan;
use App\Models\ProgresPekerjaan;
use App\Services\StatusTransitionService;
use App\Support\ApiResponse;
use App\Support\PermintaanPayload;
use Illuminate\Http\JsonResponse;

class PermintaanAksiController extends Controller
{
    public function __construct(private readonly StatusTransitionService $transisi)
    {
    }

    public function verifikasi(VerifikasiPermintaanRequest $request, Permintaan $permintaan): JsonResponse
    {
        $this->transisi->transisi($permintaan, StatusPermintaan::Diverifikasi, $request->user(), [
            'catatan' => $request->validated('catatan'),
        ]);

        return $this->detail($permintaan, 'Permintaan berhasil diverifikasi.');
    }

    public function tolak(TolakPermintaanRequest $request, Permintaan $permintaan): JsonResponse
    {
        $this->transisi->transisi($permintaan, StatusPermintaan::Ditolak, $request->user(), [
            'catatan' => $request->validated('catatan'),
        ]);

        return $this->detail($permintaan, 'Permintaan ditolak.');
    }

    public function setujui(SetujuiPermintaanRequest $request, Permintaan $permintaan): JsonResponse
    {
        $data = $request->validated();

        $this->transisi->transisi($permintaan, StatusPermintaan::Disetujui, $request->user(), [
            'prioritas' => \App\Enums\Prioritas::from($data['prioritas']),
            'developer_id' => (int) $data['developer_id'],
            'catatan' => $data['catatan'] ?? null,
        ]);

        return $this->detail($permintaan, 'Permintaan disetujui dan developer telah ditugaskan.');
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
        $permintaan->refresh();

        return ApiResponse::sukses(
            PermintaanPayload::detail($permintaan),
            $message,
        );
    }
}
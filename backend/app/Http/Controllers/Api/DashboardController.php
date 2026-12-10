<?php

namespace App\Http\Controllers\Api;

use App\Enums\StatusPermintaan;
use App\Http\Controllers\Controller;
use App\Http\Resources\PermintaanResource;
use App\Models\Permintaan;
use App\Services\RingkasanPermintaan;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function __invoke(Request $request, RingkasanPermintaan $ringkasan): JsonResponse
    {
        $data = $ringkasan->untuk($request->user());

        return ApiResponse::sukses([
            'ringkasan' => $data['ringkasan'],
            'label_status' => StatusPermintaan::options(),
            'total' => $data['total'],
            'terlambat' => $data['terlambat'],
            'terbaru' => PermintaanResource::collection($data['terbaru'])->resolve(),
            'per_prioritas' => $data['perPrioritas'],
            'per_opd' => $data['perPerangkatDaerah']
                ->map(fn ($opd) => [
                    'id' => $opd->id,
                    'nama' => $opd->nama,
                    'jumlah' => $opd->permintaan_count,
                ])
                ->values(),
            'beban_developer' => $data['bebanDeveloper']
                ->map(fn ($developer) => [
                    'id' => $developer->id,
                    'nama' => $developer->nama,
                    'tugas_aktif' => $developer->tugas_aktif,
                ])
                ->values(),
        ], 'Ringkasan permintaan berhasil diambil.');
    }
}
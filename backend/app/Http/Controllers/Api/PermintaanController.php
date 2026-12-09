<?php

namespace App\Http\Controllers\Api;

use App\Enums\StatusPermintaan;
use App\Http\Controllers\Controller;
use App\Http\Resources\PermintaanDetailResource;
use App\Http\Resources\PermintaanResource;
use App\Models\Permintaan;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class PermintaanController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'status' => ['nullable', Rule::enum(StatusPermintaan::class)],
            'q' => ['nullable', 'string', 'max:150'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $halaman = (int) ($data['page'] ?? 1);
        $perHalaman = (int) ($data['per_page'] ?? 10);

        $query = Permintaan::query()
            ->with('perangkatDaerah')
            ->visibleTo($request->user());

        if (! empty($data['status'])) {
            $query->where('status', $data['status']);
        }

        if (! empty($data['q'])) {
            $cari = trim($data['q']);
            $query->where(function ($sub) use ($cari) {
                $sub->where('judul', 'like', "%{$cari}%")
                    ->orWhere('nomor', 'like', "%{$cari}%");
            });
        }

        $total = (clone $query)->count();

        $items = $query->orderByDesc('updated_at')
            ->forPage($halaman, $perHalaman)
            ->get();

        return ApiResponse::sukses(
            PermintaanResource::collection($items)->resolve(),
            'Data permintaan berhasil diambil.',
            ['page' => $halaman, 'per_page' => $perHalaman, 'total' => $total],
        );
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $permintaan = Permintaan::with([
            'perangkatDaerah',
            'pemohon',
            'developer',
            'riwayatStatus.user',
            'progresPekerjaan.user',
            'lampiran',
        ])->find($id);

        if (! $permintaan) {
            return ApiResponse::galat('Data yang Anda minta tidak ditemukan.', 404);
        }

        $this->authorize('view', $permintaan);

        return ApiResponse::sukses(
            (new PermintaanDetailResource($permintaan))->resolve(),
            'Detail permintaan berhasil diambil.',
        );
    }
}

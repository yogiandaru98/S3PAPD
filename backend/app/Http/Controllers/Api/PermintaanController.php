<?php

namespace App\Http\Controllers\Api;

use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Http\Controllers\Controller;
use App\Http\Requests\StorePermintaanRequest;
use App\Http\Requests\UpdatePermintaanRequest;
use App\Http\Resources\PermintaanDetailResource;
use App\Http\Resources\PermintaanResource;
use App\Models\Permintaan;
use App\Services\PermintaanService;
use App\Support\ApiResponse;
use App\Support\PermintaanPayload;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class PermintaanController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $data = $request->validate([
            'status' => ['nullable', Rule::enum(StatusPermintaan::class)],
            'prioritas' => ['nullable', Rule::enum(Prioritas::class)],
            'perangkat_daerah_id' => ['nullable', 'integer', 'exists:perangkat_daerah,id'],
            'developer_id' => ['nullable', 'integer', 'exists:users,id'],
            'q' => ['nullable', 'string', 'max:150'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $halaman = (int) ($data['page'] ?? 1);
        $perHalaman = (int) ($data['per_page'] ?? 10);

        $query = Permintaan::query()
            ->with(['perangkatDaerah', 'developer'])
            ->visibleTo($request->user());

        if (! empty($data['status'])) {
            $query->where('status', $data['status']);
        }

        if (! empty($data['prioritas'])) {
            $query->where('prioritas', $data['prioritas']);
        }

        if ($request->user()->isAdmin()) {
            if (! empty($data['perangkat_daerah_id'])) {
                $query->where('perangkat_daerah_id', (int) $data['perangkat_daerah_id']);
            }

            if (! empty($data['developer_id'])) {
                $query->where('developer_id', (int) $data['developer_id']);
            }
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

    public function store(StorePermintaanRequest $request, PermintaanService $service): JsonResponse
    {
        $permintaan = $service->buat(
            $request->user(),
            $request->validated(),
            $request->file('lampiran'),
        );

        return ApiResponse::sukses(
            PermintaanPayload::detail($permintaan),
            'Permintaan berhasil diajukan.',
            null,
            201,
        );
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $permintaan = Permintaan::find($id);

        if (! $permintaan) {
            return ApiResponse::galat('Data yang Anda minta tidak ditemukan.', 404);
        }

        $this->authorize('view', $permintaan);

        return ApiResponse::sukses(
            PermintaanPayload::detail($permintaan),
            'Detail permintaan berhasil diambil.',
        );
    }

    public function update(
        UpdatePermintaanRequest $request,
        Permintaan $permintaan,
        PermintaanService $service,
    ): JsonResponse {
        $service->perbarui($permintaan, $request->validated());

        return ApiResponse::sukses(
            PermintaanPayload::detail($permintaan),
            'Permintaan berhasil diperbarui.',
        );
    }

    public function destroy(Permintaan $permintaan): JsonResponse
    {
        $this->authorize('delete', $permintaan);

        $permintaan->delete();

        return response()->json(null, 204);
    }

    public function unggahLampiran(Request $request, Permintaan $permintaan, PermintaanService $service): JsonResponse
    {
        $this->authorize('update', $permintaan);

        $request->validate([
            'lampiran' => ['required', 'file', 'mimes:pdf,jpg,jpeg,png', 'extensions:pdf,jpg,jpeg,png', 'max:2048'],
        ], [], ['lampiran' => 'lampiran']);

        $service->simpanLampiran($permintaan, $request->file('lampiran'));

        return ApiResponse::sukses(
            PermintaanPayload::detail($permintaan),
            'Lampiran berhasil diunggah.',
            null,
            201,
        );
    }
}
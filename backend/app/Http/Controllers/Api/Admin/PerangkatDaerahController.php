<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\SimpanPerangkatDaerahRequest;
use App\Http\Resources\PerangkatDaerahResource;
use App\Models\PerangkatDaerah;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class PerangkatDaerahController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', PerangkatDaerah::class);

        $data = $request->validate([
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $halaman = (int) ($data['page'] ?? 1);
        $perHalaman = (int) ($data['per_page'] ?? 50);

        $query = PerangkatDaerah::query()->withCount(['users', 'permintaan']);
        $total = (clone $query)->count();
        $items = $query->orderBy('nama')->forPage($halaman, $perHalaman)->get();

        return ApiResponse::sukses(
            PerangkatDaerahResource::collection($items)->resolve(),
            'Daftar perangkat daerah berhasil diambil.',
            ['page' => $halaman, 'per_page' => $perHalaman, 'total' => $total],
        );
    }

    public function store(SimpanPerangkatDaerahRequest $request): JsonResponse
    {
        $this->authorize('create', PerangkatDaerah::class);

        $opd = PerangkatDaerah::create($request->validated());
        $opd->loadCount(['users', 'permintaan']);

        return ApiResponse::sukses(
            (new PerangkatDaerahResource($opd))->resolve(),
            'Perangkat daerah berhasil ditambahkan.',
            null,
            201,
        );
    }

    public function show(PerangkatDaerah $perangkatDaerah): JsonResponse
    {
        $this->authorize('view', $perangkatDaerah);

        $perangkatDaerah->loadCount(['users', 'permintaan']);

        return ApiResponse::sukses(
            (new PerangkatDaerahResource($perangkatDaerah))->resolve(),
            'Detail perangkat daerah berhasil diambil.',
        );
    }

    public function update(SimpanPerangkatDaerahRequest $request, PerangkatDaerah $perangkatDaerah): JsonResponse
    {
        $this->authorize('update', $perangkatDaerah);

        $perangkatDaerah->update($request->validated());
        $perangkatDaerah->loadCount(['users', 'permintaan']);

        return ApiResponse::sukses(
            (new PerangkatDaerahResource($perangkatDaerah))->resolve(),
            'Perangkat daerah berhasil diperbarui.',
        );
    }

    public function destroy(PerangkatDaerah $perangkatDaerah): JsonResponse
    {
        $this->authorize('delete', $perangkatDaerah);

        if ($perangkatDaerah->users()->exists() || $perangkatDaerah->permintaan()->withTrashed()->exists()) {
            throw ValidationException::withMessages([
                'perangkat_daerah' => 'Perangkat daerah masih memiliki pengguna atau permintaan terkait.',
            ]);
        }

        $perangkatDaerah->delete();

        return response()->json(null, 204);
    }
}
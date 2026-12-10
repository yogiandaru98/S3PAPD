<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\SimpanUserRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\UserAdministration;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class UserController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', User::class);

        $data = $request->validate([
            'q' => ['nullable', 'string', 'max:150'],
            'page' => ['nullable', 'integer', 'min:1'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $halaman = (int) ($data['page'] ?? 1);
        $perHalaman = (int) ($data['per_page'] ?? 15);

        $query = User::query()->with('perangkatDaerah');

        if (! empty($data['q'])) {
            $cari = trim($data['q']);
            $query->where(function ($sub) use ($cari) {
                $sub->where('nama', 'like', "%{$cari}%")
                    ->orWhere('username', 'like', "%{$cari}%")
                    ->orWhere('email', 'like', "%{$cari}%");
            });
        }

        $total = (clone $query)->count();
        $items = $query->orderBy('peran')->orderBy('nama')
            ->forPage($halaman, $perHalaman)
            ->get();

        return ApiResponse::sukses(
            UserResource::collection($items)->resolve(),
            'Daftar pengguna berhasil diambil.',
            ['page' => $halaman, 'per_page' => $perHalaman, 'total' => $total],
        );
    }

    public function store(SimpanUserRequest $request): JsonResponse
    {
        $user = User::create($request->validated());
        $user->load('perangkatDaerah');

        return ApiResponse::sukses(
            (new UserResource($user))->resolve(),
            'Pengguna berhasil ditambahkan.',
            null,
            201,
        );
    }

    public function show(User $user): JsonResponse
    {
        $this->authorize('view', $user);

        $user->load('perangkatDaerah');

        return ApiResponse::sukses(
            (new UserResource($user))->resolve(),
            'Detail pengguna berhasil diambil.',
        );
    }

    public function update(SimpanUserRequest $request, User $user, UserAdministration $administration): JsonResponse
    {
        $administration->perbarui($user, $request->validated());
        $user->load('perangkatDaerah');

        return ApiResponse::sukses(
            (new UserResource($user))->resolve(),
            'Pengguna berhasil diperbarui.',
        );
    }

    public function destroy(User $user, UserAdministration $administration): JsonResponse
    {
        $this->authorize('delete', $user);

        $administration->hapus($user);

        return response()->json(null, 204);
    }
}
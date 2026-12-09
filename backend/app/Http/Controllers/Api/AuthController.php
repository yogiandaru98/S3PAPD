<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'username' => ['nullable', 'string', 'max:50'],
            'email' => ['nullable', 'email', 'max:150'],
            'password' => ['required', 'string'],
        ]);

        $field = filled($data['username'] ?? null) ? 'username' : 'email';
        $login = $data[$field] ?? null;

        if (blank($login)) {
            throw ValidationException::withMessages([
                'username' => 'Username atau email wajib diisi.',
            ]);
        }

        $key = 'api-login:'.mb_strtolower($login).'|'.$request->ip();

        if (RateLimiter::tooManyAttempts($key, 5)) {
            return ApiResponse::galat('Terlalu banyak percobaan login. Coba lagi dalam 1 menit.', 429);
        }

        $user = User::where($field, $login)->first();

        if (! $user || ! Hash::check($data['password'], $user->password)) {
            RateLimiter::hit($key, 60);

            return ApiResponse::galat('Username/email atau password salah.', 401);
        }

        RateLimiter::clear($key);

        $user->load('perangkatDaerah');

        $token = $user->createToken('mobile')->plainTextToken;

        return ApiResponse::sukses([
            'token' => $token,
            'token_type' => 'Bearer',
            'user' => (new UserResource($user))->resolve(),
        ], 'Login berhasil.');
    }

    public function logout(Request $request): JsonResponse
    {
        $token = $request->user()->currentAccessToken();

        if ($token instanceof \Laravel\Sanctum\PersonalAccessToken) {
            $token->delete();
        }

        return ApiResponse::sukses(null, 'Logout berhasil. Token telah dicabut.');
    }

    public function me(Request $request): JsonResponse
    {
        $user = $request->user()->load('perangkatDaerah');

        return ApiResponse::sukses((new UserResource($user))->resolve(), 'Profil pengguna berhasil diambil.');
    }
}

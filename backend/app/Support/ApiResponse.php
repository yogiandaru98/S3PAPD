<?php

namespace App\Support;

use Illuminate\Http\JsonResponse;

class ApiResponse
{
    /**
     * @param  mixed  $data
     * @param  array<string, mixed>|null  $meta
     */
    public static function sukses(mixed $data, string $message, ?array $meta = null, int $kode = 200): JsonResponse
    {
        return response()->json([
            'success' => true,
            'message' => $message,
            'data' => $data,
            'meta' => $meta,
        ], $kode);
    }

    /**
     * @param  array<string, array<int, string>>  $errors
     */
    public static function galat(string $message, int $kode, array $errors = []): JsonResponse
    {
        return response()->json([
            'success' => false,
            'message' => $message,
            'errors' => $errors,
        ], $kode);
    }
}

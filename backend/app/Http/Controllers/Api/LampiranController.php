<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Lampiran;
use App\Support\ApiResponse;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class LampiranController extends Controller
{
    public function unduh(Lampiran $lampiran): StreamedResponse|\Illuminate\Http\JsonResponse
    {
        $this->authorize('view', $lampiran);

        if (! Storage::disk('local')->exists($lampiran->path)) {
            return ApiResponse::galat('Berkas lampiran tidak ditemukan.', 404);
        }

        return Storage::disk('local')->download($lampiran->path, $lampiran->nama_file, [
            'Content-Type' => $lampiran->tipe,
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }
}
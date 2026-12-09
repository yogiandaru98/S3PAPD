<?php

namespace App\Http\Controllers;

use App\Models\Lampiran;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class LampiranController extends Controller
{
    public function unduh(Lampiran $lampiran): StreamedResponse
    {
        $this->authorize('view', $lampiran);

        abort_unless(Storage::disk('local')->exists($lampiran->path), 404, 'Berkas lampiran tidak ditemukan.');

        return Storage::disk('local')->download($lampiran->path, $lampiran->nama_file, [
            'Content-Type' => $lampiran->tipe,
            'X-Content-Type-Options' => 'nosniff',
        ]);
    }
}

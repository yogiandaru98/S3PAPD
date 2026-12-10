<?php

namespace App\Support;

use App\Http\Resources\PermintaanDetailResource;
use App\Models\Permintaan;

class PermintaanPayload
{
    /**
     * @return array<string, mixed>
     */
    public static function detail(Permintaan $permintaan): array
    {
        $permintaan->load([
            'perangkatDaerah',
            'pemohon',
            'developer',
            'riwayatStatus.user',
            'progresPekerjaan.user',
            'lampiran',
        ]);

        return (new PermintaanDetailResource($permintaan))->resolve();
    }
}
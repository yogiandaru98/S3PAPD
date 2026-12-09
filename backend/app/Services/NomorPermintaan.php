<?php

namespace App\Services;

use App\Models\Permintaan;

class NomorPermintaan
{
    /**
     * Nomor urut berikutnya untuk tahun berjalan, mis. REQ-2026-0001.
     * Keunikan tetap dijaga unique index; pemanggil mengulang saat bentrok.
     */
    public function berikutnya(): string
    {
        $prefix = 'REQ-'.now()->year.'-';

        $terakhir = Permintaan::withTrashed()
            ->where('nomor', 'like', $prefix.'%')
            ->orderByDesc('nomor')
            ->value('nomor');

        $urut = $terakhir ? ((int) substr($terakhir, -4)) + 1 : 1;

        return $prefix.str_pad((string) $urut, 4, '0', STR_PAD_LEFT);
    }
}

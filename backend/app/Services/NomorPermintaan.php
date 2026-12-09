<?php

namespace App\Services;

class NomorPermintaan
{
    /**
     * Nomor final dibentuk dari primary key yang sudah unik dan tidak dipakai ulang.
     * Nomor sementara dibuat sebelum insert agar kolom NOT NULL/unique tetap aman.
     */
    public function untuk(int $id): string
    {
        return 'REQ-'.now()->year.'-'.str_pad((string) $id, 4, '0', STR_PAD_LEFT);
    }

    public static function sementara(): string
    {
        return 'TMP-'.bin2hex(random_bytes(10));
    }
}
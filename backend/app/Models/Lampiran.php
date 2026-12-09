<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Lampiran extends Model
{
    protected $table = 'lampiran';

    protected $fillable = [
        'permintaan_id',
        'nama_file',
        'path',
        'ukuran',
        'tipe',
    ];

    public function permintaan(): BelongsTo
    {
        return $this->belongsTo(Permintaan::class);
    }

    public function ukuranTerbaca(): string
    {
        $kb = $this->ukuran / 1024;

        return $kb >= 1024
            ? number_format($kb / 1024, 2, ',', '.').' MB'
            : number_format($kb, 0, ',', '.').' KB';
    }
}

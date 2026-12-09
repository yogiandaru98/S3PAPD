<?php

namespace App\Models;

use App\Enums\StatusPermintaan;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use LogicException;

class RiwayatStatus extends Model
{
    public $timestamps = false;

    protected $table = 'riwayat_status';

    protected $fillable = [
        'permintaan_id',
        'status_dari',
        'status_ke',
        'user_id',
        'catatan',
        'waktu',
    ];

    protected function casts(): array
    {
        return [
            'status_dari' => StatusPermintaan::class,
            'status_ke' => StatusPermintaan::class,
            'waktu' => 'datetime',
        ];
    }

    protected static function booted(): void
    {
        static::updating(function () {
            throw new LogicException('Riwayat status bersifat permanen dan tidak boleh diubah.');
        });

        static::deleting(function () {
            throw new LogicException('Riwayat status bersifat permanen dan tidak boleh dihapus.');
        });
    }

    public function permintaan(): BelongsTo
    {
        return $this->belongsTo(Permintaan::class);
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}

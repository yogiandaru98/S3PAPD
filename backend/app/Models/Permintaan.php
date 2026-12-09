<?php

namespace App\Models;

use App\Enums\JenisPermintaan;
use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class Permintaan extends Model
{
    use HasFactory, SoftDeletes;

    protected $table = 'permintaan';

    protected $fillable = [
        'nomor',
        'judul',
        'jenis',
        'deskripsi',
        'target_tanggal',
        'prioritas',
        'status',
        'perangkat_daerah_id',
        'pemohon_id',
        'developer_id',
    ];

    protected function casts(): array
    {
        return [
            'jenis' => JenisPermintaan::class,
            'prioritas' => Prioritas::class,
            'status' => StatusPermintaan::class,
            'target_tanggal' => 'date',
        ];
    }

    public function perangkatDaerah(): BelongsTo
    {
        return $this->belongsTo(PerangkatDaerah::class);
    }

    public function pemohon(): BelongsTo
    {
        return $this->belongsTo(User::class, 'pemohon_id');
    }

    public function developer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'developer_id');
    }

    public function riwayatStatus(): HasMany
    {
        return $this->hasMany(RiwayatStatus::class)->orderBy('waktu');
    }

    public function lampiran(): HasMany
    {
        return $this->hasMany(Lampiran::class);
    }

    public function progresPekerjaan(): HasMany
    {
        return $this->hasMany(ProgresPekerjaan::class)->orderBy('created_at');
    }

    public function scopeVisibleTo(Builder $query, User $user): Builder
    {
        return match ($user->peran) {
            \App\Enums\Peran::Admin => $query,
            \App\Enums\Peran::Developer => $query->where('developer_id', $user->id),
            \App\Enums\Peran::Operator => $query->where('perangkat_daerah_id', $user->perangkat_daerah_id),
        };
    }

    public function isOverdue(): bool
    {
        return $this->target_tanggal !== null
            && $this->target_tanggal->lt(today())
            && ! in_array($this->status, [StatusPermintaan::Selesai, StatusPermintaan::Ditolak], true);
    }

    public function sudahDikerjakan(): bool
    {
        return in_array($this->status, [
            StatusPermintaan::Disetujui,
            StatusPermintaan::Dikerjakan,
            StatusPermintaan::Selesai,
        ], true);
    }
}

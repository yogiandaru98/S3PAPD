<?php

namespace App\Models;

use App\Enums\JenisPerangkatDaerah;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class PerangkatDaerah extends Model
{
    use HasFactory;

    protected $table = 'perangkat_daerah';

    protected $fillable = [
        'nama',
        'kode',
        'jenis',
    ];

    protected function casts(): array
    {
        return [
            'jenis' => JenisPerangkatDaerah::class,
        ];
    }

    public function users(): HasMany
    {
        return $this->hasMany(User::class);
    }

    public function permintaan(): HasMany
    {
        return $this->hasMany(Permintaan::class);
    }
}

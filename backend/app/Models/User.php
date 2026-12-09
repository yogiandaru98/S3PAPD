<?php

namespace App\Models;

use App\Enums\Peran;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'nama',
        'username',
        'email',
        'password',
        'peran',
        'perangkat_daerah_id',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'password' => 'hashed',
            'peran' => Peran::class,
        ];
    }

    public function perangkatDaerah(): BelongsTo
    {
        return $this->belongsTo(PerangkatDaerah::class);
    }

    public function permintaanDiajukan(): HasMany
    {
        return $this->hasMany(Permintaan::class, 'pemohon_id');
    }

    public function permintaanDitugaskan(): HasMany
    {
        return $this->hasMany(Permintaan::class, 'developer_id');
    }

    public function isAdmin(): bool
    {
        return $this->peran === Peran::Admin;
    }

    public function isDeveloper(): bool
    {
        return $this->peran === Peran::Developer;
    }

    public function isOperator(): bool
    {
        return $this->peran === Peran::Operator;
    }
}

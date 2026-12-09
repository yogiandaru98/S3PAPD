<?php

namespace App\Policies;

use App\Enums\StatusPermintaan;
use App\Models\Permintaan;
use App\Models\User;

class PermintaanPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Permintaan $permintaan): bool
    {
        return match ($user->peran) {
            \App\Enums\Peran::Admin => true,
            \App\Enums\Peran::Developer => $permintaan->developer_id === $user->id,
            \App\Enums\Peran::Operator => $permintaan->perangkat_daerah_id === $user->perangkat_daerah_id,
        };
    }

    public function create(User $user): bool
    {
        return $user->isOperator() && $user->perangkat_daerah_id !== null;
    }

    public function update(User $user, Permintaan $permintaan): bool
    {
        return $user->isOperator()
            && $permintaan->pemohon_id === $user->id
            && $permintaan->status === StatusPermintaan::Diajukan;
    }

    public function delete(User $user, Permintaan $permintaan): bool
    {
        return $this->update($user, $permintaan);
    }

    public function verifikasi(User $user, Permintaan $permintaan): bool
    {
        return $user->isAdmin();
    }

    public function tolak(User $user, Permintaan $permintaan): bool
    {
        return $this->verifikasi($user, $permintaan);
    }

    public function setujui(User $user, Permintaan $permintaan): bool
    {
        return $user->isAdmin();
    }

    public function kerjakan(User $user, Permintaan $permintaan): bool
    {
        return $user->isDeveloper()
            && $permintaan->developer_id === $user->id
            && $permintaan->status === StatusPermintaan::Disetujui;
    }

    public function selesaikan(User $user, Permintaan $permintaan): bool
    {
        return $user->isDeveloper()
            && $permintaan->developer_id === $user->id
            && $permintaan->status === StatusPermintaan::Dikerjakan;
    }

    public function tambahProgres(User $user, Permintaan $permintaan): bool
    {
        return $user->isDeveloper()
            && $permintaan->developer_id === $user->id
            && in_array($permintaan->status, [StatusPermintaan::Disetujui, StatusPermintaan::Dikerjakan], true);
    }
}

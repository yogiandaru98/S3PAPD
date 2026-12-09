<?php

namespace App\Policies;

use App\Models\PerangkatDaerah;
use App\Models\User;

class PerangkatDaerahPolicy
{
    public function viewAny(User $user): bool
    {
        return $user->isAdmin();
    }

    public function view(User $user, PerangkatDaerah $model): bool
    {
        return $user->isAdmin();
    }

    public function create(User $user): bool
    {
        return $user->isAdmin();
    }

    public function update(User $user, PerangkatDaerah $model): bool
    {
        return $user->isAdmin();
    }

    public function delete(User $user, PerangkatDaerah $model): bool
    {
        return $user->isAdmin();
    }
}

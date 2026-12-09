<?php

namespace App\Policies;

use App\Models\Lampiran;
use App\Models\User;

class LampiranPolicy
{
    public function view(User $user, Lampiran $lampiran): bool
    {
        return $user->can('view', $lampiran->permintaan);
    }

    public function delete(User $user, Lampiran $lampiran): bool
    {
        return $user->can('update', $lampiran->permintaan);
    }
}

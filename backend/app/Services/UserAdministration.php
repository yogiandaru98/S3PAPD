<?php

namespace App\Services;

use App\Enums\Peran;
use App\Models\User;
use Illuminate\Validation\ValidationException;

class UserAdministration
{
    /**
     * @param  array<string, mixed>  $data
     */
    public function perbarui(User $user, array $data): void
    {
        if (
            $user->isAdmin()
            && ($data['peran'] ?? null) !== Peran::Admin->value
            && User::where('peran', Peran::Admin->value)->count() <= 1
        ) {
            throw ValidationException::withMessages([
                'peran' => 'Admin terakhir tidak boleh diturunkan perannya.',
            ]);
        }

        if (blank($data['password'] ?? null)) {
            unset($data['password']);
        }

        $user->update($data);
    }

    public function hapus(User $user): void
    {
        if ($user->isAdmin() && User::where('peran', Peran::Admin->value)->count() <= 1) {
            throw ValidationException::withMessages([
                'user' => 'Admin terakhir tidak boleh dihapus.',
            ]);
        }

        if (
            $user->permintaanDiajukan()->withTrashed()->exists()
            || $user->permintaanDitugaskan()->withTrashed()->exists()
        ) {
            throw ValidationException::withMessages([
                'user' => 'Pengguna masih memiliki permintaan terkait dan tidak dapat dihapus.',
            ]);
        }

        $user->delete();
    }
}
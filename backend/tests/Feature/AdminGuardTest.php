<?php

namespace Tests\Feature;

use App\Enums\Peran;
use App\Enums\StatusPermintaan;
use App\Models\PerangkatDaerah;
use App\Models\Permintaan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AdminGuardTest extends TestCase
{
    use RefreshDatabase;

    public function test_admin_terakhir_tidak_bisa_diturunkan_perannya(): void
    {
        $admin = User::factory()->admin()->create([
            'username' => 'admin',
            'email' => 'admin@test.local',
        ]);

        $this->actingAs($admin)
            ->patch(route('admin.users.update', $admin), [
                'nama' => $admin->nama,
                'username' => $admin->username,
                'email' => $admin->email,
                'peran' => Peran::Developer->value,
                'perangkat_daerah_id' => null,
            ])
            ->assertRedirect()
            ->assertSessionHasErrors('peran');

        $this->assertSame(Peran::Admin, $admin->refresh()->peran);
    }

    public function test_user_dengan_permintaan_soft_deleted_tidak_bisa_dihapus(): void
    {
        $admin = User::factory()->admin()->create();
        $opd = PerangkatDaerah::factory()->create();
        $operator = User::factory()->operator()->create(['perangkat_daerah_id' => $opd->id]);
        $permintaan = Permintaan::factory()->create([
            'perangkat_daerah_id' => $opd->id,
            'pemohon_id' => $operator->id,
            'status' => StatusPermintaan::Diajukan,
        ]);
        $permintaan->delete();

        $this->actingAs($admin)
            ->delete(route('admin.users.destroy', $operator))
            ->assertRedirect()
            ->assertSessionHasErrors('user');

        $this->assertDatabaseHas('users', ['id' => $operator->id]);
    }

    public function test_opd_dengan_permintaan_soft_deleted_tidak_bisa_dihapus(): void
    {
        $admin = User::factory()->admin()->create();
        $opd = PerangkatDaerah::factory()->create();
        $pemohon = User::factory()->operator()->create([
            'perangkat_daerah_id' => PerangkatDaerah::factory()->create()->id,
        ]);
        $permintaan = Permintaan::factory()->create([
            'perangkat_daerah_id' => $opd->id,
            'pemohon_id' => $pemohon->id,
            'status' => StatusPermintaan::Diajukan,
        ]);
        $permintaan->delete();

        $this->actingAs($admin)
            ->delete(route('admin.perangkat-daerah.destroy', $opd))
            ->assertRedirect()
            ->assertSessionHasErrors('perangkat_daerah');

        $this->assertDatabaseHas('perangkat_daerah', ['id' => $opd->id]);
    }
}
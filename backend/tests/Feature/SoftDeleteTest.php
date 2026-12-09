<?php

namespace Tests\Feature;

use App\Enums\Peran;
use App\Enums\StatusPermintaan;
use App\Models\PerangkatDaerah;
use App\Models\Permintaan;
use App\Models\RiwayatStatus;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SoftDeleteTest extends TestCase
{
    use RefreshDatabase;

    private PerangkatDaerah $opdA;
    private PerangkatDaerah $opdB;
    private User $operatorA;
    private User $operatorB;

    protected function setUp(): void
    {
        parent::setUp();

        $this->opdA = PerangkatDaerah::factory()->create(['kode' => 'A']);
        $this->opdB = PerangkatDaerah::factory()->create(['kode' => 'B']);

        $this->operatorA = User::factory()->create([
            'username' => 'op.a', 'email' => 'op.a@test.local',
            'peran' => Peran::Operator, 'perangkat_daerah_id' => $this->opdA->id,
        ]);
        $this->operatorB = User::factory()->create([
            'username' => 'op.b', 'email' => 'op.b@test.local',
            'peran' => Peran::Operator, 'perangkat_daerah_id' => $this->opdB->id,
        ]);
    }

    private function permintaan(StatusPermintaan $status = StatusPermintaan::Diajukan): Permintaan
    {
        return Permintaan::factory()->create([
            'perangkat_daerah_id' => $this->opdA->id,
            'pemohon_id' => $this->operatorA->id,
            'status' => $status,
        ]);
    }

    public function test_operator_menghapus_draft_secara_soft_delete_dan_riwayat_tetap_ada(): void
    {
        $permintaan = $this->permintaan();
        $riwayat = RiwayatStatus::create([
            'permintaan_id' => $permintaan->id,
            'status_dari' => null,
            'status_ke' => 'diajukan',
            'user_id' => $this->operatorA->id,
            'catatan' => 'Permintaan diajukan.',
            'waktu' => now(),
        ]);

        $this->actingAs($this->operatorA)
            ->delete(route('permintaan.destroy', $permintaan))
            ->assertRedirect(route('permintaan.index'));

        $this->assertSoftDeleted('permintaan', ['id' => $permintaan->id]);
        $this->assertDatabaseHas('riwayat_status', ['id' => $riwayat->id]);
    }

    public function test_operator_tidak_bisa_menghapus_setelah_diverifikasi(): void
    {
        $permintaan = $this->permintaan(StatusPermintaan::Diverifikasi);

        $this->actingAs($this->operatorA)
            ->delete(route('permintaan.destroy', $permintaan))
            ->assertForbidden();

        $this->assertNotSoftDeleted('permintaan', ['id' => $permintaan->id]);
    }

    public function test_operator_tidak_bisa_menghapus_milik_opd_lain(): void
    {
        $permintaan = $this->permintaan();

        $this->actingAs($this->operatorB)
            ->delete(route('permintaan.destroy', $permintaan))
            ->assertForbidden();

        $this->assertNotSoftDeleted('permintaan', ['id' => $permintaan->id]);
    }
}
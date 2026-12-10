<?php

namespace Tests\Feature;

use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Models\Permintaan;
use App\Models\PerangkatDaerah;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ApiAdminActionTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;
    private User $operator;
    private User $developer;
    private PerangkatDaerah $opd;

    protected function setUp(): void
    {
        parent::setUp();

        $this->opd = PerangkatDaerah::factory()->create();
        $this->operator = User::factory()->create([
            'peran' => \App\Enums\Peran::Operator,
            'perangkat_daerah_id' => $this->opd->id,
        ]);
        $this->admin = User::factory()->admin()->create();
        $this->developer = User::factory()->developer()->create(['nama' => 'Developer Pilihan']);
    }

    public function test_admin_memverifikasi_lalu_menyetujui_dan_menugaskan_developer(): void
    {
        $permintaan = $this->permintaan(StatusPermintaan::Diajukan);
        Sanctum::actingAs($this->admin);

        $this->postJson('/api/permintaan/'.$permintaan->id.'/verifikasi', [
            'catatan' => 'Dokumen lengkap.',
        ])->assertOk()
            ->assertJsonPath('data.status', StatusPermintaan::Diverifikasi->value)
            ->assertJsonPath('data.aksi.setujui', true)
            ->assertJsonPath('data.aksi.verifikasi', false)
            ->assertJsonCount(1, 'data.pilihan_penugasan')
            ->assertJsonPath('data.pilihan_penugasan.0.nama', 'Developer Pilihan');

        $this->postJson('/api/permintaan/'.$permintaan->id.'/setujui', [
            'prioritas' => Prioritas::Tinggi->value,
            'developer_id' => $this->developer->id,
            'catatan' => 'Prioritas tinggi.',
        ])->assertOk()
            ->assertJsonPath('data.status', StatusPermintaan::Disetujui->value)
            ->assertJsonPath('data.prioritas', Prioritas::Tinggi->value)
            ->assertJsonPath('data.developer', 'Developer Pilihan')
            ->assertJsonPath('data.aksi.setujui', false);

        $this->assertDatabaseHas('permintaan', [
            'id' => $permintaan->id,
            'developer_id' => $this->developer->id,
            'prioritas' => Prioritas::Tinggi->value,
        ]);
    }

    public function test_penolakan_wajib_alasan_dan_mengubah_status(): void
    {
        $permintaan = $this->permintaan(StatusPermintaan::Diajukan);
        Sanctum::actingAs($this->admin);

        $this->postJson('/api/permintaan/'.$permintaan->id.'/tolak', ['catatan' => ''])
            ->assertStatus(422)
            ->assertJsonValidationErrors('catatan');

        $this->postJson('/api/permintaan/'.$permintaan->id.'/tolak', [
            'catatan' => 'Anggaran belum tersedia.',
        ])->assertOk()
            ->assertJsonPath('data.status', StatusPermintaan::Ditolak->value)
            ->assertJsonPath('data.aksi.tolak', false);
    }

    public function test_non_admin_tidak_bisa_verifikasi_tolak_atau_setujui(): void
    {
        $permintaan = $this->permintaan(StatusPermintaan::Diajukan);
        Sanctum::actingAs($this->operator);

        $this->postJson('/api/permintaan/'.$permintaan->id.'/verifikasi')->assertForbidden();
        $this->postJson('/api/permintaan/'.$permintaan->id.'/tolak', ['catatan' => 'Tidak.'])->assertForbidden();

        $this->permintaan(StatusPermintaan::Diverifikasi);
        $this->postJson('/api/permintaan/'.$permintaan->id.'/setujui', [
            'prioritas' => Prioritas::Sedang->value,
            'developer_id' => $this->developer->id,
        ])->assertForbidden();
    }

    public function test_setujui_tanpa_prioritas_atau_developer_422(): void
    {
        $permintaan = $this->permintaan(StatusPermintaan::Diverifikasi);
        Sanctum::actingAs($this->admin);

        $this->postJson('/api/permintaan/'.$permintaan->id.'/setujui', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['prioritas', 'developer_id']);
    }

    public function test_transisi_status_ilegal_422(): void
    {
        $permintaan = $this->permintaan(StatusPermintaan::Diverifikasi);
        Sanctum::actingAs($this->admin);

        $this->postJson('/api/permintaan/'.$permintaan->id.'/verifikasi')
            ->assertStatus(422)
            ->assertJsonValidationErrors('status');
    }

    private function permintaan(StatusPermintaan $status): Permintaan
    {
        return Permintaan::factory()->create([
            'perangkat_daerah_id' => $this->opd->id,
            'pemohon_id' => $this->operator->id,
            'status' => $status,
            'target_tanggal' => now()->addMonth(),
        ]);
    }
}
<?php

namespace Tests\Feature;

use App\Enums\StatusPermintaan;
use App\Models\Permintaan;
use App\Models\PerangkatDaerah;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ApiManagementTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;
    private User $operator;
    private PerangkatDaerah $opd;

    protected function setUp(): void
    {
        parent::setUp();

        $this->opd = PerangkatDaerah::factory()->create(['nama' => 'Dinas Manajemen', 'kode' => 'MGT']);
        $this->admin = User::factory()->admin()->create([
            'username' => 'adminuji',
            'email' => 'adminuji@test.local',
        ]);
        $this->operator = User::factory()->create([
            'peran' => \App\Enums\Peran::Operator,
            'perangkat_daerah_id' => $this->opd->id,
        ]);
    }

    public function test_admin_melihat_ringkasan_dan_pilihan_lengkap(): void
    {
        $this->buatPermintaan();
        Sanctum::actingAs($this->admin);

        $this->getJson('/api/ringkasan')
            ->assertOk()
            ->assertJsonPath('data.total', 1)
            ->assertJsonPath('data.ringkasan.diajukan', 1)
            ->assertJsonPath('data.label_status.diajukan', 'Diajukan')
            ->assertJsonStructure(['data' => ['terbaru', 'per_opd', 'per_prioritas', 'beban_developer']]);

        $this->getJson('/api/pilihan')
            ->assertOk()
            ->assertJsonStructure(['data' => ['jenis', 'prioritas', 'peran', 'perangkat_daerah', 'developer']])
            ->assertJsonCount(3, 'data.peran')
            ->assertJsonPath('data.perangkat_daerah.0.nama', 'Dinas Manajemen');
    }

    public function test_operator_mendapat_pilihan_dasar_tanpa_data_admin(): void
    {
        Sanctum::actingAs($this->operator);

        $this->getJson('/api/pilihan')
            ->assertOk()
            ->assertJsonCount(3, 'data.jenis')
            ->assertJsonCount(3, 'data.prioritas')
            ->assertJsonCount(0, 'data.peran')
            ->assertJsonCount(0, 'data.developer');

        $this->getJson('/api/ringkasan')
            ->assertOk()
            ->assertJsonCount(0, 'data.per_opd')
            ->assertJsonCount(0, 'data.beban_developer');
    }

    public function test_admin_mengelola_pengguna(): void
    {
        Sanctum::actingAs($this->admin);

        $this->postJson('/api/admin/users', [
            'nama' => 'Operator Baru',
            'username' => 'operatorbaru',
            'email' => 'operatorbaru@test.local',
            'password' => 'Rahasia#2026',
            'peran' => 'operator',
            'perangkat_daerah_id' => $this->opd->id,
        ])->assertCreated()
            ->assertJsonPath('data.username', 'operatorbaru')
            ->assertJsonPath('data.perangkat_daerah.nama', 'Dinas Manajemen');

        $user = User::where('username', 'operatorbaru')->firstOrFail();

        $this->getJson('/api/admin/users?q=operatorbaru')
            ->assertOk()
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('data.0.id', $user->id);

        $this->putJson('/api/admin/users/'.$user->id, [
            'nama' => 'Operator Diperbarui',
            'username' => 'operatorbaru',
            'email' => 'operatorbaru@test.local',
            'peran' => 'operator',
            'perangkat_daerah_id' => $this->opd->id,
        ])->assertOk()->assertJsonPath('data.nama', 'Operator Diperbarui');

        $this->deleteJson('/api/admin/users/'.$user->id)->assertNoContent();
        $this->assertDatabaseMissing('users', ['id' => $user->id]);
    }

    public function test_admin_terakhir_tidak_bisa_diturunkan_atau_dihapus(): void
    {
        Sanctum::actingAs($this->admin);

        $this->putJson('/api/admin/users/'.$this->admin->id, [
            'nama' => $this->admin->nama,
            'username' => $this->admin->username,
            'email' => $this->admin->email,
            'peran' => 'developer',
        ])->assertStatus(422)->assertJsonValidationErrors('peran');

        $this->deleteJson('/api/admin/users/'.$this->admin->id)->assertForbidden();
    }

    public function test_pengguna_dengan_permintaan_tidak_bisa_dihapus(): void
    {
        $this->buatPermintaan();
        Sanctum::actingAs($this->admin);

        $this->deleteJson('/api/admin/users/'.$this->operator->id)
            ->assertStatus(422)
            ->assertJsonValidationErrors('user');
    }

    public function test_admin_mengelola_perangkat_daerah(): void
    {
        Sanctum::actingAs($this->admin);

        $this->postJson('/api/admin/perangkat-daerah', [
            'nama' => 'Badan Baru',
            'kode' => 'BDR',
            'jenis' => 'badan',
        ])->assertCreated()
            ->assertJsonPath('data.kode', 'BDR')
            ->assertJsonPath('data.jenis_label', 'Badan');

        $opd = PerangkatDaerah::where('kode', 'BDR')->firstOrFail();

        $this->putJson('/api/admin/perangkat-daerah/'.$opd->id, [
            'nama' => 'Badan Diperbarui',
            'kode' => 'BDR',
            'jenis' => 'badan',
        ])->assertOk()->assertJsonPath('data.nama', 'Badan Diperbarui');

        $this->deleteJson('/api/admin/perangkat-daerah/'.$opd->id)->assertNoContent();
        $this->assertDatabaseMissing('perangkat_daerah', ['id' => $opd->id]);
    }

    public function test_perangkat_daerah_terkait_tidak_bisa_dihapus(): void
    {
        Sanctum::actingAs($this->admin);

        $this->deleteJson('/api/admin/perangkat-daerah/'.$this->opd->id)
            ->assertStatus(422)
            ->assertJsonValidationErrors('perangkat_daerah');
    }

    public function test_non_admin_tidak_bisa_mengakses_manajemen(): void
    {
        Sanctum::actingAs($this->operator);

        $this->getJson('/api/admin/users')->assertForbidden();
        $this->postJson('/api/admin/perangkat-daerah', [
            'nama' => 'X', 'kode' => 'X', 'jenis' => 'dinas',
        ])->assertForbidden();
    }

    private function buatPermintaan(): Permintaan
    {
        return Permintaan::factory()->create([
            'perangkat_daerah_id' => $this->opd->id,
            'pemohon_id' => $this->operator->id,
            'status' => StatusPermintaan::Diajukan,
            'target_tanggal' => now()->addMonth(),
        ]);
    }
}
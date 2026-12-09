<?php

namespace Tests\Feature;

use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Models\PerangkatDaerah;
use App\Models\Permintaan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ApiActionTest extends TestCase
{
    use RefreshDatabase;

    private User $dev1;
    private User $dev2;
    private User $operator;
    private Permintaan $permintaan;

    protected function setUp(): void
    {
        parent::setUp();

        $opd = PerangkatDaerah::factory()->create();
        $this->operator = User::factory()->operator()->create(['perangkat_daerah_id' => $opd->id]);
        $this->dev1 = User::factory()->developer()->create(['nama' => 'Developer Satu']);
        $this->dev2 = User::factory()->developer()->create(['nama' => 'Developer Dua']);

        $this->permintaan = Permintaan::factory()->create([
            'perangkat_daerah_id' => $opd->id,
            'pemohon_id' => $this->operator->id,
            'developer_id' => $this->dev1->id,
            'prioritas' => Prioritas::Sedang,
            'status' => StatusPermintaan::Disetujui,
            'judul' => 'Integrasi peta layanan',
        ]);
    }

    public function test_developer_terkait_bisa_kerjakan_progres_dan_selesai(): void
    {
        Sanctum::actingAs($this->dev1);

        $this->getJson('/api/permintaan/'.$this->permintaan->id)
            ->assertOk()
            ->assertJsonPath('data.aksi.kerjakan', true)
            ->assertJsonPath('data.aksi.tambah_progres', true)
            ->assertJsonPath('data.aksi.selesai', false);

        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/kerjakan', [
            'catatan' => 'Mulai mengerjakan.',
        ])->assertOk()
            ->assertJsonPath('data.status', StatusPermintaan::Dikerjakan->value)
            ->assertJsonPath('data.aksi.kerjakan', false)
            ->assertJsonPath('data.aksi.tambah_progres', true)
            ->assertJsonPath('data.aksi.selesai', true);

        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/progres', [
            'catatan' => 'Peta sudah terpasang.',
            'persentase' => 60,
        ])->assertOk()
            ->assertJsonPath('data.progres_pekerjaan.0.persentase', 60);

        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/selesai', [
            'catatan' => 'Selesai dan telah diuji.',
        ])->assertOk()
            ->assertJsonPath('data.status', StatusPermintaan::Selesai->value)
            ->assertJsonCount(2, 'data.riwayat_status');
    }

    public function test_developer_lain_dan_operator_tidak_bisa_melakukan_aksi(): void
    {
        Sanctum::actingAs($this->dev2);

        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/kerjakan')
            ->assertForbidden();

        Sanctum::actingAs($this->operator);

        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/kerjakan')
            ->assertForbidden();
    }

    public function test_aksi_tidak_tersedia_setelah_status_berubah(): void
    {
        Sanctum::actingAs($this->dev1);

        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/kerjakan')->assertOk();

        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/kerjakan')
            ->assertForbidden();

        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/selesai', [
            'catatan' => 'Selesai.',
        ])->assertOk();

        $this->getJson('/api/permintaan/'.$this->permintaan->id)
            ->assertOk()
            ->assertJsonPath('data.aksi.kerjakan', false)
            ->assertJsonPath('data.aksi.tambah_progres', false)
            ->assertJsonPath('data.aksi.selesai', false);
    }

    public function test_selesai_tanpa_catatan_422_dan_data_tidak_berubah(): void
    {
        Sanctum::actingAs($this->dev1);

        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/kerjakan')->assertOk();

        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/selesai', [
            'catatan' => '',
        ])->assertStatus(422)
            ->assertJsonValidationErrors('catatan');

        $this->assertDatabaseHas('permintaan', [
            'id' => $this->permintaan->id,
            'status' => StatusPermintaan::Dikerjakan->value,
        ]);
    }

    public function test_aksi_tanpa_token_401(): void
    {
        $this->postJson('/api/permintaan/'.$this->permintaan->id.'/kerjakan')
            ->assertUnauthorized();
    }

    public function test_pencarian_daftar_berdasarkan_judul_dan_nomor(): void
    {
        Sanctum::actingAs($this->operator);

        $this->getJson('/api/permintaan?q=peta')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $this->permintaan->id);

        $this->getJson('/api/permintaan?q='.$this->permintaan->nomor)
            ->assertOk()
            ->assertJsonCount(1, 'data');
    }
}
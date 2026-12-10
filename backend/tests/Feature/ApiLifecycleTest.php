<?php

namespace Tests\Feature;

use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Models\Lampiran;
use App\Models\Permintaan;
use App\Models\PerangkatDaerah;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ApiLifecycleTest extends TestCase
{
    use RefreshDatabase;

    private PerangkatDaerah $opd;
    private User $operator;
    private User $operatorLain;
    private User $admin;
    private User $developer;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake('local');

        $this->opd = PerangkatDaerah::factory()->create(['nama' => 'Dinas Uji', 'kode' => 'UJI']);
        $this->operator = User::factory()->create([
            'peran' => \App\Enums\Peran::Operator,
            'perangkat_daerah_id' => $this->opd->id,
        ]);
        $this->operatorLain = User::factory()->create([
            'peran' => \App\Enums\Peran::Operator,
            'perangkat_daerah_id' => PerangkatDaerah::factory()->create()->id,
        ]);
        $this->admin = User::factory()->admin()->create();
        $this->developer = User::factory()->developer()->create(['nama' => 'Developer Uji']);
    }

    private function payload(array $override = []): array
    {
        return array_merge([
            'judul' => 'Aplikasi layanan baru',
            'jenis' => 'aplikasi_baru',
            'deskripsi' => 'Kebutuhan layanan terpadu.',
            'target_tanggal' => now()->addMonth()->toDateString(),
        ], $override);
    }

    public function test_operator_membuat_permintaan_dengan_lampiran(): void
    {
        Sanctum::actingAs($this->operator);

        $respons = $this->post('/api/permintaan', $this->payload([
            'lampiran' => UploadedFile::fake()->create('usulan.pdf', 120, 'application/pdf'),
        ]), ['Accept' => 'application/json']);

        $respons->assertCreated()
            ->assertJsonPath('data.status', StatusPermintaan::Diajukan->value)
            ->assertJsonPath('data.aksi.ubah', true)
            ->assertJsonPath('data.aksi.hapus', true)
            ->assertJsonCount(1, 'data.lampiran')
            ->assertJsonCount(1, 'data.riwayat_status');

        $this->assertDatabaseHas('permintaan', [
            'pemohon_id' => $this->operator->id,
            'perangkat_daerah_id' => $this->opd->id,
            'judul' => 'Aplikasi layanan baru',
        ]);
        $lampiran = Lampiran::first();
        Storage::disk('local')->assertExists($lampiran->path);
    }

    public function test_operator_mengubah_permintaan_diajukan_miliknya(): void
    {
        $permintaan = $this->buatPermintaan($this->operator);
        Sanctum::actingAs($this->operator);

        $this->putJson('/api/permintaan/'.$permintaan->id, $this->payload([
            'judul' => 'Judul diperbarui',
            'target_tanggal' => now()->addDays(5)->toDateString(),
        ]))->assertOk()
            ->assertJsonPath('data.judul', 'Judul diperbarui');

        $this->assertDatabaseHas('permintaan', ['id' => $permintaan->id, 'judul' => 'Judul diperbarui']);
    }

    public function test_operator_tidak_bisa_mengubah_permintaan_operator_lain_atau_setelah_diverifikasi(): void
    {
        $milikLain = $this->buatPermintaan($this->operatorLain);
        $sudahDiverifikasi = $this->buatPermintaan($this->operator, StatusPermintaan::Diverifikasi);

        Sanctum::actingAs($this->operator);
        $this->putJson('/api/permintaan/'.$milikLain->id, $this->payload())->assertForbidden();
        $this->putJson('/api/permintaan/'.$sudahDiverifikasi->id, $this->payload())->assertForbidden();
    }

    public function test_operator_menghapus_permintaan_soft_delete(): void
    {
        $permintaan = $this->buatPermintaan($this->operator);
        Sanctum::actingAs($this->operator);

        $this->deleteJson('/api/permintaan/'.$permintaan->id)->assertNoContent();

        $this->assertSoftDeleted('permintaan', ['id' => $permintaan->id]);
    }

    public function test_validasi_permintaan_kosong_422(): void
    {
        Sanctum::actingAs($this->operator);

        $this->postJson('/api/permintaan', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['judul', 'jenis', 'deskripsi', 'target_tanggal']);
    }

    public function test_tanpa_token_tidak_bisa_melihat_atau_membuat(): void
    {
        $this->getJson('/api/permintaan')->assertUnauthorized();
        $this->postJson('/api/permintaan', $this->payload())->assertUnauthorized();
    }

    public function test_unggah_dan_unduh_lampiran_dengan_policy(): void
    {
        $permintaan = $this->buatPermintaan($this->operator);
        Sanctum::actingAs($this->operator);

        $this->post('/api/permintaan/'.$permintaan->id.'/lampiran', [
            'lampiran' => UploadedFile::fake()->image('bukti.png'),
        ], ['Accept' => 'application/json'])
            ->assertCreated()
            ->assertJsonCount(1, 'data.lampiran');

        $lampiran = Lampiran::firstOrFail();

        $this->get('/api/lampiran/'.$lampiran->id)
            ->assertOk()
            ->assertHeader('content-type', 'image/png');

        Sanctum::actingAs($this->operatorLain);
        $this->getJson('/api/lampiran/'.$lampiran->id)->assertForbidden();
    }

    public function test_unduh_lampiran_yang_hilang_404_json(): void
    {
        $permintaan = $this->buatPermintaan($this->operator);
        Sanctum::actingAs($this->operator);

        $this->post('/api/permintaan/'.$permintaan->id.'/lampiran', [
            'lampiran' => UploadedFile::fake()->create('hilang.pdf', 10, 'application/pdf'),
        ], ['Accept' => 'application/json'])->assertCreated();

        $lampiran = Lampiran::firstOrFail();
        Storage::disk('local')->delete($lampiran->path);

        $this->getJson('/api/lampiran/'.$lampiran->id)
            ->assertNotFound()
            ->assertJsonPath('success', false);
    }

    public function test_admin_memfilter_prioritas_opd_dan_developer(): void
    {
        $devLain = User::factory()->developer()->create();
        $opdLain = PerangkatDaerah::factory()->create();
        $operatorLain = User::factory()->create([
            'peran' => \App\Enums\Peran::Operator,
            'perangkat_daerah_id' => $opdLain->id,
        ]);

        $this->buatPermintaan($this->operator, StatusPermintaan::Disetujui, [
            'prioritas' => Prioritas::Tinggi->value,
            'developer_id' => $this->developer->id,
        ]);
        $this->buatPermintaan($operatorLain, StatusPermintaan::Disetujui, [
            'prioritas' => Prioritas::Rendah->value,
            'developer_id' => $devLain->id,
        ]);

        Sanctum::actingAs($this->admin);

        $this->getJson('/api/permintaan?prioritas=tinggi')->assertOk()->assertJsonPath('meta.total', 1);
        $this->getJson('/api/permintaan?perangkat_daerah_id='.$this->opd->id)->assertOk()->assertJsonPath('meta.total', 1);
        $this->getJson('/api/permintaan?developer_id='.$devLain->id)->assertOk()->assertJsonPath('meta.total', 1);
    }

    public function test_daftar_mengirim_label_developer_dan_terlambat(): void
    {
        $this->buatPermintaan($this->operator, StatusPermintaan::Disetujui, [
            'prioritas' => Prioritas::Sedang->value,
            'developer_id' => $this->developer->id,
            'target_tanggal' => now()->subDay(),
        ]);

        Sanctum::actingAs($this->operator);

        $this->getJson('/api/permintaan')
            ->assertOk()
            ->assertJsonPath('data.0.prioritas_label', 'Sedang')
            ->assertJsonPath('data.0.developer', 'Developer Uji')
            ->assertJsonPath('data.0.terlambat', true);
    }

    private function buatPermintaan(User $pemohon, StatusPermintaan $status = StatusPermintaan::Diajukan, array $override = []): Permintaan
    {
        return Permintaan::factory()->create(array_merge([
            'perangkat_daerah_id' => $pemohon->perangkat_daerah_id,
            'pemohon_id' => $pemohon->id,
            'status' => $status,
            'target_tanggal' => now()->addMonth(),
        ], $override));
    }
}
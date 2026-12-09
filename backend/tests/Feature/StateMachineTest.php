<?php

namespace Tests\Feature;

use App\Enums\Peran;
use App\Enums\StatusPermintaan;
use App\Models\PerangkatDaerah;
use App\Models\Permintaan;
use App\Models\RiwayatStatus;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use LogicException;
use Tests\TestCase;

class StateMachineTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;
    private User $dev1;
    private User $dev2;
    private User $operator;
    private PerangkatDaerah $opd;

    protected function setUp(): void
    {
        parent::setUp();

        $this->opd = PerangkatDaerah::factory()->create(['nama' => 'Dinas Uji', 'kode' => 'UJI']);

        $this->admin = User::factory()->admin()->create(['username' => 'admin', 'email' => 'admin@uji.local']);
        $this->dev1 = User::factory()->developer()->create(['username' => 'dev1', 'email' => 'dev1@uji.local']);
        $this->dev2 = User::factory()->developer()->create(['username' => 'dev2', 'email' => 'dev2@uji.local']);
        $this->operator = User::factory()->create([
            'username' => 'operator',
            'email' => 'operator@uji.local',
            'peran' => Peran::Operator,
            'perangkat_daerah_id' => $this->opd->id,
        ]);
    }

    private function buatPermintaan(StatusPermintaan $status = StatusPermintaan::Diajukan, ?User $developer = null): Permintaan
    {
        return Permintaan::factory()->create([
            'perangkat_daerah_id' => $this->opd->id,
            'pemohon_id' => $this->operator->id,
            'developer_id' => $developer?->id,
            'status' => $status,
        ]);
    }

    public function test_admin_verifikasi_dan_riwayat_tercatat(): void
    {
        $permintaan = $this->buatPermintaan();

        $this->actingAs($this->admin)
            ->postJson(route('permintaan.verifikasi', $permintaan), ['catatan' => 'Lengkap'])
            ->assertRedirect();

        $permintaan->refresh();
        $this->assertSame(StatusPermintaan::Diverifikasi, $permintaan->status);
        $this->assertDatabaseHas('riwayat_status', [
            'permintaan_id' => $permintaan->id,
            'status_dari' => 'diajukan',
            'status_ke' => 'diverifikasi',
            'user_id' => $this->admin->id,
        ]);
    }

    public function test_transisi_ilegal_oleh_aktor_berhak_422(): void
    {
        $permintaan = $this->buatPermintaan(StatusPermintaan::Diverifikasi);

        $this->actingAs($this->admin)
            ->postJson(route('permintaan.verifikasi', $permintaan))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['status']);
    }

    public function test_tolak_wajib_alasan(): void
    {
        $permintaan = $this->buatPermintaan();

        $this->actingAs($this->admin)
            ->postJson(route('permintaan.tolak', $permintaan), [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['catatan']);

        $this->actingAs($this->admin)
            ->postJson(route('permintaan.tolak', $permintaan), ['catatan' => 'Tidak sesuai prioritas'])
            ->assertRedirect();

        $this->assertSame(StatusPermintaan::Ditolak, $permintaan->refresh()->status);
    }

    public function test_setujui_wajib_prioritas_dan_developer(): void
    {
        $permintaan = $this->buatPermintaan(StatusPermintaan::Diverifikasi);

        $this->actingAs($this->admin)
            ->postJson(route('permintaan.setujui', $permintaan), [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['prioritas', 'developer_id']);

        $this->actingAs($this->admin)
            ->postJson(route('permintaan.setujui', $permintaan), [
                'prioritas' => 'tinggi',
                'developer_id' => $this->dev1->id,
            ])
            ->assertRedirect();

        $permintaan->refresh();
        $this->assertSame(StatusPermintaan::Disetujui, $permintaan->status);
        $this->assertSame('tinggi', $permintaan->prioritas->value);
        $this->assertSame($this->dev1->id, $permintaan->developer_id);
    }

    public function test_developer_lain_tidak_boleh_kerjakan_403(): void
    {
        $permintaan = $this->buatPermintaan(StatusPermintaan::Disetujui, $this->dev1);

        $this->actingAs($this->dev2)
            ->postJson(route('permintaan.kerjakan', $permintaan))
            ->assertStatus(403);
    }

    public function test_alur_developer_sampai_selesai(): void
    {
        $permintaan = $this->buatPermintaan(StatusPermintaan::Disetujui, $this->dev1);

        $this->actingAs($this->dev1)
            ->postJson(route('permintaan.kerjakan', $permintaan))
            ->assertRedirect();

        $this->assertSame(StatusPermintaan::Dikerjakan, $permintaan->refresh()->status);

        $this->actingAs($this->dev1)
            ->postJson(route('permintaan.selesai', $permintaan), [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['catatan']);

        $this->actingAs($this->dev1)
            ->postJson(route('permintaan.selesai', $permintaan), ['catatan' => 'Sudah diserahkan'])
            ->assertRedirect();

        $this->assertSame(StatusPermintaan::Selesai, $permintaan->refresh()->status);
    }

    public function test_operator_tidak_boleh_mengubah_status_403(): void
    {
        $permintaan = $this->buatPermintaan();

        $this->actingAs($this->operator)
            ->postJson(route('permintaan.verifikasi', $permintaan))
            ->assertStatus(403);
    }

    public function test_riwayat_status_tidak_boleh_diubah(): void
    {
        $permintaan = $this->buatPermintaan();
        $riwayat = RiwayatStatus::create([
            'permintaan_id' => $permintaan->id,
            'status_dari' => null,
            'status_ke' => 'diajukan',
            'user_id' => $this->operator->id,
            'catatan' => 'Awal',
            'waktu' => now(),
        ]);

        $this->expectException(LogicException::class);
        $riwayat->update(['catatan' => 'Diubah']);
    }

    public function test_riwayat_status_tidak_boleh_dihapus(): void
    {
        $permintaan = $this->buatPermintaan();
        $riwayat = RiwayatStatus::create([
            'permintaan_id' => $permintaan->id,
            'status_dari' => null,
            'status_ke' => 'diajukan',
            'user_id' => $this->operator->id,
            'catatan' => 'Awal',
            'waktu' => now(),
        ]);

        $this->expectException(LogicException::class);
        $riwayat->delete();
    }
}
<?php

namespace Tests\Feature;

use App\Enums\Peran;
use App\Models\Lampiran;
use App\Models\PerangkatDaerah;
use App\Models\Permintaan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class LampiranTest extends TestCase
{
    use RefreshDatabase;

    private PerangkatDaerah $opdA;
    private PerangkatDaerah $opdB;
    private User $operatorA;
    private User $operatorB;

    protected function setUp(): void
    {
        parent::setUp();

        Storage::fake('local');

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

    /** @return array<string, mixed> */
    private function dataPermintaan(array $overrides = []): array
    {
        return array_merge([
            'judul' => 'Aplikasi uji lampiran',
            'jenis' => 'aplikasi_baru',
            'deskripsi' => 'Deskripsi uji lampiran private.',
            'target_tanggal' => '2027-01-31',
        ], $overrides);
    }

    public function test_upload_lampiran_disimpan_private_dan_hanya_bisa_diunduh_pemilik_opd(): void
    {
        $file = UploadedFile::fake()->create('dokumen.pdf', 100, 'application/pdf');

        $this->actingAs($this->operatorA)
            ->post(route('permintaan.store'), $this->dataPermintaan(['lampiran' => $file]))
            ->assertRedirect();

        $permintaan = Permintaan::firstOrFail();
        $lampiran = Lampiran::firstOrFail();

        Storage::disk('local')->assertExists($lampiran->path);
        $this->assertStringStartsWith('lampiran/'.$permintaan->id, $lampiran->path);
        $this->assertSame('dokumen.pdf', $lampiran->nama_file);

        $this->actingAs($this->operatorA)
            ->get(route('lampiran.unduh', $lampiran))
            ->assertOk();

        $this->actingAs($this->operatorB)
            ->get(route('lampiran.unduh', $lampiran))
            ->assertForbidden();
    }

    public function test_ekstensi_dan_ukuran_lampiran_divalidasi(): void
    {
        $this->actingAs($this->operatorA)
            ->post(route('permintaan.store'), $this->dataPermintaan([
                'lampiran' => UploadedFile::fake()->create('shell.php', 10, 'application/x-php'),
            ]))
            ->assertStatus(302)
            ->assertSessionHasErrors('lampiran');

        $this->actingAs($this->operatorA)
            ->post(route('permintaan.store'), $this->dataPermintaan([
                'lampiran' => UploadedFile::fake()->create('besar.pdf', 3000, 'application/pdf'),
            ]))
            ->assertStatus(302)
            ->assertSessionHasErrors('lampiran');

        $this->assertSame(0, Permintaan::count());
        $this->assertSame(0, Lampiran::count());
    }
}
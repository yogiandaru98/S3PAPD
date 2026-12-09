<?php

namespace Tests\Feature;

use App\Enums\Peran;
use App\Models\Permintaan;
use App\Models\PerangkatDaerah;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class PermintaanNomorTest extends TestCase
{
    use RefreshDatabase;

    public function test_nomor_dibentuk_dari_id_dan_berurutan(): void
    {
        $opd = PerangkatDaerah::factory()->create();
        $operator = User::factory()->create([
            'peran' => Peran::Operator,
            'perangkat_daerah_id' => $opd->id,
        ]);

        $data = [
            'judul' => 'Permintaan nomor',
            'jenis' => 'aplikasi_baru',
            'deskripsi' => 'Deskripsi permintaan nomor.',
            'target_tanggal' => '2027-01-31',
        ];

        $this->actingAs($operator)->post(route('permintaan.store'), $data)->assertRedirect();
        $this->actingAs($operator)->post(route('permintaan.store'), $data)->assertRedirect();

        $nomor = Permintaan::orderBy('id')->pluck('nomor');
        $tahun = now()->year;

        $this->assertSame([
            "REQ-{$tahun}-0001",
            "REQ-{$tahun}-0002",
        ], $nomor->all());
    }
}
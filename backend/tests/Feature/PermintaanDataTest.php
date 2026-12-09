<?php

namespace Tests\Feature;

use App\Enums\Peran;
use App\Enums\StatusPermintaan;
use App\Models\PerangkatDaerah;
use App\Models\Permintaan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class PermintaanDataTest extends TestCase
{
    use RefreshDatabase;

    public function test_admin_bisa_memfilter_daftar_berdasarkan_opd_dan_developer(): void
    {
        $admin = User::factory()->admin()->create();
        $opdA = PerangkatDaerah::factory()->create(['nama' => 'OPD A']);
        $opdB = PerangkatDaerah::factory()->create(['nama' => 'OPD B']);
        $devA = User::factory()->developer()->create();
        $devB = User::factory()->developer()->create();
        $operatorA = User::factory()->operator()->create(['perangkat_daerah_id' => $opdA->id]);
        $operatorB = User::factory()->operator()->create(['perangkat_daerah_id' => $opdB->id]);

        $milikA = Permintaan::factory()->create([
            'perangkat_daerah_id' => $opdA->id,
            'pemohon_id' => $operatorA->id,
            'developer_id' => $devA->id,
            'status' => StatusPermintaan::Dikerjakan,
        ]);
        Permintaan::factory()->create([
            'perangkat_daerah_id' => $opdB->id,
            'pemohon_id' => $operatorB->id,
            'developer_id' => $devB->id,
            'status' => StatusPermintaan::Dikerjakan,
        ]);

        $this->actingAs($admin)
            ->getJson(route('permintaan.data', ['perangkat_daerah_id' => $opdA->id]))
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $milikA->id);

        $this->actingAs($admin)
            ->getJson(route('permintaan.data', ['developer_id' => $devB->id]))
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonMissing(['id' => $milikA->id]);
    }

    public function test_operator_tidak_bisa_menggunakan_filter_admin_untuk_melihat_opd_lain(): void
    {
        $opdA = PerangkatDaerah::factory()->create();
        $opdB = PerangkatDaerah::factory()->create();
        $operator = User::factory()->operator()->create(['perangkat_daerah_id' => $opdA->id]);
        $operatorB = User::factory()->operator()->create(['perangkat_daerah_id' => $opdB->id]);
        Permintaan::factory()->create([
            'perangkat_daerah_id' => $opdB->id,
            'pemohon_id' => $operatorB->id,
        ]);

        $this->actingAs($operator)
            ->getJson(route('permintaan.data', ['perangkat_daerah_id' => $opdB->id]))
            ->assertOk()
            ->assertJsonCount(0, 'data');
    }
}
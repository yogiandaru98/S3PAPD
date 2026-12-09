<?php

namespace Tests\Feature;

use App\Enums\StatusPermintaan;
use App\Models\Permintaan;
use Illuminate\Support\Carbon;
use Tests\TestCase;

class PermintaanModelTest extends TestCase
{
    public function test_target_tanggal_hari_ini_belum_dianggap_terlambat(): void
    {
        $permintaan = new Permintaan([
            'target_tanggal' => today()->toDateString(),
            'status' => StatusPermintaan::Dikerjakan,
        ]);

        $this->assertFalse($permintaan->isOverdue());
    }

    public function test_target_tanggal_kemarin_dianggap_terlambat(): void
    {
        $permintaan = new Permintaan([
            'target_tanggal' => today()->subDay()->toDateString(),
            'status' => StatusPermintaan::Dikerjakan,
        ]);

        $this->assertTrue($permintaan->isOverdue());
    }

    public function test_permintaan_selesai_tidak_dianggap_terlambat(): void
    {
        $permintaan = new Permintaan([
            'target_tanggal' => Carbon::now()->subWeek()->toDateString(),
            'status' => StatusPermintaan::Selesai,
        ]);

        $this->assertFalse($permintaan->isOverdue());
    }
}
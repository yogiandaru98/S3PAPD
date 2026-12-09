<?php

namespace Tests\Feature;

use App\Models\Permintaan;
use App\Models\PerangkatDaerah;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class SeederTest extends TestCase
{
    use RefreshDatabase;

    public function test_seeder_membuat_akun_dan_distribusi_wajib(): void
    {
        $this->seed();

        $this->assertSame(5, PerangkatDaerah::count());
        $this->assertSame(15, Permintaan::count());
        $this->assertSame(8, User::count());

        $admin = User::where('username', 'admin')->firstOrFail();
        $this->assertTrue(Hash::check('Admin#2026', $admin->password));
        $this->assertSame('diskominfo', strtolower($admin->perangkatDaerah->kode));

        foreach (['dev1', 'dev2'] as $username) {
            $dev = User::where('username', $username)->firstOrFail();
            $this->assertTrue(Hash::check('Dev#2026', $dev->password));
        }

        $operatorDinas = User::where('username', 'operator.dinas')->firstOrFail();
        $this->assertTrue(Hash::check('Operator#2026', $operatorDinas->password));
        $this->assertSame('DINAS-A', $operatorDinas->perangkatDaerah->kode);

        $this->assertSame(3, Permintaan::where('status', 'diajukan')->count());
        $this->assertSame(2, Permintaan::where('status', 'diverifikasi')->count());
        $this->assertSame(2, Permintaan::where('status', 'ditolak')->count());
        $this->assertSame(2, Permintaan::where('status', 'disetujui')->count());
        $this->assertSame(3, Permintaan::where('status', 'dikerjakan')->count());
        $this->assertSame(3, Permintaan::where('status', 'selesai')->count());

        $this->assertSame(3, Permintaan::whereHas('perangkatDaerah', fn ($q) => $q->where('kode', 'DISKOMINFO'))->count());
        $this->assertSame(1, Permintaan::where('status', 'dikerjakan')->whereDate('target_tanggal', '<', today())->count());
        $this->assertDatabaseHas('progres_pekerjaan', ['persentase' => 40]);
    }
}
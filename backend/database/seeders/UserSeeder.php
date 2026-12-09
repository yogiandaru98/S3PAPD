<?php

namespace Database\Seeders;

use App\Enums\Peran;
use App\Models\PerangkatDaerah;
use App\Models\User;
use Illuminate\Database\Seeder;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        $diskominfo = PerangkatDaerah::where('kode', 'DISKOMINFO')->firstOrFail();

        $users = [
            ['nama' => 'Admin Diskominfo', 'username' => 'admin', 'email' => 'admin@diskominfo.test', 'password' => 'Admin#2026', 'peran' => Peran::Admin, 'opd' => $diskominfo],
            ['nama' => 'Developer Satu', 'username' => 'dev1', 'email' => 'dev1@diskominfo.test', 'password' => 'Dev#2026', 'peran' => Peran::Developer, 'opd' => $diskominfo],
            ['nama' => 'Developer Dua', 'username' => 'dev2', 'email' => 'dev2@diskominfo.test', 'password' => 'Dev#2026', 'peran' => Peran::Developer, 'opd' => $diskominfo],

            ['nama' => 'Operator Dinas A', 'username' => 'operator.dinas', 'email' => 'operator.dinas@contoh.test', 'password' => 'Operator#2026', 'peran' => Peran::Operator, 'opd' => PerangkatDaerah::where('kode', 'DINAS-A')->firstOrFail()],
            ['nama' => 'Operator Kecamatan B', 'username' => 'operator.kecamatan', 'email' => 'operator.kecamatan@contoh.test', 'password' => 'Operator#2026', 'peran' => Peran::Operator, 'opd' => PerangkatDaerah::where('kode', 'KEC-B')->firstOrFail()],

            ['nama' => 'Operator Diskominfo', 'username' => 'operator.diskominfo', 'email' => 'operator.diskominfo@contoh.test', 'password' => 'Operator#2026', 'peran' => Peran::Operator, 'opd' => $diskominfo],
            ['nama' => 'Operator Badan C', 'username' => 'operator.badan', 'email' => 'operator.badan@contoh.test', 'password' => 'Operator#2026', 'peran' => Peran::Operator, 'opd' => PerangkatDaerah::where('kode', 'BADAN-C')->firstOrFail()],
            ['nama' => 'Operator Kecamatan D', 'username' => 'operator.kecamatan2', 'email' => 'operator.kecamatan2@contoh.test', 'password' => 'Operator#2026', 'peran' => Peran::Operator, 'opd' => PerangkatDaerah::where('kode', 'KEC-D')->firstOrFail()],
        ];

        foreach ($users as $data) {
            $user = User::updateOrCreate(
                ['username' => $data['username']],
                [
                    'nama' => $data['nama'],
                    'email' => $data['email'],
                    'password' => $data['password'],
                    'peran' => $data['peran'],
                    'perangkat_daerah_id' => $data['opd']->id,
                ],
            );

        }
    }
}

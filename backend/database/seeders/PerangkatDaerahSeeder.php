<?php

namespace Database\Seeders;

use App\Enums\JenisPerangkatDaerah;
use App\Models\PerangkatDaerah;
use Illuminate\Database\Seeder;

class PerangkatDaerahSeeder extends Seeder
{
    public function run(): void
    {
        $data = [
            ['nama' => 'Dinas Komunikasi dan Informatika', 'kode' => 'DISKOMINFO', 'jenis' => JenisPerangkatDaerah::Dinas],
            ['nama' => 'Dinas Contoh A', 'kode' => 'DINAS-A', 'jenis' => JenisPerangkatDaerah::Dinas],
            ['nama' => 'Badan Contoh C', 'kode' => 'BADAN-C', 'jenis' => JenisPerangkatDaerah::Badan],
            ['nama' => 'Kecamatan Contoh B', 'kode' => 'KEC-B', 'jenis' => JenisPerangkatDaerah::Kecamatan],
            ['nama' => 'Kecamatan Contoh D', 'kode' => 'KEC-D', 'jenis' => JenisPerangkatDaerah::Kecamatan],
        ];

        foreach ($data as $opd) {
            PerangkatDaerah::updateOrCreate(['kode' => $opd['kode']], $opd);
        }
    }
}

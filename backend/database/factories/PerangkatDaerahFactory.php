<?php

namespace Database\Factories;

use App\Enums\JenisPerangkatDaerah;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

/**
 * @extends \Illuminate\Database\Eloquent\Factories\Factory<\App\Models\PerangkatDaerah>
 */
class PerangkatDaerahFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        $nama = fake()->unique()->company();

        return [
            'nama' => $nama,
            'kode' => Str::upper(Str::slug($nama, '-')),
            'jenis' => fake()->randomElement(JenisPerangkatDaerah::cases()),
        ];
    }
}

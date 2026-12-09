<?php

namespace Database\Factories;

use App\Enums\JenisPermintaan;
use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Models\PerangkatDaerah;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends \Illuminate\Database\Eloquent\Factories\Factory<\App\Models\Permintaan>
 */
class PermintaanFactory extends Factory
{
    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'nomor' => 'REQ-'.now()->year.'-'.str_pad((string) fake()->unique()->numberBetween(1, 9999), 4, '0', STR_PAD_LEFT),
            'judul' => fake()->sentence(4),
            'jenis' => fake()->randomElement(JenisPermintaan::cases()),
            'deskripsi' => fake()->paragraph(),
            'target_tanggal' => now()->addMonth()->toDateString(),
            'prioritas' => null,
            'status' => StatusPermintaan::Diajukan,
            'perangkat_daerah_id' => PerangkatDaerah::factory(),
            'pemohon_id' => User::factory()->operator(),
            'developer_id' => null,
        ];
    }

    public function untuk(User $operator, User $developer): static
    {
        return $this->state(fn () => [
            'perangkat_daerah_id' => $operator->perangkat_daerah_id,
            'pemohon_id' => $operator->id,
            'developer_id' => $developer->id,
            'prioritas' => Prioritas::Sedang,
            'status' => StatusPermintaan::Disetujui,
        ]);
    }
}

<?php

namespace Database\Factories;

use App\Enums\Peran;
use App\Models\PerangkatDaerah;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

/**
 * @extends \Illuminate\Database\Eloquent\Factories\Factory<\App\Models\User>
 */
class UserFactory extends Factory
{
    protected static ?string $password;

    /** @return array<string, mixed> */
    public function definition(): array
    {
        return [
            'nama' => fake()->name(),
            'username' => Str::lower(fake()->unique()->userName()),
            'email' => fake()->unique()->safeEmail(),
            'password' => static::$password ??= Hash::make('password'),
            'peran' => Peran::Operator,
            'perangkat_daerah_id' => PerangkatDaerah::factory(),
        ];
    }

    public function admin(): static
    {
        return $this->state(fn () => ['peran' => Peran::Admin, 'perangkat_daerah_id' => null]);
    }

    public function developer(): static
    {
        return $this->state(fn () => ['peran' => Peran::Developer, 'perangkat_daerah_id' => null]);
    }

    public function operator(): static
    {
        return $this->state(fn () => ['peran' => Peran::Operator]);
    }
}

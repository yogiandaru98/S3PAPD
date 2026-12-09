<?php

namespace App\Http\Requests;

use App\Enums\JenisPerangkatDaerah;
use App\Models\PerangkatDaerah;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class SimpanPerangkatDaerahRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('create', PerangkatDaerah::class);
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        /** @var PerangkatDaerah|null $perangkatDaerah */
        $perangkatDaerah = $this->route('perangkat_daerah');

        return [
            'nama' => ['required', 'string', 'max:150'],
            'kode' => ['required', 'string', 'max:50', Rule::unique('perangkat_daerah', 'kode')->ignore($perangkatDaerah?->id)],
            'jenis' => ['required', Rule::enum(JenisPerangkatDaerah::class)],
        ];
    }
}

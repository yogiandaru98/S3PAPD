<?php

namespace App\Http\Requests;

use App\Enums\Peran;
use App\Enums\Prioritas;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class SetujuiPermintaanRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('setujui', $this->route('permintaan'));
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'prioritas' => ['required', Rule::enum(Prioritas::class)],
            'developer_id' => [
                'required',
                'integer',
                Rule::exists('users', 'id')->where('peran', Peran::Developer->value),
            ],
            'catatan' => ['nullable', 'string', 'max:1000'],
        ];
    }

    /** @return array<string, string> */
    public function messages(): array
    {
        return [
            'prioritas.required' => 'Prioritas wajib ditetapkan sebelum menyetujui permintaan.',
            'developer_id.required' => 'Developer wajib ditugaskan sebelum menyetujui permintaan.',
            'developer_id.exists' => 'Developer yang dipilih tidak valid.',
        ];
    }
}

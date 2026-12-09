<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class ProgresPekerjaanRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('tambahProgres', $this->route('permintaan'));
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'catatan' => ['required', 'string', 'max:2000'],
            'persentase' => ['nullable', 'integer', 'min:0', 'max:100'],
        ];
    }

    /** @return array<string, string> */
    public function attributes(): array
    {
        return [
            'catatan' => 'catatan progres',
            'persentase' => 'persentase',
        ];
    }
}

<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class SelesaikanPermintaanRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('selesaikan', $this->route('permintaan'));
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'catatan' => ['required', 'string', 'max:2000'],
        ];
    }

    /** @return array<string, string> */
    public function messages(): array
    {
        return [
            'catatan.required' => 'Catatan penyelesaian wajib diisi.',
        ];
    }
}

<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class KerjakanPermintaanRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('kerjakan', $this->route('permintaan'));
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'catatan' => ['nullable', 'string', 'max:1000'],
        ];
    }

    /** @return array<string, string> */
    public function attributes(): array
    {
        return [
            'catatan' => 'catatan',
        ];
    }
}
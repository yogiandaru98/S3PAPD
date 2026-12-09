<?php

namespace App\Http\Requests;

use App\Enums\JenisPermintaan;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdatePermintaanRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('update', $this->route('permintaan'));
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'judul' => ['required', 'string', 'max:150'],
            'jenis' => ['required', Rule::enum(JenisPermintaan::class)],
            'deskripsi' => ['required', 'string', 'max:5000'],
            'target_tanggal' => ['required', 'date'],
            'lampiran' => ['nullable', 'file', 'mimes:pdf,jpg,jpeg,png', 'extensions:pdf,jpg,jpeg,png', 'max:2048'],
        ];
    }

    /** @return array<string, string> */
    public function attributes(): array
    {
        return [
            'judul' => 'judul permintaan',
            'jenis' => 'jenis permintaan',
            'deskripsi' => 'deskripsi kebutuhan',
            'target_tanggal' => 'target tanggal',
            'lampiran' => 'lampiran',
        ];
    }
}

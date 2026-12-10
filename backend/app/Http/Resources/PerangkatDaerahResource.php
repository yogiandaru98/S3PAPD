<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PerangkatDaerahResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'nama' => $this->nama,
            'kode' => $this->kode,
            'jenis' => $this->jenis->value,
            'jenis_label' => $this->jenis->label(),
            'jumlah_pengguna' => $this->whenCounted('users', fn () => $this->users_count),
            'jumlah_permintaan' => $this->whenCounted('permintaan', fn () => $this->permintaan_count),
        ];
    }
}
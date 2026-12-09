<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'nama' => $this->nama,
            'username' => $this->username,
            'email' => $this->email,
            'peran' => $this->peran->value,
            'peran_label' => $this->peran->label(),
            'perangkat_daerah' => $this->perangkatDaerah ? [
                'id' => $this->perangkatDaerah->id,
                'nama' => $this->perangkatDaerah->nama,
                'kode' => $this->perangkatDaerah->kode,
            ] : null,
        ];
    }
}

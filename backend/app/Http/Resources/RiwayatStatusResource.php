<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class RiwayatStatusResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'status_dari' => $this->status_dari?->value,
            'status_ke' => $this->status_ke->value,
            'status_ke_label' => $this->status_ke->label(),
            'user' => $this->user?->nama,
            'catatan' => $this->catatan,
            'waktu' => $this->waktu?->toIso8601String(),
        ];
    }
}

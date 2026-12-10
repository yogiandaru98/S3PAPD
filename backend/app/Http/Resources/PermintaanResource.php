<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PermintaanResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'nomor' => $this->nomor,
            'judul' => $this->judul,
            'jenis' => $this->jenis->value,
            'jenis_label' => $this->jenis->label(),
            'status' => $this->status->value,
            'status_label' => $this->status->label(),
            'prioritas' => $this->prioritas?->value,
            'prioritas_label' => $this->prioritas?->label(),
            'perangkat_daerah' => $this->perangkatDaerah?->nama,
            'developer' => $this->developer?->nama,
            'target_tanggal' => $this->target_tanggal?->format('Y-m-d'),
            'terlambat' => $this->isOverdue(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}

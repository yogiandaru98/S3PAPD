<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PermintaanDetailResource extends JsonResource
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
            'deskripsi' => $this->deskripsi,
            'status' => $this->status->value,
            'status_label' => $this->status->label(),
            'prioritas' => $this->prioritas?->value,
            'perangkat_daerah' => $this->perangkatDaerah?->nama,
            'pemohon' => $this->pemohon?->nama,
            'developer' => $this->developer?->nama,
            'target_tanggal' => $this->target_tanggal?->format('Y-m-d'),
            'updated_at' => $this->updated_at?->toIso8601String(),
            'aksi' => [
                'kerjakan' => $request->user()?->can('kerjakan', $this->resource) ?? false,
                'tambah_progres' => $request->user()?->can('tambahProgres', $this->resource) ?? false,
                'selesai' => $request->user()?->can('selesaikan', $this->resource) ?? false,
            ],
            'riwayat_status' => RiwayatStatusResource::collection($this->whenLoaded('riwayatStatus')),
            'progres_pekerjaan' => $this->whenLoaded('progresPekerjaan', fn () => $this->progresPekerjaan->map(fn ($progres) => [
                'id' => $progres->id,
                'catatan' => $progres->catatan,
                'persentase' => $progres->persentase,
                'user' => $progres->user?->nama,
                'created_at' => $progres->created_at?->toIso8601String(),
            ])),
            'lampiran' => $this->whenLoaded('lampiran', fn () => $this->lampiran->map(fn ($file) => [
                'id' => $file->id,
                'nama_file' => $file->nama_file,
                'ukuran' => $file->ukuran,
                'tipe' => $file->tipe,
            ])),
        ];
    }
}

<?php

namespace App\Http\Resources;

use App\Enums\StatusPermintaan;
use App\Models\User;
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
            'prioritas_label' => $this->prioritas?->label(),
            'perangkat_daerah' => $this->perangkatDaerah?->nama,
            'pemohon' => $this->pemohon?->nama,
            'developer' => $this->developer?->nama,
            'target_tanggal' => $this->target_tanggal?->format('Y-m-d'),
            'terlambat' => $this->isOverdue(),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
            'aksi' => [
                'ubah' => $request->user()?->can('update', $this->resource) ?? false,
                'hapus' => $request->user()?->can('delete', $this->resource) ?? false,
                'verifikasi' => ($request->user()?->can('verifikasi', $this->resource) ?? false)
                    && $this->status === StatusPermintaan::Diajukan,
                'tolak' => ($request->user()?->can('tolak', $this->resource) ?? false)
                    && $this->status === StatusPermintaan::Diajukan,
                'setujui' => ($request->user()?->can('setujui', $this->resource) ?? false)
                    && $this->status === StatusPermintaan::Diverifikasi,
                'kerjakan' => $request->user()?->can('kerjakan', $this->resource) ?? false,
                'tambah_progres' => $request->user()?->can('tambahProgres', $this->resource) ?? false,
                'selesai' => $request->user()?->can('selesaikan', $this->resource) ?? false,
            ],
            'pilihan_penugasan' => $this->when(
                $request->user()?->isAdmin() === true && $this->status === StatusPermintaan::Diverifikasi,
                fn () => User::query()
                    ->where('peran', 'developer')
                    ->withCount(['permintaanDitugaskan as tugas_aktif' => fn ($query) => $query
                        ->whereIn('status', [StatusPermintaan::Disetujui->value, StatusPermintaan::Dikerjakan->value])])
                    ->orderBy('nama')
                    ->get()
                    ->map(fn (User $developer) => [
                        'id' => $developer->id,
                        'nama' => $developer->nama,
                        'tugas_aktif' => $developer->tugas_aktif,
                    ]),
            ),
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

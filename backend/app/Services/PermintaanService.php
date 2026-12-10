<?php

namespace App\Services;

use App\Enums\StatusPermintaan;
use App\Models\Lampiran;
use App\Models\Permintaan;
use App\Models\RiwayatStatus;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;

class PermintaanService
{
    public function __construct(private readonly NomorPermintaan $nomor)
    {
    }

    /**
     * @param  array{judul: string, jenis: string, deskripsi: string, target_tanggal: string}  $data
     */
    public function buat(User $pemohon, array $data, ?UploadedFile $lampiran = null): Permintaan
    {
        return DB::transaction(function () use ($pemohon, $data, $lampiran) {
            $permintaan = Permintaan::create([
                'nomor' => NomorPermintaan::sementara(),
                'judul' => $data['judul'],
                'jenis' => $data['jenis'],
                'deskripsi' => $data['deskripsi'],
                'target_tanggal' => $data['target_tanggal'],
                'status' => StatusPermintaan::Diajukan,
                'perangkat_daerah_id' => $pemohon->perangkat_daerah_id,
                'pemohon_id' => $pemohon->id,
            ]);

            $permintaan->update([
                'nomor' => $this->nomor->untuk($permintaan->id),
            ]);

            RiwayatStatus::create([
                'permintaan_id' => $permintaan->id,
                'status_dari' => null,
                'status_ke' => StatusPermintaan::Diajukan,
                'user_id' => $pemohon->id,
                'catatan' => 'Permintaan diajukan oleh operator.',
                'waktu' => now(),
            ]);

            if ($lampiran) {
                $this->simpanLampiran($permintaan, $lampiran);
            }

            return $permintaan;
        });
    }

    /**
     * @param  array{judul: string, jenis: string, deskripsi: string, target_tanggal: string}  $data
     */
    public function perbarui(Permintaan $permintaan, array $data, ?UploadedFile $lampiran = null): Permintaan
    {
        return DB::transaction(function () use ($permintaan, $data, $lampiran) {
            $permintaan->update([
                'judul' => $data['judul'],
                'jenis' => $data['jenis'],
                'deskripsi' => $data['deskripsi'],
                'target_tanggal' => $data['target_tanggal'],
            ]);

            if ($lampiran) {
                $this->simpanLampiran($permintaan, $lampiran);
            }

            return $permintaan;
        });
    }

    public function simpanLampiran(Permintaan $permintaan, UploadedFile $file): Lampiran
    {
        $path = $file->store('lampiran/'.$permintaan->id, 'local');

        return Lampiran::create([
            'permintaan_id' => $permintaan->id,
            'nama_file' => $file->getClientOriginalName(),
            'path' => $path,
            'ukuran' => $file->getSize(),
            'tipe' => $file->getMimeType() ?? 'application/octet-stream',
        ]);
    }
}
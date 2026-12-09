<?php

namespace App\Services;

use App\Enums\Peran;
use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Models\Permintaan;
use App\Models\RiwayatStatus;
use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class StatusTransitionService
{
    /**
     * Satu-satunya pintu perubahan status permintaan.
     * Format: status asal => [status tujuan => peran yang berhak].
     *
     * @var array<string, array<string, string>>
     */
    public const TRANSISI = [
        'diajukan' => [
            'diverifikasi' => 'admin',
            'ditolak' => 'admin',
        ],
        'diverifikasi' => [
            'disetujui' => 'admin',
        ],
        'disetujui' => [
            'dikerjakan' => 'developer',
        ],
        'dikerjakan' => [
            'selesai' => 'developer',
        ],
    ];

    /**
     * @param  array{catatan?: ?string, prioritas?: ?Prioritas, developer_id?: ?int}  $data
     */
    public function transisi(Permintaan $permintaan, StatusPermintaan $tujuan, User $aktor, array $data = []): Permintaan
    {
        return DB::transaction(function () use ($permintaan, $tujuan, $aktor, $data) {
            /** @var Permintaan $terkunci */
            $terkunci = Permintaan::whereKey($permintaan->getKey())->lockForUpdate()->firstOrFail();
            $asal = $terkunci->status;
            $peranBerhak = self::TRANSISI[$asal->value][$tujuan->value] ?? null;

            if ($peranBerhak === null) {
                throw ValidationException::withMessages([
                    'status' => "Perpindahan status dari \"{$asal->label()}\" ke \"{$tujuan->label()}\" tidak diizinkan.",
                ]);
            }

            if ($aktor->peran->value !== $peranBerhak) {
                throw new AuthorizationException('Anda tidak berhak melakukan perpindahan status ini.');
            }

            if ($aktor->isDeveloper() && $terkunci->developer_id !== $aktor->id) {
                throw new AuthorizationException('Permintaan ini bukan tugas Anda.');
            }

            $catatan = trim((string) ($data['catatan'] ?? ''));

            if (in_array($tujuan, [StatusPermintaan::Ditolak, StatusPermintaan::Selesai], true) && $catatan === '') {
                $label = $tujuan === StatusPermintaan::Ditolak ? 'Alasan penolakan' : 'Catatan penyelesaian';

                throw ValidationException::withMessages([
                    'catatan' => "{$label} wajib diisi.",
                ]);
            }

            if ($tujuan === StatusPermintaan::Disetujui) {
                $prioritas = $data['prioritas'] ?? null;
                $developerId = $data['developer_id'] ?? null;

                $errors = [];
                if (! $prioritas instanceof Prioritas) {
                    $errors['prioritas'] = 'Prioritas wajib ditetapkan sebelum menyetujui permintaan.';
                }
                if (! $developerId) {
                    $errors['developer_id'] = 'Developer wajib ditugaskan sebelum menyetujui permintaan.';
                } elseif (! User::whereKey($developerId)->where('peran', Peran::Developer->value)->exists()) {
                    $errors['developer_id'] = 'Developer yang dipilih tidak valid.';
                }
                if ($errors !== []) {
                    throw ValidationException::withMessages($errors);
                }

                $terkunci->prioritas = $prioritas;
                $terkunci->developer_id = (int) $developerId;
            }

            $terkunci->status = $tujuan;
            $terkunci->save();

            RiwayatStatus::create([
                'permintaan_id' => $terkunci->id,
                'status_dari' => $asal,
                'status_ke' => $tujuan,
                'user_id' => $aktor->id,
                'catatan' => $catatan !== '' ? $catatan : null,
                'waktu' => now(),
            ]);

            return $terkunci->refresh();
        });
    }
}

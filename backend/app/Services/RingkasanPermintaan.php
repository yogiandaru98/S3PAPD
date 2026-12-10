<?php

namespace App\Services;

use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Models\Permintaan;
use App\Models\PerangkatDaerah;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class RingkasanPermintaan
{
    /**
     * @return array{
     *     ringkasan: array<string, int>,
     *     total: int,
     *     terlambat: int,
     *     terbaru: \Illuminate\Support\Collection<int, Permintaan>,
     *     perPerangkatDaerah: \Illuminate\Support\Collection,
     *     perPrioritas: \Illuminate\Support\Collection,
     *     bebanDeveloper: \Illuminate\Support\Collection
     * }
     */
    public function untuk(User $user): array
    {
        $dasar = Permintaan::query()->visibleTo($user);

        $perStatus = (clone $dasar)
            ->select('status', DB::raw('count(*) as total'))
            ->groupBy('status')
            ->pluck('total', 'status');

        $ringkasan = [];
        foreach (StatusPermintaan::cases() as $status) {
            $ringkasan[$status->value] = (int) ($perStatus[$status->value] ?? 0);
        }

        $terlambat = (clone $dasar)
            ->whereDate('target_tanggal', '<', today())
            ->whereNotIn('status', [StatusPermintaan::Selesai->value, StatusPermintaan::Ditolak->value])
            ->count();

        $terbaru = (clone $dasar)
            ->with(['perangkatDaerah', 'developer'])
            ->orderByDesc('updated_at')
            ->limit(5)
            ->get();

        $perPerangkatDaerah = collect();
        $perPrioritas = collect();
        $bebanDeveloper = collect();

        if ($user->isAdmin()) {
            $perPerangkatDaerah = PerangkatDaerah::query()
                ->withCount(['permintaan' => fn ($query) => $query])
                ->orderBy('nama')
                ->get();

            $perPrioritas = (clone $dasar)
                ->whereNotNull('prioritas')
                ->select('prioritas', DB::raw('count(*) as total'))
                ->groupBy('prioritas')
                ->pluck('total', 'prioritas');

            $perPrioritas = collect(Prioritas::cases())
                ->mapWithKeys(fn (Prioritas $prioritas) => [
                    $prioritas->value => (int) ($perPrioritas[$prioritas->value] ?? 0),
                ]);

            $bebanDeveloper = User::query()
                ->where('peran', 'developer')
                ->withCount(['permintaanDitugaskan as tugas_aktif' => fn ($query) => $query
                    ->whereIn('status', [StatusPermintaan::Disetujui->value, StatusPermintaan::Dikerjakan->value])])
                ->orderBy('nama')
                ->get();
        }

        return [
            'ringkasan' => $ringkasan,
            'total' => array_sum($ringkasan),
            'terlambat' => $terlambat,
            'terbaru' => $terbaru,
            'perPerangkatDaerah' => $perPerangkatDaerah,
            'perPrioritas' => $perPrioritas,
            'bebanDeveloper' => $bebanDeveloper,
        ];
    }
}
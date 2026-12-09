<?php

namespace App\Http\Controllers;

use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Models\Permintaan;
use App\Models\PerangkatDaerah;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\View\View;

class DashboardController extends Controller
{
    public function __invoke(Request $request): View
    {
        $user = $request->user();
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

            $bebanDeveloper = \App\Models\User::query()
                ->where('peran', 'developer')
                ->withCount(['permintaanDitugaskan as tugas_aktif' => fn ($query) => $query
                    ->whereIn('status', [StatusPermintaan::Disetujui->value, StatusPermintaan::Dikerjakan->value])])
                ->orderBy('nama')
                ->get();
        }

        return view('dashboard', compact(
            'ringkasan',
            'terlambat',
            'terbaru',
            'perPerangkatDaerah',
            'perPrioritas',
            'bebanDeveloper',
        ));
    }
}

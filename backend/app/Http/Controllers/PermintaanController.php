<?php

namespace App\Http\Controllers;

use App\Enums\JenisPermintaan;
use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Http\Requests\StorePermintaanRequest;
use App\Http\Requests\UpdatePermintaanRequest;
use App\Models\Lampiran;
use App\Models\Permintaan;
use App\Models\RiwayatStatus;
use App\Services\NomorPermintaan;
use Illuminate\Database\QueryException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\View\View;

class PermintaanController extends Controller
{
    public function index(Request $request): View
    {
        $this->authorize('viewAny', Permintaan::class);

        return view('permintaan.index', [
            'statuses' => StatusPermintaan::options(),
            'prioritas' => Prioritas::options(),
            'jenis' => JenisPermintaan::options(),
        ]);
    }

    public function data(Request $request): JsonResponse
    {
        $this->authorize('viewAny', Permintaan::class);

        $query = Permintaan::query()
            ->with(['perangkatDaerah', 'developer'])
            ->visibleTo($request->user());

        if ($request->filled('status')) {
            $query->where('status', $request->string('status')->toString());
        }

        if ($request->filled('prioritas')) {
            $query->where('prioritas', $request->string('prioritas')->toString());
        }

        if ($request->filled('q')) {
            $cari = '%'.$request->string('q')->toString().'%';
            $query->where(function ($sub) use ($cari) {
                $sub->where('nomor', 'like', $cari)
                    ->orWhere('judul', 'like', $cari);
            });
        }

        $rows = $query->orderByDesc('updated_at')->limit(500)->get()->map(fn (Permintaan $item) => [
            'id' => $item->id,
            'nomor' => $item->nomor,
            'judul' => $item->judul,
            'jenis' => $item->jenis->label(),
            'status' => $item->status->value,
            'status_label' => $item->status->label(),
            'status_warna' => $item->status->warna(),
            'prioritas' => $item->prioritas?->label(),
            'prioritas_warna' => $item->prioritas?->warna(),
            'perangkat_daerah' => $item->perangkatDaerah?->nama,
            'developer' => $item->developer?->nama,
            'target_tanggal' => $item->target_tanggal?->format('d/m/Y'),
            'terlambat' => $item->isOverdue(),
            'updated_at' => $item->updated_at?->format('d/m/Y H:i'),
            'url' => route('permintaan.show', $item),
        ]);

        return response()->json(['data' => $rows]);
    }

    public function create(): View
    {
        $this->authorize('create', Permintaan::class);

        return view('permintaan.create', [
            'jenis' => JenisPermintaan::options(),
        ]);
    }

    public function store(StorePermintaanRequest $request, NomorPermintaan $nomor): RedirectResponse
    {
        $data = $request->validated();

        $permintaan = DB::transaction(function () use ($request, $data, $nomor) {
            $percobaan = 0;

            do {
                try {
                    $permintaan = Permintaan::create([
                        'nomor' => $nomor->berikutnya(),
                        'judul' => $data['judul'],
                        'jenis' => $data['jenis'],
                        'deskripsi' => $data['deskripsi'],
                        'target_tanggal' => $data['target_tanggal'],
                        'status' => StatusPermintaan::Diajukan,
                        'perangkat_daerah_id' => $request->user()->perangkat_daerah_id,
                        'pemohon_id' => $request->user()->id,
                    ]);
                    break;
                } catch (QueryException $e) {
                    if (++$percobaan >= 3) {
                        throw $e;
                    }
                }
            } while (true);

            RiwayatStatus::create([
                'permintaan_id' => $permintaan->id,
                'status_dari' => null,
                'status_ke' => StatusPermintaan::Diajukan,
                'user_id' => $request->user()->id,
                'catatan' => 'Permintaan diajukan oleh operator.',
                'waktu' => now(),
            ]);

            $this->simpanLampiran($request, $permintaan);

            return $permintaan;
        });

        return redirect()
            ->route('permintaan.show', $permintaan)
            ->with('status', "Permintaan {$permintaan->nomor} berhasil diajukan.");
    }

    public function show(Permintaan $permintaan): View
    {
        $this->authorize('view', $permintaan);

        $permintaan->load([
            'perangkatDaerah',
            'pemohon',
            'developer',
            'riwayatStatus.user',
            'progresPekerjaan.user',
            'lampiran',
        ]);

        return view('permintaan.show', [
            'permintaan' => $permintaan,
            'developers' => $permintaan->status === StatusPermintaan::Diverifikasi
                ? \App\Models\User::where('peran', 'developer')->orderBy('nama')->get()
                : collect(),
            'prioritas' => Prioritas::options(),
        ]);
    }

    public function edit(Permintaan $permintaan): View
    {
        $this->authorize('update', $permintaan);

        return view('permintaan.edit', [
            'permintaan' => $permintaan,
            'jenis' => JenisPermintaan::options(),
        ]);
    }

    public function update(UpdatePermintaanRequest $request, Permintaan $permintaan): RedirectResponse
    {
        $data = $request->validated();

        DB::transaction(function () use ($request, $data, $permintaan) {
            $permintaan->update([
                'judul' => $data['judul'],
                'jenis' => $data['jenis'],
                'deskripsi' => $data['deskripsi'],
                'target_tanggal' => $data['target_tanggal'],
            ]);

            $this->simpanLampiran($request, $permintaan);
        });

        return redirect()
            ->route('permintaan.show', $permintaan)
            ->with('status', 'Permintaan berhasil diperbarui.');
    }

    public function destroy(Permintaan $permintaan): RedirectResponse
    {
        $this->authorize('delete', $permintaan);

        $permintaan->delete();

        return redirect()
            ->route('permintaan.index')
            ->with('status', 'Permintaan berhasil dihapus.');
    }

    private function simpanLampiran(Request $request, Permintaan $permintaan): void
    {
        if (! $request->hasFile('lampiran')) {
            return;
        }

        $file = $request->file('lampiran');
        $path = $file->store('lampiran/'.$permintaan->id, 'local');

        Lampiran::create([
            'permintaan_id' => $permintaan->id,
            'nama_file' => $file->getClientOriginalName(),
            'path' => $path,
            'ukuran' => $file->getSize(),
            'tipe' => $file->getMimeType() ?? 'application/octet-stream',
        ]);
    }
}

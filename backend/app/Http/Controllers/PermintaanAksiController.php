<?php

namespace App\Http\Controllers;

use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Http\Requests\ProgresPekerjaanRequest;
use App\Http\Requests\SelesaikanPermintaanRequest;
use App\Http\Requests\SetujuiPermintaanRequest;
use App\Http\Requests\TolakPermintaanRequest;
use App\Models\Permintaan;
use App\Models\ProgresPekerjaan;
use App\Services\StatusTransitionService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;

class PermintaanAksiController extends Controller
{
    public function __construct(private readonly StatusTransitionService $transisi)
    {
    }

    public function verifikasi(Request $request, Permintaan $permintaan): RedirectResponse
    {
        $this->authorize('verifikasi', $permintaan);

        $this->transisi->transisi($permintaan, StatusPermintaan::Diverifikasi, $request->user(), [
            'catatan' => $request->input('catatan'),
        ]);

        return back()->with('status', 'Permintaan berhasil diverifikasi.');
    }

    public function tolak(TolakPermintaanRequest $request, Permintaan $permintaan): RedirectResponse
    {
        $this->transisi->transisi($permintaan, StatusPermintaan::Ditolak, $request->user(), [
            'catatan' => $request->validated('catatan'),
        ]);

        return back()->with('status', 'Permintaan ditolak.');
    }

    public function setujui(SetujuiPermintaanRequest $request, Permintaan $permintaan): RedirectResponse
    {
        $data = $request->validated();

        $this->transisi->transisi($permintaan, StatusPermintaan::Disetujui, $request->user(), [
            'prioritas' => Prioritas::from($data['prioritas']),
            'developer_id' => (int) $data['developer_id'],
            'catatan' => $data['catatan'] ?? null,
        ]);

        return back()->with('status', 'Permintaan disetujui dan developer telah ditugaskan.');
    }

    public function kerjakan(Request $request, Permintaan $permintaan): RedirectResponse
    {
        $this->authorize('kerjakan', $permintaan);

        $this->transisi->transisi($permintaan, StatusPermintaan::Dikerjakan, $request->user(), [
            'catatan' => $request->input('catatan'),
        ]);

        return back()->with('status', 'Permintaan mulai dikerjakan.');
    }

    public function selesai(SelesaikanPermintaanRequest $request, Permintaan $permintaan): RedirectResponse
    {
        $this->transisi->transisi($permintaan, StatusPermintaan::Selesai, $request->user(), [
            'catatan' => $request->validated('catatan'),
        ]);

        return back()->with('status', 'Permintaan telah diselesaikan.');
    }

    public function progres(ProgresPekerjaanRequest $request, Permintaan $permintaan): RedirectResponse
    {
        $data = $request->validated();

        ProgresPekerjaan::create([
            'permintaan_id' => $permintaan->id,
            'user_id' => $request->user()->id,
            'catatan' => $data['catatan'],
            'persentase' => $data['persentase'] ?? null,
            'created_at' => now(),
        ]);

        return back()->with('status', 'Catatan progres berhasil ditambahkan.');
    }
}

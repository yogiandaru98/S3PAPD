<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\SimpanPerangkatDaerahRequest;
use App\Models\PerangkatDaerah;
use Illuminate\Http\RedirectResponse;
use Illuminate\View\View;

class PerangkatDaerahController extends Controller
{
    public function index(): View
    {
        $this->authorize('viewAny', PerangkatDaerah::class);

        $perangkatDaerah = PerangkatDaerah::query()
            ->withCount(['users', 'permintaan'])
            ->orderBy('nama')
            ->paginate(15);

        return view('admin.perangkat-daerah.index', compact('perangkatDaerah'));
    }

    public function create(): View
    {
        $this->authorize('create', PerangkatDaerah::class);

        return view('admin.perangkat-daerah.create', [
            'perangkatDaerah' => new PerangkatDaerah(),
            'jenis' => \App\Enums\JenisPerangkatDaerah::options(),
        ]);
    }

    public function store(SimpanPerangkatDaerahRequest $request): RedirectResponse
    {
        PerangkatDaerah::create($request->validated());

        return redirect()->route('admin.perangkat-daerah.index')
            ->with('status', 'Perangkat daerah berhasil ditambahkan.');
    }

    public function edit(PerangkatDaerah $perangkatDaerah): View
    {
        $this->authorize('update', $perangkatDaerah);

        return view('admin.perangkat-daerah.edit', [
            'perangkatDaerah' => $perangkatDaerah,
            'jenis' => \App\Enums\JenisPerangkatDaerah::options(),
        ]);
    }

    public function update(SimpanPerangkatDaerahRequest $request, PerangkatDaerah $perangkatDaerah): RedirectResponse
    {
        $perangkatDaerah->update($request->validated());

        return redirect()->route('admin.perangkat-daerah.index')
            ->with('status', 'Perangkat daerah berhasil diperbarui.');
    }

    public function destroy(PerangkatDaerah $perangkatDaerah): RedirectResponse
    {
        $this->authorize('delete', $perangkatDaerah);

        if ($perangkatDaerah->users()->exists() || $perangkatDaerah->permintaan()->withTrashed()->exists()) {
            return back()->withErrors([
                'perangkat_daerah' => 'Perangkat daerah masih memiliki pengguna atau permintaan terkait.',
            ]);
        }

        $perangkatDaerah->delete();

        return redirect()->route('admin.perangkat-daerah.index')
            ->with('status', 'Perangkat daerah berhasil dihapus.');
    }
}

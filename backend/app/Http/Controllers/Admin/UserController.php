<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Http\Requests\SimpanUserRequest;
use App\Enums\Peran;
use App\Models\PerangkatDaerah;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class UserController extends Controller
{
    public function index(Request $request): View
    {
        $this->authorize('viewAny', User::class);

        $users = User::query()
            ->with('perangkatDaerah')
            ->when($request->filled('q'), function ($query) use ($request) {
                $cari = '%'.$request->string('q')->toString().'%';
                $query->where(function ($sub) use ($cari) {
                    $sub->where('nama', 'like', $cari)
                        ->orWhere('username', 'like', $cari)
                        ->orWhere('email', 'like', $cari);
                });
            })
            ->orderBy('peran')
            ->orderBy('nama')
            ->paginate(15)
            ->withQueryString();

        return view('admin.users.index', compact('users'));
    }

    public function create(): View
    {
        $this->authorize('create', User::class);

        return view('admin.users.create', [
            'user' => new User(),
            'perangkatDaerah' => PerangkatDaerah::orderBy('nama')->get(),
            'peran' => \App\Enums\Peran::options(),
        ]);
    }

    public function store(SimpanUserRequest $request): RedirectResponse
    {
        User::create($request->validated());

        return redirect()->route('admin.users.index')->with('status', 'Pengguna berhasil ditambahkan.');
    }

    public function edit(User $user): View
    {
        $this->authorize('update', $user);

        return view('admin.users.edit', [
            'user' => $user,
            'perangkatDaerah' => PerangkatDaerah::orderBy('nama')->get(),
            'peran' => \App\Enums\Peran::options(),
        ]);
    }

    public function update(SimpanUserRequest $request, User $user): RedirectResponse
    {
        $data = $request->validated();

        if (
            $user->isAdmin()
            && ($data['peran'] ?? null) !== Peran::Admin->value
            && User::where('peran', Peran::Admin->value)->count() <= 1
        ) {
            return back()->withErrors([
                'peran' => 'Admin terakhir tidak boleh diturunkan perannya.',
            ])->withInput();
        }

        if (blank($data['password'] ?? null)) {
            unset($data['password']);
        }

        $user->update($data);

        return redirect()->route('admin.users.index')->with('status', 'Pengguna berhasil diperbarui.');
    }

    public function destroy(User $user): RedirectResponse
    {
        $this->authorize('delete', $user);

        if ($user->isAdmin() && User::where('peran', 'admin')->count() <= 1) {
            return back()->withErrors(['user' => 'Admin terakhir tidak boleh dihapus.']);
        }

        if ($user->permintaanDiajukan()->withTrashed()->exists() || $user->permintaanDitugaskan()->withTrashed()->exists()) {
            return back()->withErrors(['user' => 'Pengguna masih memiliki permintaan terkait dan tidak dapat dihapus.']);
        }

        $user->delete();

        return redirect()->route('admin.users.index')->with('status', 'Pengguna berhasil dihapus.');
    }
}

@extends('layouts.app')

@section('title', 'Kelola Pengguna')

@section('content')
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h1 class="h4 mb-0">Kelola Pengguna</h1>
            <p class="text-muted small mb-0">Admin dapat menambah, mengubah, dan menghapus pengguna.</p>
        </div>
        <a href="{{ route('admin.users.create') }}" class="btn btn-primary btn-sm">+ Tambah Pengguna</a>
    </div>

    <div class="card mb-3">
        <div class="card-body">
            <form method="GET" action="{{ route('admin.users.index') }}" class="row g-2">
                <div class="col-12 col-md-6">
                    <input type="search" name="q" value="{{ request('q') }}" class="form-control form-control-sm" placeholder="Cari nama, username, atau email">
                </div>
                <div class="col-12 col-md-2">
                    <button class="btn btn-outline-primary btn-sm w-100" type="submit">Cari</button>
                </div>
            </form>
        </div>
    </div>

    <div class="card">
        <div class="table-responsive">
            <table class="table table-striped align-middle mb-0">
                <thead class="table-light">
                    <tr><th>Nama</th><th>Username</th><th>Email</th><th>Peran</th><th>Perangkat Daerah</th><th>Aksi</th></tr>
                </thead>
                <tbody>
                    @forelse($users as $user)
                        <tr>
                            <td>{{ $user->nama }}</td>
                            <td>{{ $user->username }}</td>
                            <td class="small">{{ $user->email }}</td>
                            <td><span class="badge text-bg-secondary">{{ $user->peran->label() }}</span></td>
                            <td class="small">{{ $user->perangkatDaerah?->nama ?? '-' }}</td>
                            <td class="text-nowrap">
                                <a href="{{ route('admin.users.edit', $user) }}" class="btn btn-outline-primary btn-sm">Ubah</a>
                                @if($user->id !== auth()->id())
                                    <form method="POST" action="{{ route('admin.users.destroy', $user) }}" class="d-inline"
                                          onsubmit="return confirm('Hapus pengguna ini?');">
                                        @csrf
                                        @method('DELETE')
                                        <button type="submit" class="btn btn-outline-danger btn-sm">Hapus</button>
                                    </form>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="6" class="text-center text-muted py-3">Belum ada pengguna.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
        @if($users->hasPages())
            <div class="card-footer bg-white">{{ $users->links() }}</div>
        @endif
    </div>
@endsection

@extends('layouts.app')

@section('title', 'Pengguna')

@section('content')
    <div class="page-heading">
        <div class="page-heading__main">
            <p class="context-line">Administrasi<span class="dot">·</span>{{ $users->total() }} pengguna</p>
            <h1 class="page-title">Kelola pengguna</h1>
            <p class="page-lede">Atur akses admin, developer, dan operator perangkat daerah.</p>
        </div>
        <div class="page-actions">
            <a href="{{ route('admin.users.create') }}" class="btn btn-primary">
                <x-icon name="plus" :size="16" /> Tambah pengguna
            </a>
        </div>
    </div>

    <div class="admin-toolbar">
        <form method="GET" action="{{ route('admin.users.index') }}" class="admin-search" role="search">
            <label class="visually-hidden" for="q">Cari pengguna</label>
            <input id="q" type="search" name="q" value="{{ request('q') }}" class="form-control"
                   placeholder="Cari nama, username, atau email..." autocomplete="off">
            <button class="btn btn-outline-secondary" type="submit">
                <x-icon name="search" :size="15" /> Cari
            </button>
        </form>
        @if(request()->filled('q'))
            <a href="{{ route('admin.users.index') }}" class="refresh-link">Hapus filter</a>
        @endif
    </div>

    <div class="panel">
        <div class="panel__body panel__body--flush">
            <div class="table-responsive">
                <table class="data-table">
                    <caption class="visually-hidden">Daftar pengguna S3PAPD</caption>
                    <thead>
                        <tr>
                            <th scope="col">Nama</th>
                            <th scope="col" class="cell-hide-mobile">Email</th>
                            <th scope="col">Peran</th>
                            <th scope="col" class="cell-hide-mobile">Perangkat daerah</th>
                            <th scope="col" style="text-align:right;">Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($users as $user)
                            <tr>
                                <td class="cell-title">
                                    <div class="data-table__title">
                                        <span style="font-size:12.5px; font-weight:700;">{{ $user->nama }}</span>
                                        <span class="data-table__meta">@ {{ $user->username }}</span>
                                    </div>
                                </td>
                                <td class="cell-hide-mobile muted">{{ $user->email }}</td>
                                <td class="cell-status">
                                    <span class="status-badge {{ $user->isAdmin() ? 'status-badge--disetujui' : ($user->isDeveloper() ? 'status-badge--diverifikasi' : 'status-badge--diajukan') }}">
                                        <span class="status-badge__dot" aria-hidden="true"></span>{{ $user->peran->label() }}
                                    </span>
                                </td>
                                <td class="cell-hide-mobile muted">{{ $user->perangkatDaerah?->nama ?? '-' }}</td>
                                <td class="cell-actions data-table__actions">
                                    <a href="{{ route('admin.users.edit', $user) }}" class="btn btn-outline-primary btn-sm">Ubah</a>
                                    @if($user->id !== auth()->id())
                                        <form method="POST" action="{{ route('admin.users.destroy', $user) }}" class="d-inline"
                                              data-confirm="Hapus pengguna {{ $user->nama }}? Tindakan ini tidak dapat dibatalkan."
                                              data-confirm-label="Hapus pengguna">
                                            @csrf
                                            @method('DELETE')
                                            <button type="submit" class="btn btn-outline-danger btn-sm">Hapus</button>
                                        </form>
                                    @endif
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="5" class="data-table__empty">
                                    <x-empty-state icon="users" title="Belum ada pengguna" message="Tambahkan admin, developer, atau operator untuk mulai bekerja." />
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
        @if($users->hasPages())
            <div class="panel__footer">{{ $users->links() }}</div>
        @endif
    </div>
@endsection
@extends('layouts.app')

@section('title', 'Perangkat Daerah')

@section('content')
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h1 class="h4 mb-0">Perangkat Daerah</h1>
            <p class="text-muted small mb-0">Master data dinas, badan, dan kecamatan.</p>
        </div>
        <a href="{{ route('admin.perangkat-daerah.create') }}" class="btn btn-primary btn-sm">+ Tambah</a>
    </div>

    <div class="card">
        <div class="table-responsive">
            <table class="table table-striped align-middle mb-0">
                <thead class="table-light">
                    <tr><th>Nama</th><th>Kode</th><th>Jenis</th><th>Pengguna</th><th>Permintaan</th><th>Aksi</th></tr>
                </thead>
                <tbody>
                    @forelse($perangkatDaerah as $opd)
                        <tr>
                            <td>{{ $opd->nama }}</td>
                            <td><code>{{ $opd->kode }}</code></td>
                            <td><span class="badge text-bg-secondary">{{ $opd->jenis->label() }}</span></td>
                            <td>{{ $opd->users_count }}</td>
                            <td>{{ $opd->permintaan_count }}</td>
                            <td class="text-nowrap">
                                <a href="{{ route('admin.perangkat-daerah.edit', $opd) }}" class="btn btn-outline-primary btn-sm">Ubah</a>
                                <form method="POST" action="{{ route('admin.perangkat-daerah.destroy', $opd) }}" class="d-inline"
                                      onsubmit="return confirm('Hapus perangkat daerah ini?');">
                                    @csrf
                                    @method('DELETE')
                                    <button type="submit" class="btn btn-outline-danger btn-sm">Hapus</button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="6" class="text-center text-muted py-3">Belum ada data.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
        @if($perangkatDaerah->hasPages())
            <div class="card-footer bg-white">{{ $perangkatDaerah->links() }}</div>
        @endif
    </div>
@endsection

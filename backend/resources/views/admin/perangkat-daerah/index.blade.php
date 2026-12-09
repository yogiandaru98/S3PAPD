@extends('layouts.app')

@section('title', 'Perangkat daerah')

@section('content')
    <div class="page-heading">
        <div class="page-heading__main">
            <p class="context-line">Administrasi<span class="dot">·</span>{{ $perangkatDaerah->total() }} instansi</p>
            <h1 class="page-title">Perangkat daerah</h1>
            <p class="page-lede">Kelola master data dinas, badan, dan kecamatan yang dapat mengajukan permintaan.</p>
        </div>
        <div class="page-actions">
            <a href="{{ route('admin.perangkat-daerah.create') }}" class="btn btn-primary">
                <x-icon name="plus" :size="16" /> Tambah instansi
            </a>
        </div>
    </div>

    <div class="panel">
        <div class="panel__body panel__body--flush">
            <div class="table-responsive">
                <table class="data-table">
                    <caption class="visually-hidden">Daftar perangkat daerah</caption>
                    <thead>
                        <tr>
                            <th scope="col">Nama</th>
                            <th scope="col" class="cell-hide-mobile">Kode</th>
                            <th scope="col" class="cell-hide-mobile">Jenis</th>
                            <th scope="col" class="cell-hide-mobile">Pengguna</th>
                            <th scope="col" class="cell-hide-mobile">Permintaan</th>
                            <th scope="col" style="text-align:right;">Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($perangkatDaerah as $opd)
                            <tr>
                                <td class="cell-title">
                                    <div class="data-table__title">
                                        <span style="font-size:12.5px; font-weight:700;">{{ $opd->nama }}</span>
                                        <span class="data-table__meta">{{ $opd->kode }} · {{ $opd->jenis->label() }} · {{ $opd->users_count }} pengguna · {{ $opd->permintaan_count }} permintaan</span>
                                    </div>
                                </td>
                                <td class="cell-hide-mobile"><code style="font-size:11px; color:var(--muted);">{{ $opd->kode }}</code></td>
                                <td class="cell-hide-mobile">
                                    <span class="status-badge status-badge--diajukan"><span class="status-badge__dot" aria-hidden="true"></span>{{ $opd->jenis->label() }}</span>
                                </td>
                                <td class="cell-hide-mobile num">{{ $opd->users_count }}</td>
                                <td class="cell-hide-mobile num">{{ $opd->permintaan_count }}</td>
                                <td class="cell-actions data-table__actions">
                                    <a href="{{ route('admin.perangkat-daerah.edit', $opd) }}" class="btn btn-outline-primary btn-sm">Ubah</a>
                                    <form method="POST" action="{{ route('admin.perangkat-daerah.destroy', $opd) }}" class="d-inline"
                                          data-confirm="Hapus {{ $opd->nama }}? Instansi dengan pengguna atau permintaan terkait tidak dapat dihapus."
                                          data-confirm-label="Hapus instansi">
                                        @csrf
                                        @method('DELETE')
                                        <button type="submit" class="btn btn-outline-danger btn-sm">Hapus</button>
                                    </form>
                                </td>
                            </tr>
                        @empty
                            <tr>
                                <td colspan="6" class="data-table__empty">
                                    <x-empty-state icon="building" title="Belum ada perangkat daerah" message="Tambahkan instansi agar operator dapat mengajukan permintaan." />
                                </td>
                            </tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
        @if($perangkatDaerah->hasPages())
            <div class="panel__footer">{{ $perangkatDaerah->links() }}</div>
        @endif
    </div>
@endsection
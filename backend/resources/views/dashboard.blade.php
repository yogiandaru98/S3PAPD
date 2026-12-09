@extends('layouts.app')

@section('title', 'Dashboard')

@section('content')
    @php
        $labelStatus = \App\Enums\StatusPermintaan::options();
        $warnaStatus = [];
        foreach (\App\Enums\StatusPermintaan::cases() as $status) {
            $warnaStatus[$status->value] = $status->warna();
        }
    @endphp

    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h1 class="h4 mb-0">Dashboard</h1>
            <p class="text-muted small mb-0">Ringkasan permintaan sesuai hak akses Anda.</p>
        </div>
        @if(auth()->user()->isOperator())
            <a href="{{ route('permintaan.create') }}" class="btn btn-primary btn-sm">+ Ajukan Permintaan</a>
        @endif
    </div>

    <div class="row g-2 g-md-3 mb-3">
        @foreach($ringkasan as $status => $jumlah)
            <div class="col-6 col-md-4 col-xl-2">
                <div class="card stat-card h-100">
                    <div class="card-body py-3">
                        <div class="text-muted small">{{ $labelStatus[$status] ?? $status }}</div>
                        <div class="fs-3 fw-semibold">{{ $jumlah }}</div>
                        <span class="badge text-bg-{{ $warnaStatus[$status] ?? 'secondary' }}">{{ $status }}</span>
                    </div>
                </div>
            </div>
        @endforeach
    </div>

    <div class="row g-3 mb-3">
        <div class="col-12 col-md-4">
            <div class="card h-100">
                <div class="card-body">
                    <div class="text-muted small">Terlambat dari target</div>
                    <div class="fs-3 fw-semibold text-danger">{{ $terlambat }}</div>
                    <div class="small text-muted">Target tanggal sudah lewat dan belum selesai/ditolak.</div>
                </div>
            </div>
        </div>
        @if(auth()->user()->isAdmin())
            <div class="col-12 col-md-8">
                <div class="card h-100">
                    <div class="card-body">
                        <div class="text-muted small mb-2">Beban developer aktif (Disetujui + Dikerjakan)</div>
                        <div class="d-flex flex-wrap gap-2">
                            @forelse($bebanDeveloper as $dev)
                                <span class="badge text-bg-light border">{{ $dev->nama }}: {{ $dev->tugas_aktif }} tugas</span>
                            @empty
                                <span class="text-muted small">Belum ada developer.</span>
                            @endforelse
                        </div>
                    </div>
                </div>
            </div>
        @endif
    </div>

    @if(auth()->user()->isAdmin())
        <div class="row g-3 mb-3">
            <div class="col-12 col-lg-7">
                <div class="card h-100">
                    <div class="card-header bg-white fw-semibold">Permintaan per Perangkat Daerah</div>
                    <div class="table-responsive">
                        <table class="table table-sm mb-0">
                            <thead class="table-light">
                                <tr><th>Perangkat Daerah</th><th>Jenis</th><th class="text-end">Jumlah</th></tr>
                            </thead>
                            <tbody>
                                @forelse($perPerangkatDaerah as $opd)
                                    <tr>
                                        <td>{{ $opd->nama }}</td>
                                        <td class="text-muted small">{{ $opd->jenis->label() }}</td>
                                        <td class="text-end">{{ $opd->permintaan_count }}</td>
                                    </tr>
                                @empty
                                    <tr><td colspan="3" class="text-center text-muted py-3">Belum ada data.</td></tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
            <div class="col-12 col-lg-5">
                <div class="card h-100">
                    <div class="card-header bg-white fw-semibold">Permintaan per Prioritas</div>
                    <div class="card-body">
                        @php $labelPrioritas = \App\Enums\Prioritas::options(); @endphp
                        @forelse($perPrioritas as $prioritas => $jumlah)
                            <div class="d-flex justify-content-between border-bottom py-2">
                                <span>{{ $labelPrioritas[$prioritas] ?? $prioritas }}</span>
                                <span class="fw-semibold">{{ $jumlah }}</span>
                            </div>
                        @empty
                            <p class="text-muted small mb-0">Belum ada permintaan berprioritas.</p>
                        @endforelse
                    </div>
                </div>
            </div>
        </div>
    @endif

    <div class="card">
        <div class="card-header bg-white d-flex justify-content-between align-items-center">
            <span class="fw-semibold">Permintaan terbaru</span>
            <a href="{{ route('permintaan.index') }}" class="small">Lihat semua</a>
        </div>
        <div class="table-responsive">
            <table class="table table-sm mb-0 align-middle">
                <thead class="table-light">
                    <tr><th>Nomor</th><th>Judul</th><th>Perangkat Daerah</th><th>Status</th><th>Diperbarui</th></tr>
                </thead>
                <tbody>
                    @forelse($terbaru as $item)
                        <tr>
                            <td class="text-nowrap"><a href="{{ route('permintaan.show', $item) }}">{{ $item->nomor }}</a></td>
                            <td>{{ \Illuminate\Support\Str::limit($item->judul, 50) }}</td>
                            <td class="small">{{ $item->perangkatDaerah?->nama }}</td>
                            <td><span class="badge text-bg-{{ $item->status->warna() }}">{{ $item->status->label() }}</span></td>
                            <td class="small text-nowrap">{{ $item->updated_at?->format('d/m/Y H:i') }}</td>
                        </tr>
                    @empty
                        <tr><td colspan="5" class="text-center text-muted py-3">Belum ada permintaan.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
@endsection

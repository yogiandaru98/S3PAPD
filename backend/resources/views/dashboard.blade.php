@extends('layouts.app')

@section('title', 'Ringkasan')

@php
    $labelStatus = \App\Enums\StatusPermintaan::options();
    $totalSemua = array_sum($ringkasan);
    $namaDepan = explode(' ', trim(auth()->user()->nama))[0];
    $jam = (int) now()->format('H');
    $salam = $jam < 11 ? 'Selamat pagi' : ($jam < 15 ? 'Selamat siang' : ($jam < 18 ? 'Selamat sore' : 'Selamat malam'));
@endphp

@section('content')
    <div class="page-heading">
        <div class="page-heading__main">
            <p class="context-line">{{ $salam }}, {{ $namaDepan }}<span class="dot">·</span>{{ now()->translatedFormat('l, j F Y') }}</p>
            <h1 class="page-title">Ringkasan permintaan aplikasi</h1>
            <p class="page-lede">
                @if(auth()->user()->isAdmin())
                    Pantau antrean verifikasi, beban developer, dan permintaan yang melewati target tanggal.
                @elseif(auth()->user()->isDeveloper())
                    Permintaan yang ditugaskan kepada Anda beserta tenggat terdekat.
                @else
                    Status usulan dari {{ auth()->user()->perangkatDaerah?->nama ?? 'perangkat daerah Anda' }}.
                @endif
            </p>
        </div>
        <div class="page-actions">
            <a href="{{ route('permintaan.index') }}" class="btn btn-outline-secondary">
                <x-icon name="inbox" :size="16" /> Semua permintaan
            </a>
            @if(auth()->user()->isOperator())
                <a href="{{ route('permintaan.create') }}" class="btn btn-primary">
                    <x-icon name="plus" :size="16" /> Ajukan permintaan
                </a>
            @endif
        </div>
    </div>

    <section class="panel status-overview" aria-labelledby="status-overview-title">
        <div class="panel__body">
            <div class="d-flex flex-wrap justify-content-between align-items-start gap-2">
                <div>
                    <h2 id="status-overview-title" class="section-label">Sebaran status</h2>
                    <p style="margin-top:4px; font-size:20px; font-weight:800; letter-spacing:-.04em;" class="num">
                        {{ $totalSemua }} permintaan
                        @if($terlambat > 0)
                            <span class="status-badge status-badge--ditolak" style="vertical-align:2px;">
                                <span class="status-badge__dot" aria-hidden="true"></span>{{ $terlambat }} terlambat
                            </span>
                        @endif
                    </p>
                </div>
                <a href="{{ route('permintaan.index') }}" class="refresh-link">
                    Lihat daftar <x-icon name="arrow-right" :size="13" />
                </a>
            </div>

            <div class="status-rail">
                @foreach($ringkasan as $status => $jumlah)
                    <a class="status-rail__item" href="{{ route('permintaan.index', ['status' => $status]) }}">
                        <span class="status-rail__value num">{{ $jumlah }}</span>
                        <span class="status-rail__label">{{ $labelStatus[$status] ?? $status }}</span>
                        <span class="status-rail__bar" aria-hidden="true">
                            <span class="status-rail__bar-seg status-rail__bar-seg--{{ $status }}"
                                  style="width: {{ $totalSemua > 0 ? max(4, round($jumlah / $totalSemua * 100)) : 0 }}%"></span>
                        </span>
                    </a>
                @endforeach
            </div>
        </div>
    </section>

    <div class="metric-grid">
        <div class="metric">
            <div class="metric__copy">
                <span class="metric__label">Melewati target tanggal</span>
                <span class="metric__value num {{ $terlambat > 0 ? 'metric__value--danger' : '' }}">{{ $terlambat }}</span>
                <span class="metric__note">Belum selesai atau ditolak.</span>
            </div>
            <span class="metric__icon"><x-icon name="alert-triangle" :size="18" /></span>
        </div>
        <div class="metric">
            <div class="metric__copy">
                <span class="metric__label">Menunggu tindakan admin</span>
                <span class="metric__value num">{{ ($ringkasan['diajukan'] ?? 0) + ($ringkasan['diverifikasi'] ?? 0) }}</span>
                <span class="metric__note">Diajukan dan diverifikasi.</span>
            </div>
            <span class="metric__icon"><x-icon name="clock" :size="18" /></span>
        </div>
        <div class="metric">
            <div class="metric__copy">
                <span class="metric__label">Sedang dikerjakan</span>
                <span class="metric__value num">{{ $ringkasan['dikerjakan'] ?? 0 }}</span>
                <span class="metric__note">Dalam pengerjaan developer.</span>
            </div>
            <span class="metric__icon"><x-icon name="trending-up" :size="18" /></span>
        </div>
    </div>

    <div class="content-grid">
        <div class="content-grid__main">
        <section class="panel" aria-labelledby="terbaru-title">
            <div class="panel__head">
                <div>
                    <h2 id="terbaru-title">Permintaan terbaru</h2>
                    <p>Diurutkan berdasarkan pembaruan terakhir.</p>
                </div>
                <a href="{{ route('permintaan.index') }}" class="refresh-link">Semua <x-icon name="arrow-right" :size="13" /></a>
            </div>
            <div class="panel__body panel__body--flush">
                <table class="data-table">
                    <caption class="visually-hidden">Lima permintaan terbaru</caption>
                    <thead>
                        <tr>
                            <th scope="col">Permintaan</th>
                            <th scope="col" class="cell-hide-mobile">Perangkat daerah</th>
                            <th scope="col">Status</th>
                            <th scope="col" class="cell-hide-mobile">Diperbarui</th>
                        </tr>
                    </thead>
                    <tbody>
                        @forelse($terbaru as $item)
                            <tr>
                                <td class="cell-title">
                                    <div class="data-table__title">
                                        <a href="{{ route('permintaan.show', $item) }}">{{ $item->judul }}</a>
                                        <span class="data-table__meta">{{ $item->nomor }}</span>
                                    </div>
                                </td>
                                <td class="cell-hide-mobile muted">{{ $item->perangkatDaerah?->nama ?? '-' }}</td>
                                <td class="cell-status"><x-status-badge :status="$item->status" /></td>
                                <td class="cell-hide-mobile muted num">{{ $item->updated_at?->format('d/m/Y H:i') }}</td>
                            </tr>
                        @empty
                            <tr><td colspan="4" class="data-table__empty">Belum ada permintaan.</td></tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </section>

        @if(auth()->user()->isAdmin())
            <section class="panel" aria-labelledby="opd-title">
                <div class="panel__head">
                    <div>
                        <h2 id="opd-title">Perangkat daerah</h2>
                        <p>Jumlah usulan per instansi.</p>
                    </div>
                    <a href="{{ route('admin.perangkat-daerah.index') }}" class="refresh-link">Kelola <x-icon name="arrow-right" :size="13" /></a>
                </div>
                <div class="panel__body panel__body--flush">
                    <table class="data-table">
                        <caption class="visually-hidden">Jumlah permintaan per perangkat daerah</caption>
                        <thead>
                            <tr><th scope="col">Instansi</th><th scope="col" style="text-align:right;">Jumlah</th></tr>
                        </thead>
                        <tbody>
                            @forelse($perPerangkatDaerah as $opd)
                                <tr>
                                    <td class="cell-title">
                                        <div class="data-table__title">
                                            <span style="font-size:12.5px; font-weight:600;">{{ $opd->nama }}</span>
                                            <span class="data-table__meta">{{ $opd->jenis->label() }}</span>
                                        </div>
                                    </td>
                                    <td class="cell-status num" style="text-align:right; font-weight:700;">{{ $opd->permintaan_count }}</td>
                                </tr>
                            @empty
                                <tr><td colspan="2" class="data-table__empty">Belum ada data.</td></tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </section>
        @endif
        </div>

        <div class="content-grid__side">
            @if(auth()->user()->isAdmin())
                <section class="panel" aria-labelledby="beban-title">
                    <div class="panel__head">
                        <div>
                            <h2 id="beban-title">Beban developer</h2>
                            <p>Tugas aktif: disetujui dan dikerjakan.</p>
                        </div>
                    </div>
                    <div class="panel__body">
                        @forelse($bebanDeveloper as $dev)
                            <div class="d-flex align-items-center justify-content-between gap-3 py-2 {{ ! $loop->last ? 'border-bottom' : '' }}"
                                 style="border-color: var(--line) !important;">
                                <div class="d-flex align-items-center gap-2" style="min-width:0;">
                                    <x-avatar :nama="$dev->nama" size="sm" />
                                    <span style="font-size:12.5px; font-weight:600; overflow:hidden; text-overflow:ellipsis; white-space:nowrap;">{{ $dev->nama }}</span>
                                </div>
                                <span class="status-badge {{ $dev->tugas_aktif > 0 ? 'status-badge--dikerjakan' : 'status-badge--diajukan' }} num">
                                    {{ $dev->tugas_aktif }} tugas
                                </span>
                            </div>
                        @empty
                            <p class="muted" style="font-size:12px;">Belum ada developer terdaftar.</p>
                        @endforelse
                    </div>
                </section>

                <section class="panel" aria-labelledby="prioritas-title">
                    <div class="panel__head">
                        <div>
                            <h2 id="prioritas-title">Prioritas</h2>
                            <p>Permintaan yang sudah disetujui.</p>
                        </div>
                    </div>
                    <div class="panel__body">
                        @php $labelPrioritas = \App\Enums\Prioritas::options(); @endphp
                        @forelse($perPrioritas as $prioritas => $jumlah)
                            <div class="d-flex align-items-center justify-content-between gap-3 py-2 {{ ! $loop->last ? 'border-bottom' : '' }}"
                                 style="border-color: var(--line) !important;">
                                <x-priority-badge :prioritas="$prioritas" />
                                <span class="num" style="font-size:13px; font-weight:700;">{{ $jumlah }}</span>
                            </div>
                        @empty
                            <p class="muted" style="font-size:12px;">Belum ada permintaan berprioritas.</p>
                        @endforelse
                    </div>
                </section>

                <section class="panel" aria-labelledby="akses-title">
                    <div class="panel__head">
                        <div>
                            <h2 id="akses-title">Akses cepat</h2>
                            <p>Tugas administrasi yang sering dipakai.</p>
                        </div>
                    </div>
                    <div class="panel__body">
                        <div class="d-grid gap-2">
                            <a href="{{ route('permintaan.index', ['status' => 'diajukan']) }}" class="btn btn-outline-secondary justify-content-start">
                                <x-icon name="inbox" :size="16" /> Tinjau permintaan diajukan
                            </a>
                            <a href="{{ route('admin.users.index') }}" class="btn btn-outline-secondary justify-content-start">
                                <x-icon name="users" :size="16" /> Kelola pengguna
                            </a>
                            <a href="{{ route('admin.perangkat-daerah.index') }}" class="btn btn-outline-secondary justify-content-start">
                                <x-icon name="building" :size="16" /> Kelola perangkat daerah
                            </a>
                        </div>
                    </div>
                </section>
            @else
                <section class="panel">
                    <div class="panel__head">
                        <div>
                            <h2>Tentang ruang kerja</h2>
                            <p>Alur permintaan dalam enam status.</p>
                        </div>
                    </div>
                    <div class="panel__body">
                        <x-workflow-rail :status="\App\Enums\StatusPermintaan::Diajukan" />
                    </div>
                </section>
            @endif
        </div>
    </div>
@endsection
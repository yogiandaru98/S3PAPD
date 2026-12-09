@extends('layouts.app')

@section('title', 'Detail '.$permintaan->nomor)

@section('content')
    <nav aria-label="Breadcrumb">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="{{ route('permintaan.index') }}">Permintaan</a></li>
            <li class="breadcrumb-item active" aria-current="page">{{ $permintaan->nomor }}</li>
        </ol>
    </nav>

    <div class="detail-header">
        <div class="detail-header__main">
            <p class="detail-number">{{ $permintaan->nomor }} · diajukan {{ $permintaan->created_at?->format('d/m/Y') }}</p>
            <h1 class="detail-title">{{ $permintaan->judul }}</h1>
            <div class="detail-badges">
                <x-status-badge :status="$permintaan->status" />
                <x-priority-badge :prioritas="$permintaan->prioritas" />
                @if($permintaan->isOverdue())
                    <span class="status-badge status-badge--ditolak">
                        <span class="status-badge__dot" aria-hidden="true"></span>Melewati target
                    </span>
                @endif
                <span class="muted" style="font-size:11px;">Diperbarui {{ $permintaan->updated_at?->format('d/m/Y H:i') }} WIB</span>
            </div>
        </div>
        <div class="detail-actions">
            @can('update', $permintaan)
                <a href="{{ route('permintaan.edit', $permintaan) }}" class="btn btn-outline-primary">
                    <x-icon name="file-text" :size="15" /> Ubah
                </a>
            @endcan
            @can('delete', $permintaan)
                <form method="POST" action="{{ route('permintaan.destroy', $permintaan) }}"
                      data-confirm="Hapus permintaan ini? Riwayat status tetap tersimpan untuk audit."
                      data-confirm-label="Hapus permintaan">
                    @csrf
                    @method('DELETE')
                    <button type="submit" class="btn btn-outline-danger">
                        <x-icon name="x" :size="15" /> Hapus
                    </button>
                </form>
            @endcan
        </div>
    </div>

    <div class="detail-layout">
        <div class="detail-main">
            <section class="panel" aria-labelledby="informasi-title">
                <div class="panel__head">
                    <div>
                        <h2 id="informasi-title">Informasi permintaan</h2>
                        <p>Data utama dan penanggung jawab.</p>
                    </div>
                </div>
                <div class="panel__body">
                    <dl class="definition-grid">
                        <div>
                            <dt>Jenis</dt>
                            <dd>{{ $permintaan->jenis->label() }}</dd>
                        </div>
                        <div>
                            <dt>Perangkat daerah</dt>
                            <dd>{{ $permintaan->perangkatDaerah?->nama ?? '-' }}</dd>
                        </div>
                        <div>
                            <dt>Pemohon</dt>
                            <dd>{{ $permintaan->pemohon?->nama ?? '-' }}</dd>
                        </div>
                        <div>
                            <dt>Developer</dt>
                            <dd>{{ $permintaan->developer?->nama ?? 'Belum ditugaskan' }}</dd>
                        </div>
                        <div>
                            <dt>Target tanggal</dt>
                            <dd class="{{ $permintaan->isOverdue() ? 'text-danger' : '' }}">
                                {{ $permintaan->target_tanggal?->format('d/m/Y') ?? '-' }}
                                @if($permintaan->isOverdue()) · terlewat @endif
                            </dd>
                        </div>
                        <div>
                            <dt>Terakhir diperbarui</dt>
                            <dd>{{ $permintaan->updated_at?->format('d/m/Y H:i') }} WIB</dd>
                        </div>
                    </dl>
                </div>
            </section>

            <section class="panel" aria-labelledby="deskripsi-title">
                <div class="panel__head">
                    <div>
                        <h2 id="deskripsi-title">Deskripsi kebutuhan</h2>
                        <p>Konteks yang diberikan pemohon.</p>
                    </div>
                </div>
                <div class="panel__body">
                    <p class="detail-description">{{ $permintaan->deskripsi }}</p>
                </div>
            </section>

            <section class="panel" aria-labelledby="lampiran-title">
                <div class="panel__head">
                    <div>
                        <h2 id="lampiran-title">Lampiran</h2>
                        <p>Dokumen pendukung yang diunggah pemohon.</p>
                    </div>
                    <span class="section-label">{{ $permintaan->lampiran->count() }} file</span>
                </div>
                <div class="panel__body">
                    @forelse($permintaan->lampiran as $file)
                        <div class="attachment-row">
                            <span class="attachment-row__icon"><x-icon name="file-text" :size="16" /></span>
                            <div class="attachment-row__copy">
                                <div class="attachment-row__name">{{ $file->nama_file }}</div>
                                <div class="attachment-row__meta">{{ $file->ukuranTerbaca() }} · {{ $file->tipe }}</div>
                            </div>
                            <a href="{{ route('lampiran.unduh', $file) }}" class="btn btn-outline-primary btn-sm">
                                <x-icon name="download" :size="14" /> Unduh
                            </a>
                        </div>
                    @empty
                        <x-empty-state icon="paperclip" title="Tidak ada lampiran" message="Pemohon tidak melampirkan dokumen pendukung." />
                    @endforelse
                </div>
            </section>

            @if($permintaan->progresPekerjaan->isNotEmpty())
                <section class="panel" aria-labelledby="progres-title">
                    <div class="panel__head">
                        <div>
                            <h2 id="progres-title">Progres pekerjaan</h2>
                            <p>Catatan dari developer yang ditugaskan.</p>
                        </div>
                    </div>
                    <div class="panel__body">
                        <div class="progress-list">
                            @foreach($permintaan->progresPekerjaan as $progres)
                                <div class="progress-row">
                                    <div class="progress-row__head">
                                        <span>{{ $progres->user?->nama ?? 'Developer' }} · {{ $progres->created_at?->format('d/m/Y H:i') }}</span>
                                        @if($progres->persentase !== null)<span class="num">{{ $progres->persentase }}%</span>@endif
                                    </div>
                                    <p class="progress-row__note">{{ $progres->catatan }}</p>
                                    @if($progres->persentase !== null)
                                        <div class="progress" role="progressbar" aria-valuenow="{{ $progres->persentase }}" aria-valuemin="0" aria-valuemax="100">
                                            <div class="progress-bar" style="width: {{ $progres->persentase }}%"></div>
                                        </div>
                                    @endif
                                </div>
                            @endforeach
                        </div>
                    </div>
                </section>
            @endif

            <section class="panel" aria-labelledby="riwayat-title">
                <div class="panel__head">
                    <div>
                        <h2 id="riwayat-title">Riwayat status</h2>
                        <p>Jejak audit perubahan yang tidak dapat diubah.</p>
                    </div>
                    <span class="section-label">{{ $permintaan->riwayatStatus->count() }} catatan</span>
                </div>
                <div class="panel__body">
                    @forelse($permintaan->riwayatStatus as $riwayat)
                        <div class="timeline__item">
                            <span class="timeline__dot" aria-hidden="true"></span>
                            <div class="timeline__head">
                                <x-status-badge :status="$riwayat->status_ke" />
                                <span class="timeline__time">{{ $riwayat->waktu?->format('d/m/Y H:i') }} WIB</span>
                            </div>
                            <p class="timeline__meta">oleh {{ $riwayat->user?->nama ?? 'Sistem' }}</p>
                            @if($riwayat->catatan)
                                <p class="timeline__note">{{ $riwayat->catatan }}</p>
                            @endif
                        </div>
                    @empty
                        <p class="muted" style="font-size:12px;">Belum ada riwayat status.</p>
                    @endforelse
                </div>
            </section>
        </div>

        <aside class="detail-aside" aria-label="Alur dan tindakan">
            <section class="panel" aria-labelledby="alur-title">
                <div class="panel__head">
                    <div>
                        <h2 id="alur-title">Alur permintaan</h2>
                        <p>Posisi saat ini dalam proses.</p>
                    </div>
                </div>
                <div class="panel__body">
                    <x-workflow-rail :status="$permintaan->status" />
                </div>
            </section>

            @if(auth()->user()->isAdmin() || auth()->user()->isDeveloper())
                <section class="panel action-panel" aria-labelledby="aksi-title">
                    <div class="panel__head">
                        <div>
                            <h2 id="aksi-title">Langkah berikutnya</h2>
                            <p>Aksi yang tersedia untuk peran Anda.</p>
                        </div>
                    </div>
                    <div class="panel__body">
                        @if($permintaan->status === \App\Enums\StatusPermintaan::Diajukan)
                            @can('verifikasi', $permintaan)
                                <form method="POST" action="{{ route('permintaan.verifikasi', $permintaan) }}" class="action-form">
                                    @csrf
                                    <label for="catatan-verifikasi" class="form-label">Catatan verifikasi <span class="muted">(opsional)</span></label>
                                    <textarea id="catatan-verifikasi" name="catatan" rows="2" class="form-control mb-2" placeholder="Tambahkan konteks pemeriksaan..."></textarea>
                                    <button type="submit" class="btn btn-success w-100">
                                        <x-icon name="check" :size="15" /> Verifikasi permintaan
                                    </button>
                                </form>
                            @endcan

                            @can('tolak', $permintaan)
                                <form method="POST" action="{{ route('permintaan.tolak', $permintaan) }}" class="action-form">
                                    @csrf
                                    <label for="catatan-tolak" class="form-label">Alasan penolakan <span class="text-danger">*</span></label>
                                    <textarea id="catatan-tolak" name="catatan" rows="2" required
                                              class="form-control mb-2 @error('catatan') is-invalid @enderror"
                                              placeholder="Jelaskan alasan agar pemohon dapat memperbaiki...">{{ old('catatan') }}</textarea>
                                    @error('catatan')<div class="field-error">{{ $message }}</div>@enderror
                                    <button type="submit" class="btn btn-outline-danger w-100">
                                        <x-icon name="x" :size="15" /> Tolak permintaan
                                    </button>
                                </form>
                            @endcan
                        @endif

                        @if($permintaan->status === \App\Enums\StatusPermintaan::Diverifikasi)
                            @can('setujui', $permintaan)
                                <form method="POST" action="{{ route('permintaan.setujui', $permintaan) }}" class="action-form">
                                    @csrf
                                    <div class="mb-2">
                                        <label for="prioritas" class="form-label">Prioritas <span class="text-danger">*</span></label>
                                        <select id="prioritas" name="prioritas" class="form-select @error('prioritas') is-invalid @enderror" required>
                                            <option value="">Pilih prioritas</option>
                                            @foreach($prioritas as $value => $label)
                                                <option value="{{ $value }}" @selected(old('prioritas') === $value)>{{ $label }}</option>
                                            @endforeach
                                        </select>
                                        @error('prioritas')<div class="field-error">{{ $message }}</div>@enderror
                                    </div>
                                    <div class="mb-2">
                                        <label for="developer_id" class="form-label">Developer <span class="text-danger">*</span></label>
                                        <select id="developer_id" name="developer_id" class="form-select @error('developer_id') is-invalid @enderror" required>
                                            <option value="">Pilih developer</option>
                                            @foreach($developers as $dev)
                                                <option value="{{ $dev->id }}" @selected((string) old('developer_id') === (string) $dev->id)>
                                                    {{ $dev->nama }} — {{ $dev->tugas_aktif }} tugas aktif
                                                </option>
                                            @endforeach
                                        </select>
                                        @error('developer_id')<div class="field-error">{{ $message }}</div>@enderror
                                    </div>
                                    <div class="mb-2">
                                        <label for="catatan-setujui" class="form-label">Catatan <span class="muted">(opsional)</span></label>
                                        <textarea id="catatan-setujui" name="catatan" rows="2" class="form-control"></textarea>
                                    </div>
                                    <button type="submit" class="btn btn-primary w-100">
                                        <x-icon name="check" :size="15" /> Setujui &amp; tugaskan
                                    </button>
                                </form>
                            @endcan
                        @endif

                        @if($permintaan->status === \App\Enums\StatusPermintaan::Disetujui)
                            @can('kerjakan', $permintaan)
                                <form method="POST" action="{{ route('permintaan.kerjakan', $permintaan) }}" class="action-form">
                                    @csrf
                                    <p class="action-note mb-2">Permintaan sudah disetujui. Mulai kerjakan untuk mencatat waktu pengerjaan.</p>
                                    <button type="submit" class="btn btn-warning w-100">
                                        <x-icon name="play" :size="15" /> Mulai kerjakan
                                    </button>
                                </form>
                            @endcan
                        @endif

                        @if($permintaan->status === \App\Enums\StatusPermintaan::Dikerjakan)
                            @can('tambahProgres', $permintaan)
                                <form method="POST" action="{{ route('permintaan.progres', $permintaan) }}" class="action-form">
                                    @csrf
                                    <label for="progres-catatan" class="form-label">Catatan progres <span class="text-danger">*</span></label>
                                    <textarea id="progres-catatan" name="catatan" rows="2" required
                                              class="form-control mb-2 @error('catatan') is-invalid @enderror"
                                              placeholder="Apa yang sudah selesai?">{{ old('catatan') }}</textarea>
                                    @error('catatan')<div class="field-error">{{ $message }}</div>@enderror
                                    <label for="progres-persentase" class="form-label">Persentase <span class="muted">(opsional)</span></label>
                                    <input id="progres-persentase" name="persentase" type="number" min="0" max="100"
                                           class="form-control mb-2" value="{{ old('persentase') }}" placeholder="0–100">
                                    <button type="submit" class="btn btn-outline-primary w-100">
                                        <x-icon name="percent" :size="15" /> Tambah progres
                                    </button>
                                </form>
                            @endcan

                            @can('selesaikan', $permintaan)
                                <form method="POST" action="{{ route('permintaan.selesai', $permintaan) }}" class="action-form">
                                    @csrf
                                    <label for="catatan-selesai" class="form-label">Catatan penyelesaian <span class="text-danger">*</span></label>
                                    <textarea id="catatan-selesai" name="catatan" rows="2" required
                                              class="form-control mb-2 @error('catatan') is-invalid @enderror"
                                              placeholder="Ringkas hasil dan pengujian...">{{ old('catatan') }}</textarea>
                                    @error('catatan')<div class="field-error">{{ $message }}</div>@enderror
                                    <button type="submit" class="btn btn-success w-100">
                                        <x-icon name="check-circle" :size="15" /> Tandai selesai
                                    </button>
                                </form>
                            @endcan
                        @endif

                        @if($permintaan->status->isFinal())
                            <p class="action-note mb-0">Permintaan berada pada status akhir. Tidak ada tindakan lanjutan.</p>
                        @elseif(auth()->user()->isAdmin() && $permintaan->status === \App\Enums\StatusPermintaan::Dikerjakan)
                            <p class="action-note mb-0">Developer sedang mengerjakan permintaan ini. Admin tidak mengubah status pada tahap ini.</p>
                        @endif
                    </div>
                </section>
            @endif

            <section class="panel" aria-labelledby="pemohon-title">
                <div class="panel__head">
                    <div>
                        <h2 id="pemohon-title">Pemohon</h2>
                        <p>Kontak internal pemilik usulan.</p>
                    </div>
                </div>
                <div class="panel__body">
                    <div class="d-flex align-items-center gap-2">
                        <x-avatar :nama="$permintaan->pemohon?->nama ?? ''" />
                        <div style="min-width:0;">
                            <div style="font-size:12.5px; font-weight:700;">{{ $permintaan->pemohon?->nama ?? '-' }}</div>
                            <div class="muted" style="font-size:11px;">{{ $permintaan->perangkatDaerah?->nama ?? '-' }}</div>
                        </div>
                    </div>
                </div>
            </section>
        </aside>
    </div>
@endsection
@extends('layouts.app')

@section('title', 'Detail '.$permintaan->nomor)

@section('content')
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb small">
            <li class="breadcrumb-item"><a href="{{ route('permintaan.index') }}">Permintaan</a></li>
            <li class="breadcrumb-item active" aria-current="page">{{ $permintaan->nomor }}</li>
        </ol>
    </nav>

    <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-3">
        <div>
            <div class="text-muted small">{{ $permintaan->nomor }}</div>
            <h1 class="h4 mb-1">{{ $permintaan->judul }}</h1>
            <div class="d-flex flex-wrap gap-2">
                <span class="badge text-bg-{{ $permintaan->status->warna() }}">{{ $permintaan->status->label() }}</span>
                @if($permintaan->prioritas)
                    <span class="badge text-bg-{{ $permintaan->prioritas->warna() }}">Prioritas {{ $permintaan->prioritas->label() }}</span>
                @endif
                @if($permintaan->isOverdue())
                    <span class="badge text-bg-danger">Terlambat</span>
                @endif
            </div>
        </div>
        <div class="d-flex flex-wrap gap-2">
            @can('update', $permintaan)
                <a href="{{ route('permintaan.edit', $permintaan) }}" class="btn btn-outline-primary btn-sm">Ubah</a>
            @endcan
            @can('delete', $permintaan)
                <form method="POST" action="{{ route('permintaan.destroy', $permintaan) }}"
                      onsubmit="return confirm('Hapus permintaan ini? Riwayat status tetap tersimpan untuk audit.');">
                    @csrf
                    @method('DELETE')
                    <button type="submit" class="btn btn-outline-danger btn-sm">Hapus</button>
                </form>
            @endcan
        </div>
    </div>

    <div class="row g-3">
        <div class="col-12 col-lg-7">
            <div class="card mb-3">
                <div class="card-header bg-white fw-semibold">Informasi Permintaan</div>
                <div class="card-body">
                    <dl class="row mb-0 small">
                        <dt class="col-5 col-sm-4 text-muted">Jenis</dt>
                        <dd class="col-7 col-sm-8">{{ $permintaan->jenis->label() }}</dd>
                        <dt class="col-5 col-sm-4 text-muted">Perangkat Daerah</dt>
                        <dd class="col-7 col-sm-8">{{ $permintaan->perangkatDaerah?->nama }}</dd>
                        <dt class="col-5 col-sm-4 text-muted">Pemohon</dt>
                        <dd class="col-7 col-sm-8">{{ $permintaan->pemohon?->nama }}</dd>
                        <dt class="col-5 col-sm-4 text-muted">Developer</dt>
                        <dd class="col-7 col-sm-8">{{ $permintaan->developer?->nama ?? 'Belum ditugaskan' }}</dd>
                        <dt class="col-5 col-sm-4 text-muted">Target Tanggal</dt>
                        <dd class="col-7 col-sm-8">{{ $permintaan->target_tanggal?->format('d/m/Y') }}</dd>
                        <dt class="col-5 col-sm-4 text-muted">Diajukan</dt>
                        <dd class="col-7 col-sm-8">{{ $permintaan->created_at?->format('d/m/Y H:i') }} WIB</dd>
                        <dt class="col-5 col-sm-4 text-muted">Diperbarui</dt>
                        <dd class="col-7 col-sm-8">{{ $permintaan->updated_at?->format('d/m/Y H:i') }} WIB</dd>
                    </dl>
                </div>
            </div>

            <div class="card mb-3">
                <div class="card-header bg-white fw-semibold">Deskripsi Kebutuhan</div>
                <div class="card-body">
                    <p class="mb-0" style="white-space: pre-line;">{{ $permintaan->deskripsi }}</p>
                </div>
            </div>

            <div class="card mb-3">
                <div class="card-header bg-white fw-semibold">Lampiran</div>
                <div class="card-body">
                    @forelse($permintaan->lampiran as $file)
                        <div class="d-flex justify-content-between align-items-center border-bottom py-2">
                            <div class="me-2">
                                <div class="small fw-semibold text-break">{{ $file->nama_file }}</div>
                                <div class="text-muted small">{{ $file->ukuranTerbaca() }} · {{ $file->tipe }}</div>
                            </div>
                            <a href="{{ route('lampiran.unduh', $file) }}" class="btn btn-outline-primary btn-sm">Unduh</a>
                        </div>
                    @empty
                        <p class="text-muted small mb-0">Tidak ada lampiran.</p>
                    @endforelse
                </div>
            </div>

            <div class="card">
                <div class="card-header bg-white fw-semibold">Riwayat Status</div>
                <div class="card-body">
                    <ul class="timeline mb-0">
                        @forelse($permintaan->riwayatStatus as $riwayat)
                            <li>
                                <div class="d-flex flex-wrap gap-2 align-items-center">
                                    <span class="badge text-bg-{{ $riwayat->status_ke->warna() }}">{{ $riwayat->status_ke->label() }}</span>
                                    <span class="text-muted small">{{ $riwayat->waktu?->format('d/m/Y H:i') }} WIB</span>
                                </div>
                                <div class="small">oleh {{ $riwayat->user?->nama ?? 'Sistem' }}</div>
                                @if($riwayat->catatan)
                                    <div class="small text-muted mt-1">{{ $riwayat->catatan }}</div>
                                @endif
                            </li>
                        @empty
                            <li class="border-0 ps-0">Belum ada riwayat.</li>
                        @endforelse
                    </ul>
                </div>
            </div>
        </div>

        <div class="col-12 col-lg-5">
            @if(auth()->user()->isDeveloper() && $permintaan->developer_id === auth()->id())
                <div class="card mb-3">
                    <div class="card-header bg-white fw-semibold">Progres Pekerjaan</div>
                    <div class="card-body">
                        @if($permintaan->progresPekerjaan->isNotEmpty())
                            <ul class="list-unstyled small mb-3">
                                @foreach($permintaan->progresPekerjaan as $progres)
                                    <li class="border-bottom py-2">
                                        <div class="d-flex justify-content-between">
                                            <span>{{ $progres->user?->nama }}</span>
                                            <span class="text-muted">{{ $progres->created_at?->format('d/m/Y H:i') }}</span>
                                        </div>
                                        <div>{{ $progres->catatan }}</div>
                                        @if($progres->persentase !== null)
                                            <div class="progress mt-1" style="height: 6px;">
                                                <div class="progress-bar" style="width: {{ $progres->persentase }}%"></div>
                                            </div>
                                            <div class="text-muted">{{ $progres->persentase }}%</div>
                                        @endif
                                    </li>
                                @endforeach
                            </ul>
                        @else
                            <p class="text-muted small">Belum ada catatan progres.</p>
                        @endif

                        @can('tambahProgres', $permintaan)
                            <form method="POST" action="{{ route('permintaan.progres', $permintaan) }}" class="border-top pt-3">
                                @csrf
                                <div class="mb-2">
                                    <label for="progres-catatan" class="form-label small">Catatan progres</label>
                                    <textarea id="progres-catatan" name="catatan" rows="2" class="form-control form-control-sm @error('catatan') is-invalid @enderror" required>{{ old('catatan') }}</textarea>
                                    @error('catatan')<div class="invalid-feedback">{{ $message }}</div>@enderror
                                </div>
                                <div class="mb-2">
                                    <label for="progres-persentase" class="form-label small">Persentase (opsional)</label>
                                    <input id="progres-persentase" name="persentase" type="number" min="0" max="100" class="form-control form-control-sm">
                                </div>
                                <button type="submit" class="btn btn-outline-primary btn-sm">Tambah Progres</button>
                            </form>
                        @endcan
                    </div>
                </div>
            @endif

            @if(auth()->user()->isAdmin() || auth()->user()->isDeveloper())
                <div class="card mb-3">
                    <div class="card-header bg-white fw-semibold">Aksi</div>
                    <div class="card-body">
                        @if($permintaan->status === \App\Enums\StatusPermintaan::Diajukan)
                            @can('verifikasi', $permintaan)
                                <form method="POST" action="{{ route('permintaan.verifikasi', $permintaan) }}" class="mb-3">
                                    @csrf
                                    <label for="catatan-verifikasi" class="form-label small">Catatan verifikasi (opsional)</label>
                                    <textarea id="catatan-verifikasi" name="catatan" rows="2" class="form-control form-control-sm mb-2"></textarea>
                                    <button type="submit" class="btn btn-success btn-sm w-100">Verifikasi Permintaan</button>
                                </form>
                            @endcan

                            @can('tolak', $permintaan)
                                <form method="POST" action="{{ route('permintaan.tolak', $permintaan) }}">
                                    @csrf
                                    <label for="catatan-tolak" class="form-label small">Alasan penolakan <span class="text-danger">*</span></label>
                                    <textarea id="catatan-tolak" name="catatan" rows="2" class="form-control form-control-sm mb-2 @error('catatan') is-invalid @enderror" required></textarea>
                                    @error('catatan')<div class="invalid-feedback">{{ $message }}</div>@enderror
                                    <button type="submit" class="btn btn-outline-danger btn-sm w-100">Tolak Permintaan</button>
                                </form>
                            @endcan
                        @endif

                        @if($permintaan->status === \App\Enums\StatusPermintaan::Diverifikasi)
                            @can('setujui', $permintaan)
                            <form method="POST" action="{{ route('permintaan.setujui', $permintaan) }}">
                                @csrf
                                <div class="mb-2">
                                    <label for="prioritas" class="form-label small">Prioritas <span class="text-danger">*</span></label>
                                    <select id="prioritas" name="prioritas" class="form-select form-select-sm @error('prioritas') is-invalid @enderror" required>
                                        <option value="">Pilih prioritas</option>
                                        @foreach($prioritas as $value => $label)
                                            <option value="{{ $value }}" @selected(old('prioritas') === $value)>{{ $label }}</option>
                                        @endforeach
                                    </select>
                                    @error('prioritas')<div class="invalid-feedback">{{ $message }}</div>@enderror
                                </div>
                                <div class="mb-2">
                                    <label for="developer_id" class="form-label small">Developer <span class="text-danger">*</span></label>
                                    <select id="developer_id" name="developer_id" class="form-select form-select-sm @error('developer_id') is-invalid @enderror" required>
                                        <option value="">Pilih developer</option>
                                        @foreach($developers as $dev)
                                            <option value="{{ $dev->id }}" @selected((string) old('developer_id') === (string) $dev->id)>{{ $dev->nama }} — {{ $dev->tugas_aktif }} tugas aktif</option>
                                        @endforeach
                                    </select>
                                    @error('developer_id')<div class="invalid-feedback">{{ $message }}</div>@enderror
                                </div>
                                <div class="mb-2">
                                    <label for="catatan-setujui" class="form-label small">Catatan (opsional)</label>
                                    <textarea id="catatan-setujui" name="catatan" rows="2" class="form-control form-control-sm"></textarea>
                                </div>
                                <button type="submit" class="btn btn-primary btn-sm w-100">Setujui &amp; Tugaskan</button>
                            </form>
                            @endcan
                        @endif

                        @if($permintaan->status === \App\Enums\StatusPermintaan::Disetujui)
                            @can('kerjakan', $permintaan)
                                <form method="POST" action="{{ route('permintaan.kerjakan', $permintaan) }}">
                                    @csrf
                                    <p class="small text-muted">Permintaan siap dikerjakan. Tekan tombol untuk mengubah status menjadi Dikerjakan.</p>
                                    <button type="submit" class="btn btn-warning btn-sm w-100">Mulai Kerjakan</button>
                                </form>
                            @endcan
                        @endif

                        @if($permintaan->status === \App\Enums\StatusPermintaan::Dikerjakan)
                            @can('selesaikan', $permintaan)
                                <form method="POST" action="{{ route('permintaan.selesai', $permintaan) }}">
                                    @csrf
                                    <label for="catatan-selesai" class="form-label small">Catatan penyelesaian <span class="text-danger">*</span></label>
                                    <textarea id="catatan-selesai" name="catatan" rows="3" class="form-control form-control-sm mb-2 @error('catatan') is-invalid @enderror" required></textarea>
                                    @error('catatan')<div class="invalid-feedback">{{ $message }}</div>@enderror
                                    <button type="submit" class="btn btn-success btn-sm w-100">Tandai Selesai</button>
                                </form>
                            @endcan
                        @endif

                        @if(in_array($permintaan->status, [\App\Enums\StatusPermintaan::Ditolak, \App\Enums\StatusPermintaan::Selesai], true))
                            <p class="small text-muted mb-0">Permintaan sudah berada pada status akhir.</p>
                        @endif

                        @if(auth()->user()->isAdmin() && $permintaan->status === \App\Enums\StatusPermintaan::Dikerjakan)
                            <p class="small text-muted mb-0">Permintaan sedang dikerjakan developer. Admin tidak dapat mengubah status pada tahap ini.</p>
                        @endif
                    </div>
                </div>
            @endif
        </div>
    </div>
@endsection

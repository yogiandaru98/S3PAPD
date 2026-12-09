@extends('layouts.app')

@section('title', 'Ubah Permintaan')

@section('content')
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb small">
            <li class="breadcrumb-item"><a href="{{ route('permintaan.index') }}">Permintaan</a></li>
            <li class="breadcrumb-item"><a href="{{ route('permintaan.show', $permintaan) }}">{{ $permintaan->nomor }}</a></li>
            <li class="breadcrumb-item active" aria-current="page">Ubah</li>
        </ol>
    </nav>

    <div class="card">
        <div class="card-header bg-white">
            <h1 class="h5 mb-0">Ubah Permintaan {{ $permintaan->nomor }}</h1>
            <p class="text-muted small mb-0">Hanya permintaan berstatus Diajukan yang dapat diubah.</p>
        </div>
        <div class="card-body">
            <form method="POST" action="{{ route('permintaan.update', $permintaan) }}" enctype="multipart/form-data" novalidate>
                @csrf
                @method('PUT')
                @include('permintaan._form', ['permintaan' => $permintaan])
                <div class="d-flex flex-wrap gap-2 mt-4">
                    <button type="submit" class="btn btn-primary">Simpan Perubahan</button>
                    <a href="{{ route('permintaan.show', $permintaan) }}" class="btn btn-outline-secondary">Batal</a>
                </div>
            </form>
        </div>
    </div>
@endsection

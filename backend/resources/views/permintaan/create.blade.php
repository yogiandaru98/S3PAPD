@extends('layouts.app')

@section('title', 'Ajukan Permintaan')

@section('content')
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb small">
            <li class="breadcrumb-item"><a href="{{ route('permintaan.index') }}">Permintaan</a></li>
            <li class="breadcrumb-item active" aria-current="page">Ajukan</li>
        </ol>
    </nav>

    <div class="card">
        <div class="card-header bg-white">
            <h1 class="h5 mb-0">Formulir Permintaan Baru</h1>
            <p class="text-muted small mb-0">Permintaan akan tersimpan dengan status Diajukan dan nomor otomatis.</p>
        </div>
        <div class="card-body">
            <form method="POST" action="{{ route('permintaan.store') }}" enctype="multipart/form-data" novalidate>
                @csrf
                @include('permintaan._form')
                <div class="d-flex flex-wrap gap-2 mt-4">
                    <button type="submit" class="btn btn-primary">Simpan Permintaan</button>
                    <a href="{{ route('permintaan.index') }}" class="btn btn-outline-secondary">Batal</a>
                </div>
            </form>
        </div>
    </div>
@endsection

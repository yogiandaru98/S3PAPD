@extends('layouts.app')

@section('title', 'Ajukan permintaan')

@section('content')
    <nav aria-label="Breadcrumb">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="{{ route('permintaan.index') }}">Permintaan</a></li>
            <li class="breadcrumb-item active" aria-current="page">Ajukan</li>
        </ol>
    </nav>

    <div class="page-heading">
        <div class="page-heading__main">
            <p class="context-line">Formulir baru</p>
            <h1 class="page-title">Ajukan permintaan aplikasi</h1>
            <p class="page-lede">Permintaan tersimpan sebagai Diajukan dan mendapat nomor otomatis. Anda dapat mengubahnya selama belum diverifikasi.</p>
        </div>
        <div class="page-actions">
            <a href="{{ route('permintaan.index') }}" class="btn btn-ghost">
                <x-icon name="arrow-left" :size="15" /> Kembali
            </a>
        </div>
    </div>

    <form method="POST" action="{{ route('permintaan.store') }}" enctype="multipart/form-data" novalidate>
        @csrf
        <div class="panel">
            <div class="panel__body">
                @include('permintaan._form')
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">
                        <x-icon name="check" :size="16" /> Simpan permintaan
                    </button>
                    <a href="{{ route('permintaan.index') }}" class="btn btn-ghost">Batal</a>
                </div>
            </div>
        </div>
    </form>
@endsection
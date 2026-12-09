@extends('layouts.app')

@section('title', 'Ubah '.$permintaan->nomor)

@section('content')
    <nav aria-label="Breadcrumb">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="{{ route('permintaan.index') }}">Permintaan</a></li>
            <li class="breadcrumb-item"><a href="{{ route('permintaan.show', $permintaan) }}">{{ $permintaan->nomor }}</a></li>
            <li class="breadcrumb-item active" aria-current="page">Ubah</li>
        </ol>
    </nav>

    <div class="page-heading">
        <div class="page-heading__main">
            <p class="context-line">Perubahan data</p>
            <h1 class="page-title">Ubah permintaan</h1>
            <p class="page-lede">{{ $permintaan->nomor }} · hanya permintaan berstatus Diajukan yang dapat diubah.</p>
        </div>
        <div class="page-actions">
            <a href="{{ route('permintaan.show', $permintaan) }}" class="btn btn-ghost">
                <x-icon name="arrow-left" :size="15" /> Kembali ke detail
            </a>
        </div>
    </div>

    <form method="POST" action="{{ route('permintaan.update', $permintaan) }}" enctype="multipart/form-data" novalidate>
        @csrf
        @method('PUT')
        <div class="panel">
            <div class="panel__body">
                @include('permintaan._form', ['permintaan' => $permintaan])
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">
                        <x-icon name="check" :size="16" /> Simpan perubahan
                    </button>
                    <a href="{{ route('permintaan.show', $permintaan) }}" class="btn btn-ghost">Batal</a>
                </div>
            </div>
        </div>
    </form>
@endsection
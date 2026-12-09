@extends('layouts.app')

@section('title', 'Tambah perangkat daerah')

@section('content')
    <nav aria-label="Breadcrumb">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="{{ route('admin.perangkat-daerah.index') }}">Perangkat daerah</a></li>
            <li class="breadcrumb-item active" aria-current="page">Tambah</li>
        </ol>
    </nav>

    <div class="page-heading">
        <div class="page-heading__main">
            <p class="context-line">Administrasi</p>
            <h1 class="page-title">Tambah perangkat daerah</h1>
            <p class="page-lede">Instansi baru dapat langsung dihubungkan ke operator setelah disimpan.</p>
        </div>
    </div>

    <form method="POST" action="{{ route('admin.perangkat-daerah.store') }}" novalidate>
        @csrf
        <div class="panel">
            <div class="panel__body">
                @include('admin.perangkat-daerah._form')
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">
                        <x-icon name="check" :size="16" /> Simpan instansi
                    </button>
                    <a href="{{ route('admin.perangkat-daerah.index') }}" class="btn btn-ghost">Batal</a>
                </div>
            </div>
        </div>
    </form>
@endsection
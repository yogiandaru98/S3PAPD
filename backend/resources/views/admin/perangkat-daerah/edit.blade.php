@extends('layouts.app')

@section('title', 'Ubah perangkat daerah')

@section('content')
    <nav aria-label="Breadcrumb">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="{{ route('admin.perangkat-daerah.index') }}">Perangkat daerah</a></li>
            <li class="breadcrumb-item active" aria-current="page">{{ $perangkatDaerah->kode }}</li>
        </ol>
    </nav>

    <div class="page-heading">
        <div class="page-heading__main">
            <p class="context-line">Administrasi</p>
            <h1 class="page-title">Ubah perangkat daerah</h1>
            <p class="page-lede">{{ $perangkatDaerah->nama }}</p>
        </div>
    </div>

    <form method="POST" action="{{ route('admin.perangkat-daerah.update', $perangkatDaerah) }}" novalidate>
        @csrf
        @method('PUT')
        <div class="panel">
            <div class="panel__body">
                @include('admin.perangkat-daerah._form')
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">
                        <x-icon name="check" :size="16" /> Simpan perubahan
                    </button>
                    <a href="{{ route('admin.perangkat-daerah.index') }}" class="btn btn-ghost">Batal</a>
                </div>
            </div>
        </div>
    </form>
@endsection
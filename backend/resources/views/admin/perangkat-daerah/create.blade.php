@extends('layouts.app')

@section('title', 'Tambah Perangkat Daerah')

@section('content')
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb small">
            <li class="breadcrumb-item"><a href="{{ route('admin.perangkat-daerah.index') }}">Perangkat Daerah</a></li>
            <li class="breadcrumb-item active" aria-current="page">Tambah</li>
        </ol>
    </nav>

    <div class="card">
        <div class="card-header bg-white"><h1 class="h5 mb-0">Tambah Perangkat Daerah</h1></div>
        <div class="card-body">
            <form method="POST" action="{{ route('admin.perangkat-daerah.store') }}" novalidate>
                @csrf
                @include('admin.perangkat-daerah._form')
                <div class="d-flex gap-2 mt-4">
                    <button type="submit" class="btn btn-primary">Simpan</button>
                    <a href="{{ route('admin.perangkat-daerah.index') }}" class="btn btn-outline-secondary">Batal</a>
                </div>
            </form>
        </div>
    </div>
@endsection

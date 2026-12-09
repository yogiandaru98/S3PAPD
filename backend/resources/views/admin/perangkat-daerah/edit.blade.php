@extends('layouts.app')

@section('title', 'Ubah Perangkat Daerah')

@section('content')
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb small">
            <li class="breadcrumb-item"><a href="{{ route('admin.perangkat-daerah.index') }}">Perangkat Daerah</a></li>
            <li class="breadcrumb-item active" aria-current="page">Ubah</li>
        </ol>
    </nav>

    <div class="card">
        <div class="card-header bg-white"><h1 class="h5 mb-0">Ubah: {{ $perangkatDaerah->nama }}</h1></div>
        <div class="card-body">
            <form method="POST" action="{{ route('admin.perangkat-daerah.update', $perangkatDaerah) }}" novalidate>
                @csrf
                @method('PUT')
                @include('admin.perangkat-daerah._form')
                <div class="d-flex gap-2 mt-4">
                    <button type="submit" class="btn btn-primary">Simpan Perubahan</button>
                    <a href="{{ route('admin.perangkat-daerah.index') }}" class="btn btn-outline-secondary">Batal</a>
                </div>
            </form>
        </div>
    </div>
@endsection

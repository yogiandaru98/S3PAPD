@extends('layouts.app')

@section('title', 'Tambah Pengguna')

@section('content')
    <nav aria-label="breadcrumb">
        <ol class="breadcrumb small">
            <li class="breadcrumb-item"><a href="{{ route('admin.users.index') }}">Pengguna</a></li>
            <li class="breadcrumb-item active" aria-current="page">Tambah</li>
        </ol>
    </nav>

    <div class="card">
        <div class="card-header bg-white"><h1 class="h5 mb-0">Tambah Pengguna</h1></div>
        <div class="card-body">
            <form method="POST" action="{{ route('admin.users.store') }}" novalidate>
                @csrf
                @include('admin.users._form')
                <div class="d-flex gap-2 mt-4">
                    <button type="submit" class="btn btn-primary">Simpan</button>
                    <a href="{{ route('admin.users.index') }}" class="btn btn-outline-secondary">Batal</a>
                </div>
            </form>
        </div>
    </div>
@endsection

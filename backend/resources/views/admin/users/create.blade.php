@extends('layouts.app')

@section('title', 'Tambah pengguna')

@section('content')
    <nav aria-label="Breadcrumb">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="{{ route('admin.users.index') }}">Pengguna</a></li>
            <li class="breadcrumb-item active" aria-current="page">Tambah</li>
        </ol>
    </nav>

    <div class="page-heading">
        <div class="page-heading__main">
            <p class="context-line">Administrasi</p>
            <h1 class="page-title">Tambah pengguna</h1>
            <p class="page-lede">Buat akun untuk admin, developer, atau operator perangkat daerah.</p>
        </div>
    </div>

    <form method="POST" action="{{ route('admin.users.store') }}" novalidate>
        @csrf
        <div class="panel">
            <div class="panel__body">
                @include('admin.users._form')
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">
                        <x-icon name="check" :size="16" /> Simpan pengguna
                    </button>
                    <a href="{{ route('admin.users.index') }}" class="btn btn-ghost">Batal</a>
                </div>
            </div>
        </div>
    </form>
@endsection
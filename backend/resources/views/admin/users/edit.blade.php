@extends('layouts.app')

@section('title', 'Ubah pengguna')

@section('content')
    <nav aria-label="Breadcrumb">
        <ol class="breadcrumb">
            <li class="breadcrumb-item"><a href="{{ route('admin.users.index') }}">Pengguna</a></li>
            <li class="breadcrumb-item active" aria-current="page">{{ $user->username }}</li>
        </ol>
    </nav>

    <div class="page-heading">
        <div class="page-heading__main">
            <p class="context-line">Administrasi</p>
            <h1 class="page-title">Ubah pengguna</h1>
            <p class="page-lede">{{ $user->nama }} · {{ $user->email }}</p>
        </div>
    </div>

    <form method="POST" action="{{ route('admin.users.update', $user) }}" novalidate>
        @csrf
        @method('PUT')
        <div class="panel">
            <div class="panel__body">
                @include('admin.users._form')
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">
                        <x-icon name="check" :size="16" /> Simpan perubahan
                    </button>
                    <a href="{{ route('admin.users.index') }}" class="btn btn-ghost">Batal</a>
                </div>
            </div>
        </div>
    </form>
@endsection
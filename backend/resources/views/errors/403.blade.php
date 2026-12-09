@extends('layouts.app')

@section('title', 'Akses ditolak')

@section('content')
    <div class="error-page">
        <div class="error-card">
            <div class="error-code">403</div>
            <h1>Anda tidak berhak membuka halaman ini</h1>
            <p>Akses dibatasi berdasarkan peran dan perangkat daerah. Kembali ke ringkasan untuk melanjutkan pekerjaan yang tersedia.</p>
            <a href="{{ route('dashboard') }}" class="btn btn-primary">
                <x-icon name="layout-dashboard" :size="16" /> Kembali ke ringkasan
            </a>
        </div>
    </div>
@endsection
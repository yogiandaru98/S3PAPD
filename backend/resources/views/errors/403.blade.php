@extends('layouts.app')

@section('title', 'Akses Ditolak')

@section('content')
    <div class="row justify-content-center">
        <div class="col-12 col-md-8 col-lg-6">
            <div class="card">
                <div class="card-body text-center py-5">
                    <div class="display-6 fw-bold text-danger">403</div>
                    <h1 class="h5 mt-2">Anda tidak berhak mengakses halaman ini</h1>
                    <p class="text-muted small">Akses dibatasi berdasarkan peran dan perangkat daerah Anda.</p>
                    <a href="{{ route('dashboard') }}" class="btn btn-primary btn-sm">Kembali ke Dashboard</a>
                </div>
            </div>
        </div>
    </div>
@endsection

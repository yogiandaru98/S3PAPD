@extends('layouts.app')

@section('title', 'Masuk')

@section('content')
    <div class="row justify-content-center align-items-center" style="min-height: 70vh;">
        <div class="col-12 col-sm-9 col-md-6 col-lg-4">
            <div class="card">
                <div class="card-body p-4">
                    <h1 class="h4 mb-1">Masuk ke S3PAPD</h1>
                    <p class="text-muted small mb-4">Sistem Pengelolaan Permintaan Pengembangan Aplikasi Perangkat Daerah — Diskominfo Kabupaten Lampung Utara.</p>

                    <form method="POST" action="{{ route('login.attempt') }}" novalidate>
                        @csrf
                        <div class="mb-3">
                            <label for="login" class="form-label">Username atau Email</label>
                            <input id="login" name="login" type="text" class="form-control @error('login') is-invalid @enderror"
                                   value="{{ old('login') }}" required autofocus autocomplete="username">
                            @error('login')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>
                        <div class="mb-3">
                            <label for="password" class="form-label">Password</label>
                            <input id="password" name="password" type="password" class="form-control @error('password') is-invalid @enderror"
                                   required autocomplete="current-password">
                            @error('password')<div class="invalid-feedback">{{ $message }}</div>@enderror
                        </div>
                        <div class="form-check mb-3">
                            <input class="form-check-input" type="checkbox" name="remember" id="remember" value="1">
                            <label class="form-check-label" for="remember">Ingat saya</label>
                        </div>
                        <button class="btn btn-primary w-100" type="submit">Masuk</button>
                    </form>
                </div>
            </div>
            <p class="text-center text-muted small mt-3 mb-0">Gunakan akun yang diberikan panitia. Hubungi admin Diskominfo bila lupa password.</p>
        </div>
    </div>
@endsection

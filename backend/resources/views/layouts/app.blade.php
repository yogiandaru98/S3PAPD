<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title', 'S3PAPD') — Diskominfo Lampung Utara</title>
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <link rel="stylesheet" href="{{ asset('vendor/bootstrap/bootstrap.min.css') }}">
    <link rel="stylesheet" href="{{ asset('vendor/datatables/dataTables.bootstrap5.min.css') }}">
    <style>
        :root { --s3p-primary: #0b3d91; }
        body { background: #f4f6fa; }
        .navbar-s3p { background: var(--s3p-primary); }
        .navbar-s3p .navbar-brand, .navbar-s3p .nav-link { color: #fff; }
        .navbar-s3p .nav-link.active, .navbar-s3p .nav-link:hover { color: #ffd166; }
        .card { border: 0; box-shadow: 0 1px 3px rgba(16, 24, 40, .08); }
        .stat-card { border-left: 4px solid var(--s3p-primary); }
        .table-responsive { -webkit-overflow-scrolling: touch; }
        .timeline { list-style: none; padding-left: 0; }
        .timeline li { border-left: 3px solid #dbe2ef; padding: 0 0 1rem 1rem; position: relative; }
        .timeline li::before { content: ''; width: 11px; height: 11px; border-radius: 50%; background: var(--s3p-primary); position: absolute; left: -7px; top: .35rem; }
        @media (max-width: 575.98px) {
            .container-fluid { padding-left: .75rem; padding-right: .75rem; }
            .table { font-size: .875rem; }
            .btn-sm { padding: .25rem .5rem; }
        }
    </style>
</head>
<body>
<nav class="navbar navbar-expand-lg navbar-s3p">
    <div class="container-fluid">
        <a class="navbar-brand fw-semibold" href="{{ route('dashboard') }}">S3PAPD</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navUtama" aria-controls="navUtama" aria-expanded="false" aria-label="Buka navigasi">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="navUtama">
            @auth
                <ul class="navbar-nav me-auto mb-2 mb-lg-0">
                    <li class="nav-item"><a class="nav-link {{ request()->routeIs('dashboard') ? 'active' : '' }}" href="{{ route('dashboard') }}">Dashboard</a></li>
                    <li class="nav-item"><a class="nav-link {{ request()->routeIs('permintaan.*') ? 'active' : '' }}" href="{{ route('permintaan.index') }}">Permintaan</a></li>
                    @if(auth()->user()->isAdmin())
                        <li class="nav-item"><a class="nav-link {{ request()->routeIs('admin.users.*') ? 'active' : '' }}" href="{{ route('admin.users.index') }}">Pengguna</a></li>
                        <li class="nav-item"><a class="nav-link {{ request()->routeIs('admin.perangkat-daerah.*') ? 'active' : '' }}" href="{{ route('admin.perangkat-daerah.index') }}">Perangkat Daerah</a></li>
                    @endif
                </ul>
                <div class="d-flex align-items-center gap-3 text-white">
                    <div class="small text-end lh-sm">
                        <div class="fw-semibold">{{ auth()->user()->nama }}</div>
                        <div class="opacity-75">{{ auth()->user()->peran->label() }}@if(auth()->user()->perangkatDaerah) · {{ auth()->user()->perangkatDaerah->nama }}@endif</div>
                    </div>
                    <form method="POST" action="{{ route('logout') }}">
                        @csrf
                        <button class="btn btn-outline-light btn-sm" type="submit">Keluar</button>
                    </form>
                </div>
            @endauth
        </div>
    </div>
</nav>

<main class="container-fluid py-3 py-md-4">
    @if(session('status'))
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            {{ session('status') }}
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Tutup"></button>
        </div>
    @endif

    @if($errors->any())
        <div class="alert alert-danger" role="alert">
            <div class="fw-semibold mb-1">Periksa kembali data berikut:</div>
            <ul class="mb-0 ps-3">
                @foreach($errors->all() as $error)
                    <li>{{ $error }}</li>
                @endforeach
            </ul>
        </div>
    @endif

    @yield('content')
</main>

<script src="{{ asset('vendor/jquery/jquery.min.js') }}"></script>
<script src="{{ asset('vendor/bootstrap/bootstrap.bundle.min.js') }}"></script>
<script src="{{ asset('vendor/datatables/jquery.dataTables.min.js') }}"></script>
<script src="{{ asset('vendor/datatables/dataTables.bootstrap5.min.js') }}"></script>
@stack('scripts')
</body>
</html>

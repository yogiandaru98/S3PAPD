<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="csrf-token" content="{{ csrf_token() }}">
    <meta name="theme-color" content="#08163D">
    <title>@yield('title', 'S3PAPD') — Diskominfo Lampung Utara</title>
    <script>
        (function () {
            try {
                var pilihan = localStorage.getItem('s3papd-theme');
                var gelap = pilihan === 'dark' || (pilihan === null && window.matchMedia('(prefers-color-scheme: dark)').matches);
                if (gelap) document.documentElement.dataset.theme = 'dark';
            } catch (e) {}
        })();
    </script>
    <link rel="preload" href="{{ asset('assets/fonts/plus-jakarta-sans-latin.woff2') }}" as="font" type="font/woff2" crossorigin>
    <link rel="stylesheet" href="{{ asset('vendor/bootstrap/bootstrap.min.css') }}">
    <link rel="stylesheet" href="{{ asset('vendor/datatables/dataTables.bootstrap5.min.css') }}">
    <link rel="stylesheet" href="{{ asset('assets/app.css') }}">
    @stack('styles')
</head>
<body>
<a class="skip-link" href="#main-content">Lewati ke konten utama</a>

@auth
    @php
        $pengguna = auth()->user();
        $menu = [
            ['route' => 'dashboard', 'label' => 'Ringkasan', 'icon' => 'layout-dashboard', 'aktif' => request()->routeIs('dashboard')],
            ['route' => 'permintaan.index', 'label' => 'Permintaan', 'icon' => 'inbox', 'aktif' => request()->routeIs('permintaan.*')],
        ];
        if ($pengguna->isAdmin()) {
            $menu[] = ['route' => 'admin.users.index', 'label' => 'Pengguna', 'icon' => 'users', 'aktif' => request()->routeIs('admin.users.*')];
            $menu[] = ['route' => 'admin.perangkat-daerah.index', 'label' => 'Perangkat daerah', 'icon' => 'building', 'aktif' => request()->routeIs('admin.perangkat-daerah.*')];
        }
    @endphp

    <div class="app-shell">
        <aside class="sidebar" aria-label="Navigasi utama">
            <a class="brand" href="{{ route('dashboard') }}" aria-label="S3PAPD, ke ringkasan">
                <x-brand-mark :size="34" />
                <span class="brand__copy">
                    <strong>S3PAPD</strong>
                    <small>Diskominfo Lampung Utara</small>
                </span>
            </a>

            <div class="sidebar__context">
                <span class="context-label">Ruang kerja</span>
                <span class="context-value">{{ $pengguna->peran->label() }}</span>
                @if($pengguna->perangkatDaerah)
                    <span class="context-meta">{{ $pengguna->perangkatDaerah->nama }}</span>
                @endif
            </div>

            <nav class="side-nav">
                <span class="side-nav__label">Utama</span>
                @foreach($menu as $item)
                    @if($loop->index === 2)
                        <span class="side-nav__label">Administrasi</span>
                    @endif
                    <a class="side-nav__item {{ $item['aktif'] ? 'is-active' : '' }}"
                       href="{{ route($item['route']) }}"
                       @if($item['aktif']) aria-current="page" @endif>
                        <x-icon :name="$item['icon']" :size="19" />
                        <span>{{ $item['label'] }}</span>
                        @if($item['aktif'])
                            <span class="side-nav__marker" aria-hidden="true"></span>
                        @endif
                    </a>
                @endforeach
            </nav>

            <div class="sidebar__footer">
                <div class="sidebar-user">
                    <x-avatar :nama="$pengguna->nama" tone="light" />
                    <div class="sidebar-user__copy">
                        <span class="sidebar-user__name">{{ $pengguna->nama }}</span>
                        <span class="sidebar-user__role">{{ $pengguna->peran->label() }}</span>
                    </div>
                    <form method="POST" action="{{ route('logout') }}">
                        @csrf
                        <button type="submit" class="icon-button icon-button--on-dark" aria-label="Keluar dari akun" title="Keluar">
                            <x-icon name="log-out" :size="18" />
                        </button>
                    </form>
                </div>
                <p class="sidebar__note">Lingkungan internal · {{ now()->format('Y') }}</p>
            </div>
        </aside>

        <div class="app-frame">
            <header class="topbar">
                <div class="topbar__title">
                    <a class="topbar__brand" href="{{ route('dashboard') }}" aria-label="S3PAPD">
                        <x-brand-mark :size="28" />
                        <span class="topbar__brand-text">S3PAPD</span>
                    </a>
                    <span class="topbar__crumb">S3PAPD <span aria-hidden="true">/</span> @yield('title', 'Ringkasan')</span>
                </div>
                <div class="topbar__actions">
                    <button type="button" class="icon-button" data-theme-toggle aria-label="Ganti tema" aria-pressed="false" title="Ganti tema">
                        <span class="theme-icon theme-icon--light"><x-icon name="sun" :size="18" /></span>
                        <span class="theme-icon theme-icon--dark"><x-icon name="moon" :size="18" /></span>
                    </button>
                    <div class="dropdown">
                        <button class="topbar-user" type="button" data-bs-toggle="dropdown" aria-expanded="false">
                            <x-avatar :nama="$pengguna->nama" size="sm" />
                            <span class="topbar-user__copy">
                                <strong>{{ $pengguna->nama }}</strong>
                                <small>{{ $pengguna->peran->label() }}</small>
                            </span>
                            <x-icon name="chevron-down" :size="15" />
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end app-dropdown">
                            <li class="dropdown-header">{{ $pengguna->username }}</li>
                            <li><a class="dropdown-item" href="{{ route('dashboard') }}">Ringkasan</a></li>
                            <li><hr class="dropdown-divider"></li>
                            <li>
                                <form method="POST" action="{{ route('logout') }}">
                                    @csrf
                                    <button class="dropdown-item dropdown-item--danger" type="submit">Keluar</button>
                                </form>
                            </li>
                        </ul>
                    </div>
                </div>
            </header>

            <main id="main-content" class="page" tabindex="-1">
                @if(session('status'))
                    <div class="toast toast--success" data-toast role="status">
                        <x-icon name="check-circle" :size="18" />
                        <span>{{ session('status') }}</span>
                        <button type="button" class="toast__close" data-toast-close aria-label="Tutup notifikasi"><x-icon name="x" :size="15" /></button>
                    </div>
                @endif

                @if($errors->any())
                    <div id="error-summary" class="alert app-alert app-alert--danger" role="alert" tabindex="-1">
                        <x-icon name="alert-circle" :size="19" />
                        <div>
                            <p class="app-alert__title">Periksa kembali data berikut</p>
                            <ul class="app-alert__list">
                                @foreach($errors->all() as $error)
                                    <li>{{ $error }}</li>
                                @endforeach
                            </ul>
                        </div>
                    </div>
                @endif

                @yield('content')
            </main>

            <footer class="page-footer">
                <span>S3PAPD · Diskominfo Kabupaten Lampung Utara</span>
                <span>Waktu server {{ now()->format('H:i') }} WIB</span>
            </footer>
        </div>

        <nav class="mobile-nav" aria-label="Navigasi seluler">
            @foreach($menu as $item)
                <a class="mobile-nav__item {{ $item['aktif'] ? 'is-active' : '' }}"
                   href="{{ route($item['route']) }}"
                   @if($item['aktif']) aria-current="page" @endif>
                    <x-icon :name="$item['icon']" :size="20" />
                    <span>{{ $item['label'] }}</span>
                </a>
            @endforeach
        </nav>
    </div>
@else
    @yield('content')
@endauth

<div id="toast-region" class="toast-region" aria-live="polite" aria-atomic="true"></div>

<dialog id="confirm-dialog" class="confirm-dialog" aria-labelledby="confirm-title">
    <form method="dialog" class="confirm-dialog__panel">
        <span class="confirm-dialog__icon"><x-icon name="alert-triangle" :size="22" /></span>
        <h2 id="confirm-title" class="confirm-dialog__title">Konfirmasi tindakan</h2>
        <p class="confirm-dialog__message" id="confirm-message">Apakah Anda yakin ingin melanjutkan?</p>
        <div class="confirm-dialog__actions">
            <button class="btn btn-ghost" value="cancel">Batal</button>
            <button class="btn btn-danger" value="confirm" id="confirm-accept">Ya, lanjutkan</button>
        </div>
    </form>
</dialog>

<script src="{{ asset('vendor/jquery/jquery.min.js') }}"></script>
<script src="{{ asset('vendor/bootstrap/bootstrap.bundle.min.js') }}"></script>
<script src="{{ asset('vendor/datatables/jquery.dataTables.min.js') }}"></script>
<script src="{{ asset('vendor/datatables/dataTables.bootstrap5.min.js') }}"></script>
<script src="{{ asset('assets/app.js') }}"></script>
@stack('scripts')
</body>
</html>
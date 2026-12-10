@extends('layouts.app')

@section('title', 'Masuk')

@section('content')
    <div class="login-shell">
        <section class="login-brand" aria-labelledby="login-brand-title">
            <a class="brand" href="{{ url('/') }}" aria-label="S3PAPD">
                <x-brand-mark :size="40" />
                <span class="brand__copy">
                    <strong>S3PAPD</strong>
                    <small>Diskominfo Kabupaten Lampung Utara</small>
                </span>
            </a>

            <div class="login-brand__main">
                <span class="login-kicker">Ruang kerja layanan digital</span>
                <h1 id="login-brand-title">Satu tempat untuk setiap permintaan aplikasi daerah.</h1>
                <p class="login-brand__lede">
                    Dari usulan perangkat daerah sampai serah terima pekerjaan, seluruh perjalanan permintaan tercatat rapi dan dapat ditelusuri.
                </p>
                <ul class="login-points">
                    <li><x-icon name="shield" :size="15" /> Hak akses mengikuti peran dan perangkat daerah.</li>
                    <li><x-icon name="clock" :size="15" /> Riwayat status tersimpan sebagai jejak audit.</li>
                    <li><x-icon name="file-text" :size="15" /> Lampiran dan catatan pekerjaan tetap satu tempat.</li>
                </ul>
            </div>

            <div class="login-brand__foot">
                <span>Pemerintah Kabupaten Lampung Utara</span>
                <span>Waktu Indonesia Barat</span>
            </div>
        </section>

        <section class="login-form-wrap" aria-labelledby="login-title">
            <button type="button" class="icon-button login-theme" data-theme-toggle aria-label="Ganti tema" aria-pressed="false">
                <span class="theme-icon theme-icon--light"><x-icon name="sun" :size="18" /></span>
                <span class="theme-icon theme-icon--dark"><x-icon name="moon" :size="18" /></span>
            </button>

            <div class="login-card">
                <div class="login-card__head">
                    <p class="context-line">Masuk ke ruang kerja</p>
                    <h2 id="login-title">Selamat datang kembali.</h2>
                    <p>Gunakan akun yang diberikan admin Diskominfo untuk melanjutkan.</p>
                </div>

                @if($errors->has('login'))
                    <div class="alert app-alert app-alert--danger" role="alert">
                        <x-icon name="alert-circle" :size="19" />
                        <div>
                            <p class="app-alert__title">Tidak dapat masuk</p>
                            <p>{{ $errors->first('login') }}</p>
                        </div>
                    </div>
                @endif

                <form method="POST" action="{{ route('login.attempt') }}" class="auth-form" novalidate>
                    @csrf

                    <div>
                        <label for="login" class="form-label">Username atau email</label>
                        <div class="input-with-icon">
                            <x-icon name="user" :size="18" />
                            <input id="login" name="login" type="text" value="{{ old('login') }}"
                                   class="form-control @error('login') is-invalid @enderror"
                                   autocomplete="username" autocapitalize="none" spellcheck="false"
                                   required autofocus aria-describedby="login-error">
                        </div>
                        @error('login')<div class="field-error" id="login-error">{{ $message }}</div>@enderror
                    </div>

                    <div>
                        <label for="password" class="form-label">Password</label>
                        <div class="input-with-action">
                            <input id="password" name="password" type="password"
                                   class="form-control @error('password') is-invalid @enderror"
                                   autocomplete="current-password" required aria-describedby="password-error">
                            <button type="button" class="icon-button" data-password-toggle="password" aria-label="Tampilkan password" aria-pressed="false">
                                <x-icon name="eye" :size="18" />
                            </button>
                        </div>
                        @error('password')<div class="field-error" id="password-error">{{ $message }}</div>@enderror
                    </div>

                    <div class="form-check">
                        <input class="form-check-input" type="checkbox" name="remember" id="remember" value="1" @checked(old('remember'))>
                        <label class="form-check-label" for="remember">Ingat saya di perangkat ini</label>
                    </div>

                    <button class="btn btn-primary" type="submit">
                        <span class="btn-label">Masuk ke S3PAPD</span>
                    </button>
                </form>

                <div class="login-server">
                    <x-icon name="lock" :size="13" />
                    <span>Koneksi aman ·</span>
                    <code>{{ parse_url(config('app.url'), PHP_URL_HOST) ?: 's3papd.local' }}</code>
                </div>

                <p class="login-help">
                    Belum punya akses atau lupa password? Hubungi admin Diskominfo. Jangan bagikan password Anda kepada siapa pun.
                </p>

                <a class="login-apk" href="{{ config('app.apk_download_url') }}" rel="noopener">
                    <span class="login-apk__icon" aria-hidden="true">
                        <x-icon name="smartphone" :size="19" />
                    </span>
                    <span class="login-apk__copy">
                        <strong>Unduh aplikasi Android</strong>
                        <small>APK universal · Android 10+</small>
                    </span>
                    <x-icon name="download" :size="17" />
                </a>
            </div>
        </section>
    </div>
@endsection
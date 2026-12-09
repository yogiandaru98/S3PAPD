# S3PAPD Mobile (Flutter)

Klien mobile **read-only** Sistem Pengelolaan Permintaan Pengembangan Aplikasi
Perangkat Daerah — Dinas Komunikasi dan Informatika Kabupaten Lampung Utara.

Menampilkan daftar & detail permintaan sesuai RBAC peran pengguna (admin,
developer, operator) dari REST API Laravel Sanctum. Tidak ada aksi
buat/ubah/hapus/status dari mobile.

## Struktur

```
mobile/
├── lib/
│   ├── models/     # DTO + fromJson (User, Permintaan, Riwayat, Progres, Lampiran)
│   ├── services/   # ApiService (Dio), TokenStorage (secure), ServerConfigService
│   ├── providers/  # AuthProvider, ServerProvider, PermintaanProvider, DetailProvider
│   ├── screens/    # Login, Pengaturan Server, Daftar, Detail
│   ├── widgets/    # StatusBadge, Timeline, InfoRow, ErrorView, format tanggal
│   └── main.dart   # MultiProvider + AuthGate (auto-logout 401)
└── test/           # unit test parsing model & state
```

## Menjalankan

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

APK universal hasil build: `build/app/outputs/flutter-apk/app-release.apk`
(salin ke `/release/app-release.apk`). `minSdk 29` (Android 10+), target 36,
tidak split-per-abi.

**Hasil build terverifikasi:** `release/app-release.apk` — 49,6 MB, package
`id.go.lampungutara.s3papd`, label **S3PAPD**, `sdkVersion 29`,
`targetSdkVersion 36`. `flutter test` 18 test lulus. `flutter analyze
--no-fatal-infos` hanya menyisakan 5 info deprecation `material.dart` dari
Flutter 3.50 (tanpa error/warning).

## Base URL API

Default: `http://10.0.2.2:8000/api` (emulator Android mengakses host lewat
10.0.2.2). Bisa diubah dari aplikasi: **Login → Pengaturan Server** — tersimpan
di `shared_preferences`, berlaku tanpa compile ulang.

- **Emulator:** biarkan default `http://10.0.2.2:8000/api`.
- **Perangkat fisik:** ganti ke `http://<IP-LAN-komputer-server>:8000/api`
  (contoh: `http://192.168.1.10:8000/api`); komputer dan HP harus satu jaringan
  dan server mengizinkan koneksi dari IP tersebut.

Tombol **Uji Koneksi** memanggil `GET /api/me`: respons `401` berarti server
terjangkau (hanya butuh login), error jaringan berarti tidak terjangkau.

> **Cleartext HTTP:** `AndroidManifest.xml` memakai
> `android:usesCleartextTraffic="true"` agar bisa login ke server lokal HTTP.
> **Produksi wajib HTTPS** — ubah ke `false` (atau pakai network security
> config) saat server memakai sertifikat TLS.

## Build dengan base URL bawaan berbeda (opsional)

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com/api
```

Nilai ini hanya fallback awal; pengguna tetap bisa menggantinya dari layar
Pengaturan Server.

## Fitur

- Login username/email + password; token Sanctum disimpan terenkripsi
  (`flutter_secure_storage`); logout mencabut token server lalu hapus lokal.
- 401 dari API mana pun → token dihapus → kembali ke Login dengan pesan
  **"Sesi berakhir. Silakan login kembali."**
- Daftar permintaan: badge warna status & prioritas, filter status,
  pull-to-refresh, infinite scroll, loading/empty/error + tombol Coba Lagi.
- Detail: data lengkap, timeline `riwayat_status`, `progres_pekerjaan`
  (progress bar persentase), metadata lampiran (nama, tipe, ukuran).
- Semua pesan galat & format tanggal berbahasa Indonesia
  (`dd MMM yyyy HH:mm ... WIB`, nama bulan Indonesia).
- Paket: `id.go.lampungutara.s3papd`, label aplikasi **S3PAPD**.

## Akun uji

| Peran | Username | Password |
|---|---|---|
| Admin | `admin` | `Admin#2026` |
| Developer | `dev1` | `Dev#2026` |
| Operator | `operator.dinas` | `Operator#2026` |

## Catatan teknis

- Envelope API: `{success, message, data, meta}`; list memuat meta pagination
  (`page`, `per_page`, `total`).
- Token tidak pernah dicatat di log maupun URL.
- Timeout: koneksi 10 detik, respons 20 detik.

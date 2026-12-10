# S3PAPD Mobile (Flutter)

Klien Android **paritas fitur** Sistem Pengelolaan Permintaan Pengembangan
Aplikasi Perangkat Daerah — Dinas Komunikasi dan Informatika Kabupaten Lampung
Utara. Operator, admin, dan developer memakai aplikasi yang sama dengan menu
sesuai peran; otorisasi tetap dihitung server (policy + state machine).

Fitur utama: dashboard per peran, daftar dengan pencarian/filter, ajukan dan
ubah permintaan beserta lampiran, unduh lampiran, verifikasi/tolak/setujui +
penugasan developer (admin), aksi developer (kerjakan, progres, selesai), serta
kelola pengguna dan perangkat daerah (admin).

## Struktur

```
mobile/
├── lib/
│   ├── models/     # DTO + fromJson (permintaan, dashboard, pilihan, admin)
│   ├── services/   # ApiService (Dio), upload/download, token & base URL
│   ├── providers/  # Auth, ringkasan, permintaan, detail, pengguna, OPD
│   ├── screens/    # Shell, dashboard, daftar, form, detail, admin, akun
│   ├── widgets/    # Badge, timeline, filter sheet, rail alur, format
│   └── main.dart   # MultiProvider + AuthGate (auto-logout 401)
└── test/           # parsing model, provider, aksi, error validasi per field
```

## Menjalankan

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

APK universal: `build/app/outputs/flutter-apk/app-release.apk` (salin ke
`/release/app-release.apk`). `minSdk 29` (Android 10+), target 36, tidak
split-per-abi. Versi aplikasi `1.2.0+3`.

**Hasil build terverifikasi:** 53,0 MB, package `id.go.lampungutara.s3papd`,
label **S3PAPD**, `flutter test` 40 test lulus. `flutter analyze
--no-fatal-infos` hanya menyisakan info deprecation `material.dart` dari
Flutter 3.50 (tanpa error/warning). Plugin `file_picker` 10.x masih memakai
Kotlin Gradle Plugin; Flutter memberi peringatan masa depan, bukan kegagalan.

## Base URL API

Default: `http://10.0.2.2:8000/api` (emulator Android mengakses host lewat
10.0.2.2). Produksi: `https://diskominfotik.alwaysdata.net/api`. Bisa diubah dari
tab **Akun → Server API** — tersimpan di `shared_preferences`, berlaku tanpa
compile ulang.

- **Emulator:** biarkan default `http://10.0.2.2:8000/api`.
- **Perangkat fisik:** ganti ke `http://<IP-LAN-komputer-server>:8000/api`;
  komputer dan HP harus satu jaringan.

Tombol **Simpan & uji koneksi** memanggil `GET /api/me`: `401` berarti server
terjangkau, error jaringan berarti tidak.

> **Cleartext HTTP:** `AndroidManifest.xml` memakai
> `android:usesCleartextTraffic="true"` untuk server lokal HTTP.
> **Produksi wajib HTTPS**.

## Build dengan base URL bawaan berbeda (opsional)

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com/api
```

Nilai ini hanya fallback awal; pengguna tetap bisa menggantinya dari tab Akun.

## Fitur per peran

- **Semua:** login/logout, token terenkripsi, auto-logout 401, dashboard,
  daftar + pencarian/status, filter prioritas/OPD/developer (admin), detail,
  unduh lampiran, tema Sistem/Terang/Gelap, pengaturan server.
- **Operator:** ajukan permintaan (PDF/JPG/PNG maks 2 MB), ubah/hapus saat
  `diajukan`, tambah lampiran pada saat mengubah.
- **Admin:** verifikasi, tolak dengan alasan, setujui dengan prioritas +
  developer; kelola pengguna dan perangkat daerah dari tab **Data**.
- **Developer:** kerjakan, catat progres + persentase, tandai selesai dengan
  catatan; hanya untuk tugas yang ditugaskan.

Semua pesan galat & format tanggal berbahasa Indonesia
(`dd MMM yyyy HH:mm ... WIB`). Validasi server tampil per field tanpa
menghapus input.

## Akun uji

| Peran | Username | Password |
|---|---|---|
| Admin | `admin` | `Admin#2026` |
| Developer | `dev1` | `Dev#2026` |
| Operator | `operator.dinas` | `Operator#2026` |

## APK produksi

- Unduhan publik: `https://github.com/yogiandaru98/S3PAPD/releases/download/final-releases/app-release.apk`
- Tombol unduh juga tersedia di halaman login web produksi.

## Catatan teknis

- Envelope API: `{success, message, data, meta}`; list memuat meta pagination.
- Token tidak pernah dicatat di log maupun URL; unduhan lampiran memakai
  Bearer + `ResponseType.bytes`, lalu dibuka lewat `open_filex`.
- Timeout: koneksi 10 detik, respons 20 detik.
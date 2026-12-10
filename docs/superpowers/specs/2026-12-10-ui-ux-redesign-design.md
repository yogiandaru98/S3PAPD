# S3PAPD UI/UX Redesign — Design

**Status:** disetujui 2026-12-10 (arah A, tema gelap web + Android, aksi developer di Android)

> **Revisi 2026-12-11 — paritas fitur Android.** Palet final mengikuti referensi pengguna: navy `#050C26`/`#08163D`, biru `#1D4ED8`, cyan `#22D3EE`, ice blue `#EAF1FF`, dan putih (lihat `README.md` serta `backend/public/assets/app.css`). Android diperluas dari aksi developer menjadi paritas per peran: dashboard, CRUD permintaan + lampiran, verifikasi/tolak/setujui, dan kelola pengguna/OPD. Dokumen ini mempertahankan keputusan desain awal; bagian API di bawah diperluas di §“API additions for Android actions”.

## Intent

S3PAPD adalah ruang kerja internal Diskominfo Kabupaten Lampung Utara untuk permintaan pengembangan aplikasi perangkat daerah. Tiga peran memakai produk yang sama dengan pekerjaan berbeda: operator mengajukan, admin memverifikasi/menyetujui, developer mengerjakan. UI lama adalah Bootstrap/Material default; alur kerja enam status tidak terlihat, status hanya dibedakan warna, dan kedua platform terasa seperti scaffold.

Tujuan redesign: membuat alur kerja menjadi struktur utama antarmuka, menaikkan kualitas visual dan aksesibilitas, serta menyamakan bahasa desain web dan Android tanpa mengubah aturan bisnis.

## Goals

- Web dan Android memakai token warna, tipografi, jarak, radius, dan status yang sama.
- Alur kerja enam status terlihat sebagai rail/stepper, bukan hanya badge.
- Semua halaman web responsif pada 360/768/1024/1440, tema terang/gelap, keyboard-first.
- Android punya fitur paritas: dashboard, daftar/filter, ajukan/ubah/hapus + lampiran, detail dengan unduhan, aksi admin, aksi developer, serta master data admin.
- Status tidak pernah disampaikan lewat warna saja: selalu ada label dan/atau ikon.
- Kontras teks minimal 4.5:1; target sentuh minimal 44px web / 48dp Android.

## Non-goals

- Tidak mengubah state machine, RBAC, kontrak API yang sudah ada, atau skema database.
- Android memakai policy dan state machine yang sama; aksi admin/operator/developer dihitung server dan tidak mengubah aturan bisnis.
- Tidak menambah grafik pihak ketiga; dashboard memakai bar/rail CSS yang dapat dibaca pembaca layar.
- Tidak mengganti Bootstrap/DataTables/jQuery yang sudah menjadi fondasi web.

## Constraints

- Laravel 12, Blade, Bootstrap 5.3 lokal, DataTables lokal, vanilla fetch.
- Flutter 3.50, Provider, Dio, `flutter_secure_storage`, minSdk 29.
- Timezone `Asia/Jakarta`; salinan UI berbahasa Indonesia.
- Aset font/ikon harus lokal agar aplikasi tetap tampil saat tanpa internet.
- Semua form mutasi tetap memakai CSRF dan validasi server.

## Approaches considered

1. **Ruang Kerja Layanan (dipilih)** — emerald dalam, kanvas netral, aksen amber, Plus Jakarta Sans, sidebar + rail status + stepper alur kerja. Paling seimbang antara kepadatan data, karakter layanan publik, dan konsistensi lintas platform.
2. **Konsol Operasional** — slate monokrom, tabel padat, angka monospace. Cepat untuk admin/developer, tetapi dingin untuk operator dan lebih dekat ke template dashboard umum.
3. **Editorial Sipil** — serif besar, kertas putih, garis rambut. Berkarakter, tetapi memperlambat pemindaian tabel dan memakai kombinasi yang mudah terbaca sebagai default generator desain.

## Design system

### Color tokens (light)

| Token | Value | Use |
|---|---|---|
| `--forest-950` | `#071E17` | sidebar, teks di atas terang |
| `--forest-900` | `#0A2A20` | sidebar gradient |
| `--forest-700` | `#135846` | primary |
| `--forest-600` | `#176B54` | hover primary |
| `--sun-400` | `#F2BC5B` | aksen, fokus di sidebar |
| `--canvas` | `#F4F6F2` | latar halaman |
| `--surface` | `#FFFFFF` | panel |
| `--ink` | `#12211B` | teks utama |
| `--muted` | `#5B6B62` | teks sekunder |
| `--line` | `#DCE3DA` | garis |
| `--danger` | `#B42318` | ditolak/terlambat |
| `--info` | `#175CD3` | diverifikasi |
| `--warning` | `#B54708` | dikerjakan |
| `--success` | `#067647` | selesai |

Status: `diajukan` slate, `diverifikasi` blue, `disetujui` teal, `dikerjakan` amber, `selesai` green, `ditolak` red. Setiap badge memuat dot + label; di tabel status juga teks.

Dark mode memakai kanvas `#0B1411`, surface `#121E19`, garis `#24342C`, teks `#E8EFE9`, muted `#A6B7AD`; warna status diterangkan agar kontras tetap ≥4.5:1 pada surface gelap.

### Typography

Plus Jakarta Sans (satu keluarga, variabel 400–800) untuk web dan Android. Skala: display 34/40, H1 28/36, H2 20/28, H3 16/24, body 15/24 web & 16/24 Android, caption 12/18. Angka ringkasan memakai `font-variant-numeric: tabular-nums`.

### Layout

- Web: sidebar 248px (desktop), topbar 64px, konten maksimum 1280px, gutter 32px/20px mobile, bottom nav 2–4 item di bawah 1024px.
- Panel datar: 1px border, radius 2px, tanpa shadow; hanya popover/toast yang ber-shadow.
- Detail: konten 2fr + rail alur kerja 1fr yang sticky di desktop, turun ke bawah konten di mobile.
- Android: gutter 20px, kartu radius 16px, 8dp rhythm, app bar tanpa shadow berlebih, bottom sheet untuk aksi.

### Components

`x-icon` (SVG stroke 1.8), `x-status-badge`, `x-priority-badge`, `x-avatar`, `x-empty-state`, `x-field-error`. Form controls 44px+, focus ring 3px, label selalu terlihat. Tabel punya caption/aria-label, header sticky, dan versi kartu di mobile.

### Motion

Hanya transisi umpan balik 120–220ms (`ease-out`), rail/stepper tanpa animasi dekoratif. `prefers-reduced-motion: reduce` mematikan transisi. Android memakai `AnimationStyle.noAnimation` saat reduced motion terdeteksi.

## Workflow rail

Urutan utama: Diajukan → Diverifikasi → Disetujui → Dikerjakan → Selesai. `Ditolak` adalah cabang terminal dari Diajukan/Diverifikasi dan ditampilkan sebagai langkah merah terpisah. Langkah selesai diberi ikon centang; langkah aktif diberi penanda; langkah mendatang diredupkan. Teks status selalu ada.

## API additions for Android actions

`GET /api/permintaan/{id}` menambah:

```json
"aksi": { "ubah": false, "hapus": false, "verifikasi": true, "tolak": true, "setujui": false, "kerjakan": false, "tambah_progres": false, "selesai": false }
```

Revisi paritas menambah `POST/PUT/DELETE /api/permintaan`, `POST /api/permintaan/{id}/lampiran`, `GET /api/lampiran/{id}`, `POST /api/permintaan/{id}/verifikasi|tolak|setujui`, `GET /api/ringkasan`, `GET /api/pilihan`, serta `/api/admin/users` dan `/api/admin/perangkat-daerah`. Detail admin pada status `diverifikasi` memuat `pilihan_penugasan` (developer + tugas aktif).

Endpoint baru, semua `auth:sanctum` + `throttle:60,1`:

- `POST /api/permintaan/{permintaan}/kerjakan` body `{catatan?}` → envelope detail.
- `POST /api/permintaan/{permintaan}/progres` body `{catatan, persentase?}` → envelope detail.
- `POST /api/permintaan/{permintaan}/selesai` body `{catatan}` → envelope detail.

Otorisasi memakai policy yang ada; transisi memakai `StatusTransitionService`; respons memuat detail terbaru agar klien tidak perlu request kedua.

## Acceptance

- Tidak ada halaman web yang masih memakai navbar biru/kartu shadow default.
- 360px: tidak ada horizontal scroll; aksi tabel dapat dijangkau.
- Light/dark: kontras teks utama dan muted ≥4.5:1 pada surface.
- Keyboard: skip link, fokus terlihat, dialog konfirmasi Escape, form error terhubung.
- Android: tes provider/model/aksi lulus; APK terpasang; login, filter, detail, aksi developer, tema gelap terbukti di emulator.
- Backend: seluruh tes lama + tes endpoint aksi baru lulus.
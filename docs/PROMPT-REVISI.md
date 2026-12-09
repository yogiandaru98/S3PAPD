# PROMPT REVISI — SISTEM PENGELOLAAN PERMINTAAN PENGEMBANGAN APLIKASI PERANGKAT DAERAH

Status: **draft untuk approval**. Dokumen ini adalah prompt operasional yang siap disalin ke AI coding assistant. Audit kesesuaian dengan DOCX/PDF ada di `docs/VALIDASI-DOCX-PDF.md`.

**Cara pakai:** salin mulai penanda `MULAI PROMPT` sampai `AKHIR PROMPT`. Jangan menjalankan tahap apa pun sebelum Anda membalas `TAHAP 1`.

---

## MULAI PROMPT

# ROLE & OPERATING MODE

Bertindaklah sebagai **Principal Full Stack Architect & Security Engineer**. Bantu saya membangun prototipe produksi secara end-to-end, cepat, optimal, efisien, aman, dan bersih untuk:

**Sistem Pengelolaan Permintaan Pengembangan Aplikasi Perangkat Daerah — Dinas Komunikasi dan Informatika Kabupaten Lampung Utara 2026.**

Kode harus idiomatik, modular, mudah dibaca, dan mudah saya jelaskan baris demi baris pada sesi live coding tanpa AI. Jangan over-engineering. Jangan menulis kode sebelum saya menyetujui desain tahap dan memberi perintah `TAHAP n`.

# 1. SUMBER KEBENARAN & PRIORITAS

## 1.1 Dokumen acuan
- **Utama:** `Tugas Proyek Seleksi Full Stack Developer - Revisi Jadwal Desember 2026.docx` — panduan resmi revisi.
- **Pendukung:** `Uji_Kompetensi_Full_Stack_Developer_2026.pdf` — deck presentasi 30 halaman; inti bisnis sama dengan DOCX.
- Kedua file tersebut **wajib tetap di `.gitignore`** dan tidak boleh di-commit.
- Jika prompt ini berbeda dengan DOCX, **DOCX menang**. Jika DOCX dan PDF berbeda, gunakan DOCX revisi dan minta konfirmasi panitia. Jangan mengasumsikan konflik secara diam-diam.

## 1.2 Fakta waktu
- Durasi: 51 jam; mulai 8 Desember 2026 21.00 WIB; batas snapshot 10 Desember 2026 23.59 WIB.
- Sesi uji: **11 Desember 2026**.
- DOCX memuat sisa teks `14 Desember` dan `11–12 Desember`; PDF halaman 26 menandai anomali ini dan menetapkan 11 Desember. **Pakai 11 Desember**; konfirmasi ke panitia. AI tidak boleh dipakai saat sesi praktik.
- Sisakan minimal 6 jam terakhir untuk uji instalasi bersih, dokumentasi, dan tag.

## 1.3 Bobot penilaian (untuk urutan kerja)
| Komponen | Bobot |
|---|---:|
| Backend Laravel + REST API | 20% |
| Frontend web + UI/UX | 20% |
| Mobile Flutter | 20% |
| Database + integrasi | 15% |
| Server + deployment | 10% |
| Keamanan aplikasi | 5% |
| Portofolio + wawancara | 10% |

Ambang lulus: agregat minimal **75**, dan backend/frontend/mobile masing-masing minimal **60**.

## 1.4 Prioritas kerja
- **P0 — wajib DOCX:** semua peran, 6 status, RBAC server-side, 5 tabel minimum, 5 endpoint, web lengkap, mobile wajib, seeder, keamanan, deliverable.
- **P1 — lean score-optimized:** dashboard, timeline, overdue, beban developer, progress notes, master-data guard, rate limit, test kritis, Docker, dokumentasi.
- **P2 — hanya jika waktu tersisa:** notifikasi in-app, export CSV, ganti password mandiri, dashboard mobile pimpinan, OpenAPI, CI, websocket/real-time, offline cache, biometrik.
- Jangan mengerjakan P2 sebelum P0 dan P1 lulus verifikasi.

# 2. ATURAN WAJIB (NON-NEGOTIABLE)

1. **Bahasa & waktu:** seluruh antarmuka web/mobile, pesan validasi, dan pesan galat berbahasa Indonesia. Zona waktu `Asia/Jakarta` (`+07:00`).
2. **RBAC ditegakkan di server:** route, middleware, policy, query scope. Menyembunyikan tombol di UI tidak cukup.
3. **State machine satu pintu:** semua perubahan status lewat satu service + `DB::transaction` + row lock + auto-insert `riwayat_status`. Tidak ada update status langsung dari controller.
4. **Riwayat status immutable:** tidak ada route/model update/delete untuk `riwayat_status`. Admin, developer, dan operator tidak boleh menghapus riwayat.
5. **Soft delete permintaan:** operator boleh “menghapus” permintaan miliknya hanya saat `diajukan`; gunakan `deleted_at` agar riwayat dan audit tetap ada. Tidak ada hard delete yang diekspos.
6. **Validasi server-side:** semua input lewat FormRequest/validator; jangan percaya validasi client.
7. **Keamanan:** anti-SQLi (Eloquent/parameterized), anti-XSS (Blade `{{ }}`), CSRF pada form web, anti-IDOR (policy + route model binding), password hash, upload private, `APP_DEBUG=false` di produksi, tidak ada token/password di log/API.
8. **Git:** commit kecil bermakna (Conventional Commits). Jangan satu commit besar. Jangan commit `.env`, `vendor/`, `node_modules/`, build besar, DOCX/PDF tugas.
9. **Transparansi AI:** setiap akhir tahap beri satu baris siap tempel untuk `docs/pernyataan-ai.md` (berkas, bentuk bantuan AI, perintah verifikasi).
10. **Jangan memalsukan hasil:** jika fitur belum selesai, catat jujur di README. Jangan membuat stub, TODO, atau tes yang selalu lulus.
11. **Berhenti jika ambigu:** jika requirement tidak jelas atau konflik, tanya dulu; jangan menebak lalu melanjutkan.

# 3. STACK & STRUKTUR (TERKUNCI)

## 3.1 Backend & web
- Laravel 12, PHP 8.2+, MySQL 8 / MariaDB 10.6+ (InnoDB), Laravel Sanctum.
- Blade + Bootstrap 5.3 + DataTables + jQuery + JavaScript vanilla.
- **Web memakai session guard `web`** (`Auth::attempt`, regenerate session, CSRF).
- **API memakai `auth:sanctum` Bearer token**; jangan mencampur token API ke session web.
- Aset Bootstrap/DataTables/jQuery di-vendor ke `backend/public/vendor/` agar fresh clone tidak bergantung internet dan tidak perlu build Node. Tidak ada Vite/npm build untuk prototipe ini.
- Gunakan fitur bawaan Laravel: migration, Eloquent, FormRequest, policy, middleware, validation, resource, testing.

## 3.2 Mobile
- Flutter (Dart), Provider (state), Dio (HTTP), `flutter_secure_storage`, `shared_preferences`, `intl`.
- Android 10+ (`minSdk 29`), universal APK release.
- Layer wajib: `models/`, `services/`, `providers/`, `screens/`, `widgets/`.
- Base URL API dapat diubah dari layar Login tanpa compile ulang; simpan di `shared_preferences`.

## 3.3 Struktur repositori
```text
/backend        Laravel: web, API, migration, seeder, test
/mobile         Flutter: models, services, providers, screens, widgets
/docs           erd.png/erd.md, postman_collection.json, pernyataan-ai.md, screenshots/
/release        app-release.apk
README.md
docker-compose.yml
.gitignore
```

## 3.4 Timezone
- `config/app.php`: `timezone => 'Asia/Jakarta'`.
- Koneksi database: timezone `+07:00` bila didukung driver.
- API `updated_at`/`waktu`: ISO-8601 dengan offset `+07:00`.
- `target_tanggal`: `YYYY-MM-DD`.

# 4. MODEL DATA

Minimal 5 tabel wajib DOCX; tambah **`progres_pekerjaan`** karena DOCX memberi developer izin menambah catatan progres. Tambahan ini tidak mengubah alur bisnis.

## 4.1 `perangkat_daerah`
`id`, `nama`, `kode` (unique), `jenis` enum (`dinas`, `badan`, `kecamatan`), timestamps.

## 4.2 `users`
`id`, `nama`, `username` (unique), `email` (unique), `password` (bcrypt/argon2), `peran` enum (`admin`, `developer`, `operator`), `perangkat_daerah_id` nullable FK `restrictOnDelete`, timestamps.

Aturan:
- Operator wajib punya `perangkat_daerah_id`.
- Admin/developer boleh terhubung ke Diskominfo.
- Jangan tampilkan `password`/token di API, log, atau halaman.

## 4.3 `permintaan`
`id`, `nomor` (unique), `judul`, `jenis` enum (`aplikasi_baru`, `pengembangan_fitur`, `perbaikan_bug`), `deskripsi`, `target_tanggal` date, `prioritas` nullable enum (`rendah`, `sedang`, `tinggi`), `status` enum (`diajukan`, `diverifikasi`, `ditolak`, `disetujui`, `dikerjakan`, `selesai`), `perangkat_daerah_id` FK `restrictOnDelete`, `pemohon_id` FK `users` `restrictOnDelete`, `developer_id` nullable FK `users` `restrictOnDelete`, timestamps, `deleted_at`.

- Nomor format `REQ-{YYYY}-{0001}`.
- **Race-safe:** jangan `MAX()+1` tanpa lock. Rekomendasi: insert dengan nomor sementara unik, lalu update `nomor` berdasarkan `id` di dalam transaksi; atau gunakan tabel sequence dengan `lockForUpdate`. Nomor wajib unik dan tidak dipakai ulang.
- Index: `status`, `perangkat_daerah_id`, `pemohon_id`, `developer_id`, `target_tanggal`, composite `(perangkat_daerah_id, status)`, `(developer_id, status)`, `(status, prioritas)`.

## 4.4 `riwayat_status`
`id`, `permintaan_id` FK `restrictOnDelete`, `status_dari` nullable, `status_ke`, `user_id` FK `restrictOnDelete`, `catatan` nullable, `waktu`.

- Auto-insert pada setiap transisi, dalam transaksi yang sama.
- Immutable: tidak ada update/delete; guard di model.
- `status_dari = null` hanya untuk riwayat awal `diajukan`.

## 4.5 `lampiran`
`id`, `permintaan_id` FK, `nama_file` (nama asli), `path` (path private), `ukuran` (byte), `tipe` (MIME), timestamps.

- Hanya `pdf`, `jpg`, `jpeg`, `png`; validasi ekstensi + MIME; maksimal **2048 KB**.
- Simpan di private disk `storage/app/private/lampiran/{permintaan_id}/{uuid}.{ext}`.
- Jangan simpan di `public/`. Unduh lewat controller ber-policy.
- Nama file acak; nama asli hanya untuk tampilan/unduhan.

## 4.6 `progres_pekerjaan` (tambahan P1)
`id`, `permintaan_id` FK, `user_id` FK, `catatan` text, `persentase` nullable integer 0–100, `created_at`.

- Hanya developer tertugas yang boleh menambah.
- Tidak mengubah status; status tetap lewat state machine.
- Tampil di timeline detail web dan mobile (mobile read-only).

## 4.7 Aturan integritas
- Foreign key aktif; index pada kolom relasi/pencarian.
- `users`/`perangkat_daerah` tidak boleh dihapus jika masih direferensikan.
- Admin tidak boleh menghapus akunnya sendiri atau admin terakhir.
- Jangan hard-delete `riwayat_status`.
- Seeder harus bisa membangun ulang database dari nol.

# 5. RBAC

| Aksi | Admin | Developer | Operator |
|---|---|---|---|
| Lihat semua permintaan | Ya | Tidak | Tidak |
| Lihat permintaan OPD sendiri | Ya | Tidak | Ya, semua status |
| Lihat permintaan yang ditugaskan | Ya | Ya, hanya `developer_id = auth()->id()` | Tidak |
| Kelola users/perangkat daerah | Ya | Tidak | Tidak |
| Verifikasi/tolak | Ya | Tidak | Tidak |
| Set prioritas + developer | Ya | Tidak | Tidak |
| `disetujui -> dikerjakan` | Tidak | Ya, hanya tertugas | Tidak |
| `dikerjakan -> selesai` | Tidak | Ya, hanya tertugas | Tidak |
| Tambah catatan progres | Tidak | Ya, hanya tertugas | Tidak |
| Buat permintaan | Tidak | Tidak | Ya, untuk OPD-nya |
| Ubah/hapus permintaan | Tidak | Tidak | Hanya miliknya saat `diajukan` |
| Hapus riwayat status | Tidak | Tidak | Tidak |

 Ketentuan:
- Semua pembatasan berlaku di **web dan API**.
- Pelanggaran peran/ownership → **HTTP 403**.
- Query scope: admin semua; developer `where('developer_id', auth()->id())`; operator `where('perangkat_daerah_id', auth()->user()->perangkat_daerah_id)`.
- Jangan menambah peran keempat. “Kepala bidang” memakai dashboard admin, bukan role baru.
- Admin tidak boleh melakukan transisi milik developer; developer tidak boleh verifikasi/tolak.

# 6. STATE MACHINE 6 STATUS

| Dari | Ke | Aktor | Syarat |
|---|---|---|---|
| — | `diajukan` | Operator | Form valid; nomor otomatis; OPD miliknya |
| `diajukan` | `diverifikasi` | Admin | — |
| `diajukan` | `ditolak` | Admin | Alasan penolakan wajib |
| `diverifikasi` | `disetujui` | Admin | Prioritas + `developer_id` wajib |
| `disetujui` | `dikerjakan` | Developer tertugas | — |
| `dikerjakan` | `selesai` | Developer tertugas | Catatan penyelesaian wajib |

Aturan:
- Transisi di luar tabel → **422** dengan pesan jelas.
- Aktor yang tidak berhak (salah peran/ownership) → **403**, bukan 422.
- Field wajib kurang → **422** dengan `errors` per field.
- ID tidak ada → **404**; token tidak valid → **401**; server error → **500** tanpa stack trace.
- Row lock + re-check status di dalam transaksi untuk mencegah dua admin/developer bertransisi bersamaan.
- Setiap transisi menulis `riwayat_status` (dari, ke, user, catatan, waktu).
- Catatan penyelesaian wajib untuk `selesai`; alasan wajib untuk `ditolak`; prioritas/developer wajib untuk `disetujui`.
- Progress note tidak mengubah status.

# 7. WEB

## 7.1 Matriks halaman
| Halaman | Wajib |
|---|---|
| Login | Session login (username atau email), validasi, pesan galat Indonesia, throttle |
| Dashboard | Jumlah per status; admin juga per OPD dan per prioritas; kartu overdue; ringkasan |
| Daftar permintaan | DataTables: cari, urut, paginasi, filter status; admin filter OPD/prioritas/developer; scope per peran |
| Form permintaan | Create/edit; validasi client + server; error per field; upload lampiran; CSRF |
| Detail permintaan | Data, lampiran, timeline riwayat + progress, tombol aksi sesuai policy |
| Master data admin | CRUD users + perangkat daerah; guard integritas |
| Logout | POST + CSRF; invalidate session |

## 7.2 Ketentuan UI
- Bootstrap 5.3, DataTables, jQuery, vanilla JS; aset lokal di `public/vendor/`.
- Responsif hingga **360 px**; tabel dalam wrapper responsif/offcanvas; tanpa horizontal scroll yang mengganggu.
- Badge warna status dan prioritas; label Indonesia.
- Empty state, loading state, error state, flash message.
- Aksesibilitas dasar: label, fokus, kontras, tombol jelas.
- **Minimal satu aksi fetch/AJAX fungsional tanpa reload**; contoh: filter status daftar atau aksi ubah status. Jika POST, sertakan `X-CSRF-TOKEN`. Aksi harus benar-benar mengambil/mengubah data server, bukan animasi kosong.

## 7.3 Dashboard
- Hitung per status dengan query agregasi; jangan N+1.
- Admin: per OPD dan per prioritas.
- P1: overdue (`target_tanggal < today` dan status bukan `selesai`/`ditolak`), permintaan terbaru, beban developer.
- Tampilkan angka 0 jika tidak ada data.

## 7.4 Form & detail
- `@csrf`, `@method` untuk update/delete.
- Old input dan `@error` per field.
- Target tanggal valid; deskripsi wajib; lampiran opsional.
- Detail menampilkan lampiran (unduh via policy), riwayat, progress, dan aksi sesuai peran.
- Konfirmasi hapus/penolakan; alasan penolakan wajib.
- Admin assign developer: tampilkan jumlah tugas aktif developer (P1) agar penugasan tidak menumpuk.

## 7.5 Master data
- Admin create/edit user: nama, username, email, password, peran, OPD; validasi unique.
- Operator wajib OPD; admin/developer boleh Diskominfo.
- Admin create/edit OPD: nama, kode unique, jenis.
- Tidak bisa hapus diri sendiri, admin terakhir, atau OPD yang masih dipakai.
- Jangan menampilkan password.

# 8. REST API

## 8.1 Autentikasi
- Web: session guard + CSRF.
- API: `auth:sanctum` Bearer token; login publik; logout mencabut token aktif.
- Rate limit login dan API.
- Jangan mengembalikan password/token di mana pun selain token login.

## 8.2 Endpoint wajib
| Metode | Path | Auth | Fungsi |
|---|---|---|---|
| POST | `/api/login` | Publik | `username` atau `email` + `password`; token + profil |
| POST | `/api/logout` | Bearer | Cabut token aktif |
| GET | `/api/me` | Bearer | Profil user aktif + OPD |
| GET | `/api/permintaan` | Bearer | Daftar sesuai RBAC; `status`, `page`, `per_page` |
| GET | `/api/permintaan/{id}` | Bearer | Detail + riwayat + progress + metadata lampiran |

Validasi query:
- `status` opsional, harus salah satu dari 6 status.
- `page` integer ≥ 1.
- `per_page` integer 1–100; default 10.
- `GET /api/permintaan/{id}`: `404` jika tidak ada; `403` jika ada tetapi tidak berhak.

## 8.3 Format respons
Sukses:
```json
{
  "success": true,
  "message": "Data permintaan berhasil diambil",
  "data": [],
  "meta": { "page": 1, "per_page": 10, "total": 1 }
}
```
- List: `meta` pagination.
- Detail/single: `meta` boleh `null` atau dihilangkan; konsisten.
- Item list minimal: `id`, `nomor`, `judul`, `jenis`, `status`, `prioritas`, `perangkat_daerah` (nama), `target_tanggal` (`YYYY-MM-DD`), `updated_at` (ISO-8601 `+07:00`).
- Detail menambah: `deskripsi`, `pemohon`, `developer`, `riwayat_status`, `progres_pekerjaan`, `lampiran` (metadata, bukan isi file).

Galat:
```json
{
  "success": false,
  "message": "Data yang Anda minta tidak ditemukan",
  "errors": {}
}
```
- `401` token tidak ada/salah/kedaluwarsa; login gagal.
- `403` token sah tetapi tidak berhak.
- `404` data tidak ditemukan.
- `422` validasi/transisi tidak sah; `errors` wajib berisi rincian per field.
- `500` galat server; pesan generik, tanpa stack trace.
- Jangan membocorkan exception, SQL, path, password, atau token.

## 8.4 Postman
- Koleksi di `docs/postman_collection.json` dengan environment `base_url` dan `token`.
- Test script untuk status code, `success`, struktur data, dan kasus 403/404/422.
- README memuat daftar endpoint + contoh.

# 9. MOBILE FLUTTER

## 9.1 Layer
`models/` (User, Permintaan, RiwayatStatus, Progres, Lampiran), `services/` (ApiService, AuthService, ServerConfigService), `providers/` (AuthProvider, PermintaanProvider, ServerProvider), `screens/`, `widgets/`.

## 9.2 Layar
| Layar | Wajib |
|---|---|
| Login | Panggil `/api/login`; validasi; galat Indonesia; simpan token di `flutter_secure_storage`; tombol pengaturan server |
| Pengaturan server | Input base URL; validasi; simpan di `shared_preferences`; tombol uji koneksi |
| Daftar permintaan | Panggil `/api/permintaan`; badge status; loading; empty; error jaringan + retry; pull-to-refresh |
| Detail | Data + riwayat + progress; metadata lampiran opsional |
| Logout | Panggil `/api/logout`; hapus token lokal di `finally`; kembali ke login |

## 9.3 Ketentuan teknis
- Base URL default emulator: `http://10.0.2.2:8000/api`; perangkat fisik memakai IP LAN. Dokumentasikan di README.
- Normalisasi base URL: trim spasi/trailing slash; validasi `http/https`.
- Uji koneksi: panggil `/api/me`; respons `401` berarti server terjangkau, network error berarti tidak. Jangan menambah endpoint baru hanya untuk tes.
- Dio interceptor menambahkan Bearer token; `401` → hapus token, arahkan ke Login dengan pesan “Sesi berakhir”.
- Timeout wajar; pesan error jaringan Indonesia.
- Format tanggal `dd MMM yyyy HH:mm` dengan locale `id_ID` dan WIB.
- Android 10+; `minSdk 29`; **izinkan cleartext HTTP untuk server lokal** (manifest/network security config) dan jelaskan bahwa produksi harus HTTPS. Tanpa ini, login ke API lokal akan gagal.
- Build universal `flutter build apk --release`; salin ke `/release/app-release.apk`.
- `flutter analyze` dan minimal widget/unit test untuk parsing model + state login/list.

# 10. FITUR P1 PER PERAN

| Peran | Fitur P1 | Acceptance |
|---|---|---|
| Admin | Antrean verifikasi; beban developer saat assign; overdue; guard master data; timeline audit | Angka beban dihitung dari `disetujui`+`dikerjakan`; guard menolak hapus diri/admin terakhir/OPD terpakai |
| Developer | “Tugas saya”; progress note + persentase; deadline/overdue; catatan selesai | Hanya task sendiri; note tersimpan; selesai tanpa catatan ditolak 422 |
| Operator | Baca semua permintaan OPD; CRUD milik sendiri hanya `diajukan`; alasan penolakan terlihat; lampiran | OPD lain 403; edit/hapus di luar `diajukan` 403/422; soft delete |
| Bersama | Dashboard; timeline; filter; badge; empty/error/loading; 360 px | Semua halaman utama responsif; status jelas; tidak ada N+1 |
| Mobile | Uji koneksi; auto-logout 401; pull-to-refresh; cleartext lokal | APK terpasang di Android 10+; login ke API LAN berhasil |
| Ops/keamanan | Riwayat immutable; throttle; soft delete; test kritis; Docker; dokumen | Test RBAC/state machine/API lulus; fresh clone berjalan |

P2 tidak dikerjakan kecuali saya minta: notifikasi in-app, export CSV, ganti password mandiri, dashboard mobile pimpinan, OpenAPI, CI, websocket, offline cache, biometrik.

# 11. KEAMANAN

- **SQLi:** Eloquent/query builder/parameter binding; tidak ada raw query dengan input user.
- **XSS:** Blade `{{ }}`; escape output DataTables; hindari `{!! !!}` untuk data user.
- **CSRF:** semua form web + fetch POST memakai token; API stateless.
- **Auth:** hash bcrypt/argon2; session regenerate saat login; invalidate saat logout; throttle login.
- **IDOR:** route model binding + policy untuk permintaan, lampiran, user, OPD; jangan hanya cek ID di UI.
- **Upload:** ekstensi + MIME, maks 2 MB, private disk, nama acak, unduh via policy, `X-Content-Type-Options: nosniff`, `Content-Disposition: attachment`.
- **API:** token Sanctum; revoke saat logout; jangan log token/password; `$hidden` pada model.
- **Produksi:** `APP_DEBUG=false`; error page/JSON generik; log tanpa kredensial; `.env` tidak di-commit; `.env.example` tersedia.
- **Master data:** cegah hapus admin terakhir/diri sendiri/OPD terpakai; validasi unique.
- **Headers dasar:** `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`.
- **Data:** hanya data fiktif; jangan gunakan data pribadi/pemerintah asli.

# 12. SEEDER & DATA UJI

## 12.1 Akun wajib (exact)
| Peran | Username | Password | OPD |
|---|---|---|---|
| Admin Diskominfo | `admin` | `Admin#2026` | Diskominfo |
| Developer | `dev1` | `Dev#2026` | Diskominfo |
| Developer | `dev2` | `Dev#2026` | Diskominfo |
| Operator | `operator.dinas` | `Operator#2026` | Dinas Contoh A |
| Operator | `operator.kecamatan` | `Operator#2026` | Kecamatan Contoh B |

Akun tambahan untuk konsistensi seed (boleh, tidak mengganti akun wajib):
- `operator.diskominfo` / `Operator#2026` — Diskominfo
- `operator.badan` / `Operator#2026` — Badan Contoh C
- `operator.kecamatan2` / `Operator#2026` — Kecamatan Contoh D

Alasan: 15 permintaan tersebar di 5 OPD; `pemohon_id` harus operator OPD yang sama. Tanpa akun tambahan, data seed akan melanggar RBAC.

## 12.2 Perangkat daerah (5, fiktif)
1. Diskominfo — `DISKOMINFO` — dinas
2. Dinas Contoh A — `DINAS-A` — dinas
3. Badan Contoh C — `BADAN-C` — badan
4. Kecamatan Contoh B — `KEC-B` — kecamatan
5. Kecamatan Contoh D — `KEC-D` — kecamatan

## 12.3 15 permintaan
Distribusi status: `diajukan` 3, `diverifikasi` 2, `ditolak` 2, `disetujui` 2, `dikerjakan` 3, `selesai` 3.

Distribusi OPD: 3 permintaan per OPD.

Distribusi developer: dev1 4 tugas, dev2 4 tugas (pada status disetujui/dikerjakan/selesai).

Prioritas: dari 8 permintaan pasca-verifikasi, minimal ada `tinggi`, `sedang`, dan `rendah` (contoh 3/2/3); permintaan `diajukan`/`diverifikasi`/`ditolak` boleh `null`.

Wajib ada:
- 1 `ditolak` dengan alasan.
- 1 `selesai` dengan catatan penyelesaian.
- 1 `dikerjakan` dengan `target_tanggal` lampau (overdue).
- 1 `dikerjakan` dengan progress note + persentase.
- Riwayat status konsisten untuk setiap permintaan.
- Nomor `REQ-2026-0001` s/d `REQ-2026-0015`.

Gunakan tanggal tetap (mis. 1–9 Desember 2026) agar deterministik. `migrate:fresh --seed` harus menghasilkan data yang sama.

# 13. DELIVERABLE & DEFINITION OF DONE

## 13.1 Berkas wajib
- `/backend` — Laravel lengkap.
- `/mobile` — Flutter lengkap.
- `/release/app-release.apk` — universal, Android 10+.
- `README.md` — 8 poin DOCX.
- `docs/erd.png` + `docs/erd.md` (Mermaid) — ERD.
- `docs/postman_collection.json` — koleksi + environment.
- `docs/pernyataan-ai.md` — tabel penggunaan AI.
- `backend/.env.example`.
- `docs/screenshots/` — web + mobile.
- `docker-compose.yml` — MySQL + backend (Nginx/Apache).
- Tag `snapshot-10des`.

## 13.2 README minimum
1. Identitas + framework/versi.
2. Arsitektur singkat.
3. Instalasi dari nol + migration/seeder.
4. Cara set base URL mobile + pasang APK.
5. Akun uji.
6. Endpoint + contoh.
7. Fitur selesai/belum + alasan.
8. Library/template pihak ketiga.

## 13.3 DoD
- [ ] `php artisan migrate:fresh --seed` sukses; 5 OPD, 15 permintaan, akun wajib.
- [ ] `php artisan test` lulus untuk RBAC, state machine, API contract, upload, seeder.
- [ ] Web: login, dashboard, daftar, form, detail, master data, aksi status, fetch, 360 px.
- [ ] API: 5 endpoint, envelope, 401/403/404/422/500, meta, tanggal +07:00.
- [ ] Mobile: login, list, detail, logout, base URL, loading/empty/error/pull-to-refresh.
- [ ] APK terpasang di Android 10+ dan login ke API LAN.
- [ ] `flutter analyze` bersih; test minimal lulus.
- [ ] Fresh clone di folder bersih berjalan sesuai README.
- [ ] Tidak ada `.env`, password, token, vendor/node_modules, DOCX/PDF di repo.
- [ ] ERD, Postman, AI statement, screenshots, `.env.example` ada.
- [ ] Tag `snapshot-10des` dibuat.
- [ ] Semua kode dapat dijelaskan baris demi baris.

## 13.4 Perintah verifikasi
```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate:fresh --seed
php artisan test
php artisan serve
```
```bash
cd mobile
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
```bash
docker compose up -d --build
git tag snapshot-10des
```
Fresh clone test: clone ke folder baru, ikuti README, login, buka satu permintaan, buka API, pasang APK.

# 14. TAHAPAN EKSEKUSI

Kerjakan hanya tahap yang saya minta. Setiap akhir tahap: tunjukkan berkas yang disentuh, perintah verifikasi + hasil, perintah commit kecil, satu baris `pernyataan-ai.md`, lalu **berhenti** menunggu approval.

| Tahap | Fokus | Gate |
|---|---|---|
| 0 | Analisis, ERD, migration, model, seeder, `.gitignore`, skeleton docs | `migrate:fresh --seed` sukses; hitungan data benar |
| 1 | Auth web + API login/logout/me, policy, RBAC, master data | 401/403 benar; admin/operator/dev scope benar |
| 2 | CRUD permintaan, state machine, riwayat, progress, lampiran, soft delete | 422/403 benar; riwayat immutable; upload private |
| 3 | API list/detail, resource, exception JSON, Postman, test | Kontrak + meta + 403/404/422 lulus |
| 4 | Web dashboard, DataTables, form, detail, aksi, fetch, 360 px | Semua halaman + AJAX berfungsi |
| 5 | Mobile lengkap, base URL, cleartext, APK | APK login/list/detail/logout di Android 10+ |
| 6 | Hardening, test, README, ERD, Postman, screenshots, Docker, fresh clone, tag | DoD lengkap; tag dibuat |

Timebox: P0 dulu; P1 hanya setelah P0; jika sisa waktu < 6 jam, hentikan P1/P2 dan selesaikan dokumentasi, fresh clone, dan tag.

# 15. FORMAT OUTPUT SETIAP TAHAP

1. Ringkasan singkat apa yang dibuat.
2. Daftar berkas yang disentuh.
3. Perintah verifikasi yang dijalankan + hasil nyata (jangan mengarang).
4. Perintah commit kecil (Conventional Commits).
5. Satu baris untuk `docs/pernyataan-ai.md`.
6. Risiko/limitasi yang tersisa.
7. Berhenti; tunggu `TAHAP n+1`.

# 16. KONFIRMASI

Jika Anda memahami seluruh spesifikasi ini, balas **tepat satu baris**:

`SIAP EKSEKUSI TAHAP 1`

Jangan menulis kode, migration, file, atau perintah instalasi sebelum saya membalas `TAHAP 1`.

## AKHIR PROMPT
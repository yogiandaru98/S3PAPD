<?php

namespace Database\Seeders;

use App\Enums\JenisPermintaan;
use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Models\Permintaan;
use App\Models\PerangkatDaerah;
use App\Models\ProgresPekerjaan;
use App\Models\RiwayatStatus;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;

class PermintaanSeeder extends Seeder
{
    public function run(): void
    {
        $admin = User::where('username', 'admin')->firstOrFail();
        $dev1 = User::where('username', 'dev1')->firstOrFail();
        $dev2 = User::where('username', 'dev2')->firstOrFail();

        $operator = [
            'DISKOMINFO' => User::where('username', 'operator.diskominfo')->firstOrFail(),
            'DINAS-A' => User::where('username', 'operator.dinas')->firstOrFail(),
            'BADAN-C' => User::where('username', 'operator.badan')->firstOrFail(),
            'KEC-B' => User::where('username', 'operator.kecamatan')->firstOrFail(),
            'KEC-D' => User::where('username', 'operator.kecamatan2')->firstOrFail(),
        ];

        $data = [
            ['judul' => 'Portal layanan publik terpadu', 'jenis' => JenisPermintaan::AplikasiBaru, 'deskripsi' => 'Membangun portal satu pintu untuk layanan Diskominfo yang dapat diakses masyarakat.', 'target' => '2027-03-31', 'status' => StatusPermintaan::Diajukan, 'opd' => 'DISKOMINFO', 'prioritas' => null, 'dev' => null],
            ['judul' => 'Integrasi data kepegawaian', 'jenis' => JenisPermintaan::PengembanganFitur, 'deskripsi' => 'Menghubungkan aplikasi kepegawaian dengan dashboard internal Diskominfo.', 'target' => '2027-01-31', 'status' => StatusPermintaan::Disetujui, 'opd' => 'DISKOMINFO', 'prioritas' => Prioritas::Tinggi, 'dev' => $dev1],
            ['judul' => 'Perbaikan pencetakan laporan bulanan', 'jenis' => JenisPermintaan::PerbaikanBug, 'deskripsi' => 'Format laporan bulanan tidak sesuai template dan gagal dicetak pada halaman terakhir.', 'target' => '2026-12-20', 'status' => StatusPermintaan::Selesai, 'opd' => 'DISKOMINFO', 'prioritas' => Prioritas::Sedang, 'dev' => $dev1],
            ['judul' => 'Aplikasi arsip surat dinas', 'jenis' => JenisPermintaan::AplikasiBaru, 'deskripsi' => 'Digitalisasi arsip surat masuk dan keluar pada Dinas Contoh A.', 'target' => '2027-04-30', 'status' => StatusPermintaan::Diajukan, 'opd' => 'DINAS-A', 'prioritas' => null, 'dev' => null],
            ['judul' => 'Perbaikan sinkronisasi data layanan', 'jenis' => JenisPermintaan::PerbaikanBug, 'deskripsi' => 'Data layanan tidak sinkron antara aplikasi front office dan basis data pusat.', 'target' => '2026-11-20', 'status' => StatusPermintaan::Dikerjakan, 'opd' => 'DINAS-A', 'prioritas' => Prioritas::Tinggi, 'dev' => $dev2],
            ['judul' => 'Aplikasi absensi berbasis wajah', 'jenis' => JenisPermintaan::AplikasiBaru, 'deskripsi' => 'Permintaan aplikasi absensi dengan pengenalan wajah untuk seluruh pegawai dinas.', 'target' => '2027-06-30', 'status' => StatusPermintaan::Ditolak, 'opd' => 'DINAS-A', 'prioritas' => null, 'dev' => null],
            ['judul' => 'Dashboard monitoring aset', 'jenis' => JenisPermintaan::AplikasiBaru, 'deskripsi' => 'Dashboard ringkas untuk memantau aset badan pada satu layar.', 'target' => '2027-02-28', 'status' => StatusPermintaan::Diajukan, 'opd' => 'BADAN-C', 'prioritas' => null, 'dev' => null],
            ['judul' => 'Modul tanda tangan elektronik', 'jenis' => JenisPermintaan::PengembanganFitur, 'deskripsi' => 'Menambahkan tanda tangan elektronik pada dokumen perencanaan badan.', 'target' => '2027-05-31', 'status' => StatusPermintaan::Diverifikasi, 'opd' => 'BADAN-C', 'prioritas' => null, 'dev' => null],
            ['judul' => 'Perbaikan alur persetujuan anggaran', 'jenis' => JenisPermintaan::PerbaikanBug, 'deskripsi' => 'Alur persetujuan berhenti pada approver kedua dan tidak melanjutkan ke bendahara.', 'target' => '2027-01-15', 'status' => StatusPermintaan::Dikerjakan, 'opd' => 'BADAN-C', 'prioritas' => Prioritas::Rendah, 'dev' => $dev1],
            ['judul' => 'Sistem antrean layanan kecamatan', 'jenis' => JenisPermintaan::AplikasiBaru, 'deskripsi' => 'Aplikasi antrean untuk layanan administrasi kependudukan di kecamatan.', 'target' => '2027-03-15', 'status' => StatusPermintaan::Diverifikasi, 'opd' => 'KEC-B', 'prioritas' => null, 'dev' => null],
            ['judul' => 'Formulir pengaduan daring', 'jenis' => JenisPermintaan::PengembanganFitur, 'deskripsi' => 'Menambahkan formulir pengaduan masyarakat pada situs kecamatan.', 'target' => '2027-02-10', 'status' => StatusPermintaan::Disetujui, 'opd' => 'KEC-B', 'prioritas' => Prioritas::Rendah, 'dev' => $dev2],
            ['judul' => 'Perbaikan validasi NIK', 'jenis' => JenisPermintaan::PerbaikanBug, 'deskripsi' => 'Validasi NIK menerima angka kurang dari 16 digit pada layanan kependudukan.', 'target' => '2026-12-15', 'status' => StatusPermintaan::Selesai, 'opd' => 'KEC-B', 'prioritas' => Prioritas::Tinggi, 'dev' => $dev2],
            ['judul' => 'Aplikasi pelaporan keuangan desa', 'jenis' => JenisPermintaan::AplikasiBaru, 'deskripsi' => 'Permintaan aplikasi pelaporan keuangan desa yang terhubung langsung ke sistem pusat.', 'target' => '2027-07-31', 'status' => StatusPermintaan::Ditolak, 'opd' => 'KEC-D', 'prioritas' => null, 'dev' => null],
            ['judul' => 'Integrasi peta layanan', 'jenis' => JenisPermintaan::PengembanganFitur, 'deskripsi' => 'Menampilkan sebaran layanan kecamatan pada peta interaktif.', 'target' => '2027-04-15', 'status' => StatusPermintaan::Dikerjakan, 'opd' => 'KEC-D', 'prioritas' => Prioritas::Sedang, 'dev' => $dev2],
            ['judul' => 'Perbaikan tampilan mobile layanan', 'jenis' => JenisPermintaan::PerbaikanBug, 'deskripsi' => 'Tampilan layanan terpotong pada layar ponsel berukuran kecil.', 'target' => '2026-12-25', 'status' => StatusPermintaan::Selesai, 'opd' => 'KEC-D', 'prioritas' => Prioritas::Rendah, 'dev' => $dev1],
        ];

        $mulai = Carbon::parse('2026-12-01 08:00:00');

        foreach ($data as $index => $row) {
            $opd = PerangkatDaerah::where('kode', $row['opd'])->firstOrFail();
            $pemohon = $operator[$row['opd']];
            $dibuat = $mulai->copy()->addDays($index % 7)->addHours($index);

            $permintaan = Permintaan::updateOrCreate(
                ['nomor' => sprintf('REQ-2026-%04d', $index + 1)],
                [
                    'judul' => $row['judul'],
                    'jenis' => $row['jenis'],
                    'deskripsi' => $row['deskripsi'],
                    'target_tanggal' => $row['target'],
                    'prioritas' => $row['prioritas'],
                    'status' => $row['status'],
                    'perangkat_daerah_id' => $opd->id,
                    'pemohon_id' => $pemohon->id,
                    'developer_id' => $row['dev']?->id,
                ],
            );

            $permintaan->riwayatStatus()->delete();
            $permintaan->progresPekerjaan()->delete();

            $waktu = $dibuat->copy();
            $riwayat = [
                [null, StatusPermintaan::Diajukan, $pemohon->id, 'Permintaan diajukan oleh operator.', $waktu->copy()],
            ];

            $status = $row['status'];
            $perluVerifikasi = in_array($status, [StatusPermintaan::Diverifikasi, StatusPermintaan::Disetujui, StatusPermintaan::Dikerjakan, StatusPermintaan::Selesai, StatusPermintaan::Ditolak], true);

            if ($perluVerifikasi) {
                $waktu->addHours(4);

                if ($status === StatusPermintaan::Ditolak) {
                    $riwayat[] = [StatusPermintaan::Diajukan, StatusPermintaan::Ditolak, $admin->id, 'Permintaan belum sesuai prioritas dan anggaran tahun berjalan.', $waktu->copy()];
                } else {
                    $riwayat[] = [StatusPermintaan::Diajukan, StatusPermintaan::Diverifikasi, $admin->id, 'Dokumen dan kebutuhan telah diverifikasi.', $waktu->copy()];
                }
            }

            if (in_array($status, [StatusPermintaan::Disetujui, StatusPermintaan::Dikerjakan, StatusPermintaan::Selesai], true)) {
                $waktu->addHours(6);
                $riwayat[] = [StatusPermintaan::Diverifikasi, StatusPermintaan::Disetujui, $admin->id, 'Prioritas '.$row['prioritas']->label().' ditetapkan dan developer ditugaskan.', $waktu->copy()];
            }

            if (in_array($status, [StatusPermintaan::Dikerjakan, StatusPermintaan::Selesai], true)) {
                $waktu->addHours(8);
                $riwayat[] = [StatusPermintaan::Disetujui, StatusPermintaan::Dikerjakan, $row['dev']->id, 'Pekerjaan dimulai.', $waktu->copy()];
            }

            if ($status === StatusPermintaan::Selesai) {
                $waktu->addHours(24);
                $riwayat[] = [StatusPermintaan::Dikerjakan, StatusPermintaan::Selesai, $row['dev']->id, 'Pekerjaan selesai dan telah diserahkan ke perangkat daerah.', $waktu->copy()];
            }

            foreach ($riwayat as [$dari, $ke, $userId, $catatan, $waktuRiwayat]) {
                RiwayatStatus::create([
                    'permintaan_id' => $permintaan->id,
                    'status_dari' => $dari,
                    'status_ke' => $ke,
                    'user_id' => $userId,
                    'catatan' => $catatan,
                    'waktu' => $waktuRiwayat,
                ]);
            }

            if ($status === StatusPermintaan::Dikerjakan && $index === 8) {
                ProgresPekerjaan::create([
                    'permintaan_id' => $permintaan->id,
                    'user_id' => $row['dev']->id,
                    'catatan' => 'Alur persetujuan sudah diperbaiki, sedang diuji dengan data contoh.',
                    'persentase' => 40,
                    'created_at' => $waktu->copy()->addHours(2),
                ]);
            }

            $permintaan->timestamps = false;
            $permintaan->forceFill([
                'created_at' => $dibuat,
                'updated_at' => $waktu,
            ])->saveQuietly();
        }
    }
}

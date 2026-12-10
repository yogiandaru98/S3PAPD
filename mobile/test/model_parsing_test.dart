import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/models/models.dart';
import 'package:mobile/services/services.dart';
import 'package:mobile/widgets/format.dart';

void main() {
  group('User.fromJson', () {
    test('memetakan profil lengkap dari /me', () {
      final user = User.fromJson({
        'id': 1,
        'nama': 'Admin Diskominfo',
        'username': 'admin',
        'email': 'admin@diskominfo.test',
        'peran': 'admin',
        'peran_label': 'Admin Diskominfo',
        'perangkat_daerah': {
          'id': 1,
          'nama': 'Dinas Komunikasi dan Informatika'
        },
      });
      expect(user.id, 1);
      expect(user.nama, 'Admin Diskominfo');
      expect(user.peran, 'admin');
      expect(user.peranLabel, 'Admin Diskominfo');
      expect(user.opdNama, 'Dinas Komunikasi dan Informatika');
    });

    test('menangani perangkat_daerah null', () {
      final user = User.fromJson({
        'id': 3,
        'nama': 'Dev Satu',
        'username': 'dev1',
        'email': 'dev1@diskominfo.test',
        'peran': 'developer',
      });
      expect(user.opdNama, isNull);
      // peran_label hilang -> fallback ke peran
      expect(user.peranLabel, 'developer');
    });
  });

  group('LoginResponse.fromJson', () {
    test('memetakan token + user dari /login', () {
      final res = LoginResponse.fromJson({
        'token': '7|abc',
        'token_type': 'Bearer',
        'user': {
          'id': 1,
          'nama': 'Admin',
          'username': 'admin',
          'email': 'a@b.test',
          'peran': 'admin',
          'peran_label': 'Admin',
          'perangkat_daerah': {'id': 1, 'nama': 'Diskominfo'},
        },
      });
      expect(res.token, '7|abc');
      expect(res.user.username, 'admin');
    });
  });

  group('Permintaan.fromJson', () {
    test('memetakan item daftar + meta envelope', () {
      final item = Permintaan.fromJson({
        'id': 14,
        'nomor': 'REQ-2026-0014',
        'judul': 'Integrasi peta layanan',
        'jenis': 'pengembangan_fitur',
        'jenis_label': 'Pengembangan Fitur',
        'status': 'dikerjakan',
        'status_label': 'Dikerjakan',
        'prioritas': 'sedang',
        'perangkat_daerah': 'Kecamatan Contoh D',
        'target_tanggal': '2027-04-15',
        'updated_at': '2026-12-08T15:00:00+07:00',
      });
      expect(item.nomor, 'REQ-2026-0014');
      expect(item.status, 'dikerjakan');
      expect(item.statusLabel, 'Dikerjakan');
      expect(item.prioritas, 'sedang');
      expect(item.opd, 'Kecamatan Contoh D');
      expect(item.overdue, isFalse); // target di masa depan
    });

    test('prioritas null dan overdue terdeteksi', () {
      final item = Permintaan.fromJson({
        'id': 5,
        'nomor': 'REQ-2026-0005',
        'judul': 'Perbaikan sinkronisasi',
        'jenis': 'perbaikan_bug',
        'status': 'dikerjakan',
        'prioritas': null,
        'perangkat_daerah': 'Dinas Contoh A',
        'target_tanggal': '2020-01-01',
        'updated_at': '2026-12-06T06:00:00+07:00',
      });
      expect(item.prioritas, isNull);
      expect(item.overdue, isTrue); // target lampau & belum selesai
    });

    test('selesai tidak dihitung overdue walau target lampau', () {
      final item = Permintaan.fromJson({
        'id': 3,
        'nomor': 'REQ-2026-0003',
        'judul': 'X',
        'jenis': 'aplikasi_baru',
        'status': 'selesai',
        'target_tanggal': '2020-01-01',
      });
      expect(item.overdue, isFalse);
    });

    test('target hari ini belum dihitung overdue', () {
      final now = DateTime.now();
      final tanggal = '${now.year.toString().padLeft(4, '0')}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';

      final item = Permintaan.fromJson({
        'id': 6,
        'nomor': 'REQ-2026-0006',
        'judul': 'Target hari ini',
        'jenis': 'perbaikan_bug',
        'status': 'dikerjakan',
        'target_tanggal': tanggal,
      });

      expect(item.overdue, isFalse);
    });
  });

  group('PermintaanDetail.fromJson', () {
    test('memetakan riwayat, progres, dan lampiran', () {
      final detail = PermintaanDetail.fromJson({
        'id': 9,
        'nomor': 'REQ-2026-0009',
        'judul': 'Perbaikan alur persetujuan',
        'jenis': 'perbaikan_bug',
        'jenis_label': 'Perbaikan Bug',
        'deskripsi': 'Alur persetujuan bermasalah.',
        'status': 'dikerjakan',
        'status_label': 'Dikerjakan',
        'prioritas': 'tinggi',
        'perangkat_daerah': 'Dinas Contoh A',
        'pemohon': 'Operator Dinas A',
        'developer': 'Developer Satu',
        'target_tanggal': '2027-01-15',
        'updated_at': '2026-12-03T12:00:00+07:00',
        'riwayat_status': [
          {
            'id': 1,
            'status_dari': null,
            'status_ke': 'diajukan',
            'status_ke_label': 'Diajukan',
            'user': 'Operator Dinas A',
            'catatan': 'Permintaan diajukan.',
            'waktu': '2026-12-01T08:00:00+07:00',
          },
          {
            'id': 2,
            'status_dari': 'diajukan',
            'status_ke': 'diverifikasi',
            'status_ke_label': 'Diverifikasi',
            'user': 'Admin',
            'catatan': 'Diverifikasi.',
            'waktu': '2026-12-02T08:00:00+07:00',
          },
        ],
        'progres_pekerjaan': [
          {
            'id': 1,
            'catatan': 'Alur sudah diperbaiki.',
            'persentase': 40,
            'user': 'Developer Satu',
            'created_at': '2026-12-03T12:00:00+07:00',
          },
        ],
        'lampiran': [
          {
            'id': 1,
            'nama_file': 'dokumen.pdf',
            'ukuran': 2048,
            'tipe': 'application/pdf',
          },
        ],
      });
      expect(detail.deskripsi, 'Alur persetujuan bermasalah.');
      expect(detail.riwayat.length, 2);
      expect(detail.riwayat.first.statusDari, isNull);
      expect(detail.riwayat.last.statusKe, 'diverifikasi');
      expect(detail.progres.single.persentase, 40);
      expect(detail.lampiran.single.ukuranLabel, '2.0 KB');
      expect(detail.permintaan.statusLabel, 'Dikerjakan');
    });

    test('list kosong dan field null tidak melempar', () {
      final detail = PermintaanDetail.fromJson({
        'id': 1,
        'nomor': 'REQ-2026-0001',
        'judul': 'Portal',
        'jenis': 'aplikasi_baru',
        'status': 'diajukan',
        'riwayat_status': [],
        'progres_pekerjaan': [],
        'lampiran': [],
      });
      expect(detail.riwayat, isEmpty);
      expect(detail.progres, isEmpty);
      expect(detail.lampiran, isEmpty);
      expect(detail.deskripsi, isNull);
      expect(detail.developer, isNull);
      expect(detail.aksi.adaAksi, isFalse);
    });

    test('aksi developer dipetakan dari server', () {
      final detail = PermintaanDetail.fromJson({
        'id': 1,
        'nomor': 'REQ-2026-0001',
        'judul': 'Portal',
        'jenis': 'aplikasi_baru',
        'status': 'dikerjakan',
        'aksi': {
          'kerjakan': false,
          'tambah_progres': true,
          'selesai': true,
        },
      });
      expect(detail.aksi.kerjakan, isFalse);
      expect(detail.aksi.tambahProgres, isTrue);
      expect(detail.aksi.selesai, isTrue);
      expect(detail.aksi.adaAksi, isTrue);
    });
  });

  group('PermintaanListResult', () {
    test('meta pagination dipetakan', () {
      const result = PermintaanListResult(
        items: [],
        meta: {'page': 1, 'per_page': 10, 'total': 15},
      );
      expect(result.total, 15);
      expect(result.page, 1);
      expect(result.perPage, 10);
      expect(result.items, isEmpty);
    });
  });

  group('ApiException', () {
    test('defaultMessage per kode status', () {
      expect(
          ApiException.defaultMessage(401).contains('Sesi berakhir'), isTrue);
      expect(ApiException.defaultMessage(403).contains('tidak berhak'), isTrue);
      expect(
          ApiException.defaultMessage(404).contains('tidak ditemukan'), isTrue);
    });

    test('fromResponse memakai message server bila ada', () {
      final e =
          ApiException.fromResponse(422, {'message': 'Data tidak valid.'});
      expect(e.message, 'Data tidak valid.');
      expect(e.unauthorized, isFalse);
    });

    test('fromResponse menyimpan galat per field', () {
      final e = ApiException.fromResponse(422, {
        'message': 'Data yang dikirim tidak valid.',
        'errors': {
          'judul': ['Judul wajib diisi.'],
          'target_tanggal': ['Tanggal tidak valid.'],
        },
      });

      expect(e.errorFor('judul'), 'Judul wajib diisi.');
      expect(e.errorFor('target_tanggal'), 'Tanggal tidak valid.');
      expect(e.errorFor('lain'), isNull);
    });

    test('unauthorized benar untuk 401', () {
      expect(ApiException.fromResponse(401, null).unauthorized, isTrue);
    });
  });

  group('Ringkasan.fromJson', () {
    test('memetakan agregat status, OPD, prioritas, dan developer', () {
      final ringkasan = Ringkasan.fromJson({
        'ringkasan': {'diajukan': 4, 'selesai': 1},
        'label_status': {'diajukan': 'Diajukan', 'selesai': 'Selesai'},
        'total': 5,
        'terlambat': 2,
        'terbaru': [
          {
            'id': 1,
            'nomor': 'REQ-2026-0001',
            'judul': 'Portal',
            'jenis': 'aplikasi_baru',
            'status': 'diajukan',
          },
        ],
        'per_prioritas': {'tinggi': 3},
        'per_opd': [
          {'id': 2, 'nama': 'Dinas B', 'jumlah': 3},
        ],
        'beban_developer': [
          {'id': 9, 'nama': 'Developer Sembilan', 'tugas_aktif': 2},
        ],
      });

      expect(ringkasan.total, 5);
      expect(ringkasan.terlambat, 2);
      expect(ringkasan.jumlah('diajukan'), 4);
      expect(ringkasan.labelStatus['selesai'], 'Selesai');
      expect(ringkasan.terbaru.single.nomor, 'REQ-2026-0001');
      expect(ringkasan.perPrioritas['tinggi'], 3);
      expect(ringkasan.perOpd.single.nama, 'Dinas B');
      expect(ringkasan.bebanDeveloper.single.tugasAktif, 2);
    });
  });

  group('PilihanData.fromJson', () {
    test('memetakan enum dan master admin', () {
      final pilihan = PilihanData.fromJson({
        'jenis': [
          {'value': 'aplikasi_baru', 'label': 'Aplikasi Baru'}
        ],
        'prioritas': [
          {'value': 'tinggi', 'label': 'Tinggi'}
        ],
        'status': [],
        'jenis_perangkat_daerah': [
          {'value': 'dinas', 'label': 'Dinas'}
        ],
        'peran': [
          {'value': 'admin', 'label': 'Admin Diskominfo'}
        ],
        'perangkat_daerah': [
          {
            'id': 1,
            'nama': 'Dinas A',
            'kode': 'A',
            'jenis': 'dinas',
            'jenis_label': 'Dinas',
            'jumlah_pengguna': 2,
            'jumlah_permintaan': 4,
          }
        ],
        'developer': [
          {'id': 9, 'nama': 'Developer Sembilan', 'tugas_aktif': 1}
        ],
      });

      expect(pilihan.labelJenis('aplikasi_baru'), 'Aplikasi Baru');
      expect(pilihan.labelPrioritas('tinggi'), 'Tinggi');
      expect(pilihan.perangkatDaerah.single.jumlahPermintaan, 4);
      expect(pilihan.developer.single.nama, 'Developer Sembilan');
      expect(pilihan.labelPeran('admin'), 'Admin Diskominfo');
    });
  });

  group('ServerConfigService', () {
    test('normalize membuang spasi dan trailing slash', () {
      expect(
        ServerConfigService.normalize('  http://10.0.2.2:8000/api/  '),
        'http://10.0.2.2:8000/api',
      );
      expect(
        ServerConfigService.normalize('https://api.test/v1//'),
        'https://api.test/v1',
      );
    });

    test('isValidUrl menerima http/https dan menolak skema lain', () {
      expect(
          ServerConfigService.isValidUrl('http://10.0.2.2:8000/api'), isTrue);
      expect(ServerConfigService.isValidUrl('https://api.example.com'), isTrue);
      expect(ServerConfigService.isValidUrl('ftp://example.com'), isFalse);
      expect(ServerConfigService.isValidUrl('10.0.2.2:8000'), isFalse);
      expect(ServerConfigService.isValidUrl(''), isFalse);
    });
  });

  group('format tanggal', () {
    test('formatTanggalWib: dd MMM yyyy HH:mm WIB', () {
      expect(
        formatTanggalWib('2026-12-08T15:00:00+07:00'),
        '08 Des 2026 15:00 WIB',
      );
    });

    test('formatTanggal: dd MMM yyyy', () {
      expect(formatTanggal('2027-03-31'), '31 Mar 2027');
    });

    test('input null/kosong menghasilkan tanda strip', () {
      expect(formatTanggalWib(null), '-');
      expect(formatTanggalWib('bukan-tanggal'), '-');
      expect(formatTanggal(''), '-');
    });
  });

  group('networkErrorMessage', () {
    test('pesan Indonesia untuk tiap tipe galat', () {
      expect(
        ApiService.networkErrorMessage(DioExceptionType.connectionTimeout)
            .contains('batas waktu'),
        isTrue,
      );
      expect(
        ApiService.networkErrorMessage(DioExceptionType.connectionError)
            .contains('Tidak dapat terhubung'),
        isTrue,
      );
    });
  });
}

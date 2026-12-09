import 'package:dio/dio.dart';

import '../services/services.dart';

/// Pengguna yang terautentikasi (dari /api/login dan /api/me).
class User {
  const User({
    required this.id,
    required this.nama,
    required this.username,
    required this.email,
    required this.peran,
    required this.peranLabel,
    required this.opdNama,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    final opd = json['perangkat_daerah'];
    return User(
      id: json['id'] as int,
      nama: json['nama'] as String,
      username: json['username'] as String,
      email: json['email'] as String,
      peran: json['peran'] as String,
      peranLabel: json['peran_label'] as String? ?? json['peran'] as String,
      opdNama: opd is Map<String, dynamic> ? opd['nama'] as String? : null,
    );
  }

  final int id;
  final String nama;
  final String username;
  final String email;
  final String peran;
  final String peranLabel;
  final String? opdNama;
}

/// Respons login: token + profil pengguna.
class LoginResponse {
  const LoginResponse({required this.token, required this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] as String,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  final String token;
  final User user;
}

/// Item daftar permintaan (GET /api/permintaan).
class Permintaan {
  const Permintaan({
    required this.id,
    required this.nomor,
    required this.judul,
    required this.jenis,
    required this.jenisLabel,
    required this.status,
    required this.statusLabel,
    required this.prioritas,
    required this.opd,
    required this.targetTanggal,
    required this.updatedAt,
  });

  factory Permintaan.fromJson(Map<String, dynamic> json) {
    return Permintaan(
      id: json['id'] as int,
      nomor: json['nomor'] as String,
      judul: json['judul'] as String,
      jenis: json['jenis'] as String,
      jenisLabel: json['jenis_label'] as String? ?? json['jenis'] as String,
      status: json['status'] as String,
      statusLabel: json['status_label'] as String? ?? json['status'] as String,
      prioritas: json['prioritas'] as String?,
      opd: json['perangkat_daerah'] as String? ?? '-',
      targetTanggal: json['target_tanggal'] as String?,
      updatedAt: json['updated_at'] as String?,
    );
  }

  final int id;
  final String nomor;
  final String judul;
  final String jenis;
  final String jenisLabel;
  final String status;
  final String statusLabel;
  final String? prioritas;
  final String opd;
  final String? targetTanggal;
  final String? updatedAt;

  bool get overdue {
    if (targetTanggal == null) return false;
    if (status == 'selesai' || status == 'ditolak') return false;
    final target = DateTime.tryParse(targetTanggal!);
    if (target == null) return false;
    final now = DateTime.now();
    final due = DateTime(target.year, target.month, target.day);
    final today = DateTime(now.year, now.month, now.day);
    return due.isBefore(today);
  }
}

/// Metadata permintaan lengkap (GET /api/permintaan/{id}).
class PermintaanDetail {
  const PermintaanDetail({
    required this.permintaan,
    required this.deskripsi,
    required this.pemohon,
    required this.developer,
    required this.riwayat,
    required this.progres,
    required this.lampiran,
    this.aksi = const AksiPermintaan.none(),
  });

  factory PermintaanDetail.fromJson(Map<String, dynamic> json) {
    final riwayat = (json['riwayat_status'] as List<dynamic>? ?? [])
        .map((e) => RiwayatStatus.fromJson(e as Map<String, dynamic>))
        .toList();
    final progres = (json['progres_pekerjaan'] as List<dynamic>? ?? [])
        .map((e) => Progres.fromJson(e as Map<String, dynamic>))
        .toList();
    final lampiran = (json['lampiran'] as List<dynamic>? ?? [])
        .map((e) => Lampiran.fromJson(e as Map<String, dynamic>))
        .toList();
    return PermintaanDetail(
      permintaan: Permintaan.fromJson(json),
      deskripsi: json['deskripsi'] as String?,
      pemohon: json['pemohon'] as String?,
      developer: json['developer'] as String?,
      riwayat: riwayat,
      progres: progres,
      lampiran: lampiran,
      aksi: AksiPermintaan.fromJson(
        json['aksi'] is Map<String, dynamic>
            ? json['aksi'] as Map<String, dynamic>
            : const {},
      ),
    );
  }

  final Permintaan permintaan;
  final String? deskripsi;
  final String? pemohon;
  final String? developer;
  final List<RiwayatStatus> riwayat;
  final List<Progres> progres;
  final List<Lampiran> lampiran;
  final AksiPermintaan aksi;
}

/// Izin aksi yang dihitung server untuk pengguna yang sedang login.
class AksiPermintaan {
  const AksiPermintaan({
    this.kerjakan = false,
    this.tambahProgres = false,
    this.selesai = false,
  });

  const AksiPermintaan.none() : this();

  factory AksiPermintaan.fromJson(Map<String, dynamic> json) {
    return AksiPermintaan(
      kerjakan: json['kerjakan'] == true,
      tambahProgres: json['tambah_progres'] == true,
      selesai: json['selesai'] == true,
    );
  }

  final bool kerjakan;
  final bool tambahProgres;
  final bool selesai;

  bool get adaAksi => kerjakan || tambahProgres || selesai;
}

/// Satu baris riwayat status (immutable di server).
class RiwayatStatus {
  const RiwayatStatus({
    required this.id,
    required this.statusDari,
    required this.statusKe,
    required this.statusKeLabel,
    required this.user,
    required this.catatan,
    required this.waktu,
  });

  factory RiwayatStatus.fromJson(Map<String, dynamic> json) {
    return RiwayatStatus(
      id: json['id'] as int,
      statusDari: json['status_dari'] as String?,
      statusKe: json['status_ke'] as String,
      statusKeLabel:
          json['status_ke_label'] as String? ?? json['status_ke'] as String,
      user: json['user'] as String? ?? '-',
      catatan: json['catatan'] as String?,
      waktu: json['waktu'] as String?,
    );
  }

  final int id;
  final String? statusDari;
  final String statusKe;
  final String statusKeLabel;
  final String user;
  final String? catatan;
  final String? waktu;
}

/// Catatan progres pekerjaan dari developer.
class Progres {
  const Progres({
    required this.id,
    required this.catatan,
    required this.persentase,
    required this.user,
    required this.createdAt,
  });

  factory Progres.fromJson(Map<String, dynamic> json) {
    return Progres(
      id: json['id'] as int,
      catatan: json['catatan'] as String? ?? '',
      persentase: json['persentase'] as int?,
      user: json['user'] as String? ?? '-',
      createdAt: json['created_at'] as String?,
    );
  }

  final int id;
  final String catatan;
  final int? persentase;
  final String user;
  final String? createdAt;
}

/// Metadata lampiran (bukan isi file).
class Lampiran {
  const Lampiran({
    required this.id,
    required this.namaFile,
    required this.ukuran,
    required this.tipe,
  });

  factory Lampiran.fromJson(Map<String, dynamic> json) {
    return Lampiran(
      id: json['id'] as int,
      namaFile: json['nama_file'] as String? ?? '-',
      ukuran: json['ukuran'] as int? ?? 0,
      tipe: json['tipe'] as String? ?? '-',
    );
  }

  final int id;
  final String namaFile;
  final int ukuran;
  final String tipe;

  String get ukuranLabel {
    const kb = 1024;
    if (ukuran >= kb) return '${(ukuran / kb).toStringAsFixed(1)} KB';
    return '$ukuran B';
  }
}

/// Envelope standar API: {success, message, data, meta}.
class ApiEnvelope<T> {
  const ApiEnvelope({
    required this.success,
    required this.message,
    required this.data,
    required this.meta,
  });

  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? meta;
}

/// Galat API dengan pesan Indonesia yang siap tampil.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  factory ApiException.fromDio(DioExceptionType type) {
    return ApiException(ApiService.networkErrorMessage(type));
  }

  factory ApiException.fromResponse(
      int? statusCode, Map<String, dynamic>? body) {
    final message = body?['message'] as String? ?? defaultMessage(statusCode);
    return ApiException(message, statusCode: statusCode);
  }

  static String defaultMessage(int? statusCode) {
    switch (statusCode) {
      case 401:
        return 'Sesi berakhir. Silakan login kembali.';
      case 403:
        return 'Anda tidak berhak mengakses data ini.';
      case 404:
        return 'Data yang Anda minta tidak ditemukan.';
      case 422:
        return 'Data yang dikirim tidak valid.';
      case 500:
        return 'Terjadi galat pada server. Coba beberapa saat lagi.';
      default:
        return 'Terjadi galat tak terduga. Coba beberapa saat lagi.';
    }
  }

  final String message;
  final int? statusCode;

  bool get unauthorized => statusCode == 401;

  @override
  String toString() => message;
}

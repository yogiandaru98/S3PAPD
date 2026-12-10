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
    this.opdId,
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
      opdId: opd is Map<String, dynamic> ? opd['id'] as int? : null,
    );
  }

  final int id;
  final String nama;
  final String username;
  final String email;
  final String peran;
  final String peranLabel;
  final String? opdNama;
  final int? opdId;

  bool get isAdmin => peran == 'admin';
  bool get isDeveloper => peran == 'developer';
  bool get isOperator => peran == 'operator';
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
    this.prioritasLabel,
    this.developer,
    this.terlambatServer,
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
      prioritasLabel: json['prioritas_label'] as String?,
      developer: json['developer'] as String?,
      terlambatServer: json['terlambat'] as bool?,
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
  final String? prioritasLabel;
  final String? developer;
  final bool? terlambatServer;

  bool get overdue {
    if (terlambatServer != null) return terlambatServer!;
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
    this.pilihanPenugasan = const [],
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
    final pilihan = (json['pilihan_penugasan'] as List<dynamic>? ?? [])
        .map((e) => DeveloperPilihan.fromJson(e as Map<String, dynamic>))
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
      pilihanPenugasan: pilihan,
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
  final List<DeveloperPilihan> pilihanPenugasan;
}

/// Developer yang dapat ditugaskan beserta beban aktifnya.
class DeveloperPilihan {
  const DeveloperPilihan({
    required this.id,
    required this.nama,
    required this.tugasAktif,
  });

  factory DeveloperPilihan.fromJson(Map<String, dynamic> json) {
    return DeveloperPilihan(
      id: json['id'] as int,
      nama: json['nama'] as String? ?? '-',
      tugasAktif: (json['tugas_aktif'] as num?)?.toInt() ?? 0,
    );
  }

  final int id;
  final String nama;
  final int tugasAktif;
}

/// Izin aksi yang dihitung server untuk pengguna yang sedang login.
class AksiPermintaan {
  const AksiPermintaan({
    this.ubah = false,
    this.hapus = false,
    this.verifikasi = false,
    this.tolak = false,
    this.setujui = false,
    this.kerjakan = false,
    this.tambahProgres = false,
    this.selesai = false,
  });

  const AksiPermintaan.none() : this();

  factory AksiPermintaan.fromJson(Map<String, dynamic> json) {
    return AksiPermintaan(
      ubah: json['ubah'] == true,
      hapus: json['hapus'] == true,
      verifikasi: json['verifikasi'] == true,
      tolak: json['tolak'] == true,
      setujui: json['setujui'] == true,
      kerjakan: json['kerjakan'] == true,
      tambahProgres: json['tambah_progres'] == true,
      selesai: json['selesai'] == true,
    );
  }

  final bool ubah;
  final bool hapus;
  final bool verifikasi;
  final bool tolak;
  final bool setujui;
  final bool kerjakan;
  final bool tambahProgres;
  final bool selesai;

  bool get adaAksi =>
      ubah ||
      hapus ||
      verifikasi ||
      tolak ||
      setujui ||
      kerjakan ||
      tambahProgres ||
      selesai;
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

/// Satu pilihan enum dari server (jenis, prioritas, peran, status).
class Opsi {
  const Opsi({required this.value, required this.label});

  factory Opsi.fromJson(Map<String, dynamic> json) {
    return Opsi(
      value: json['value'] as String,
      label: json['label'] as String? ?? json['value'] as String,
    );
  }

  final String value;
  final String label;
}

/// Master perangkat daerah beserta jumlah relasi.
class PerangkatDaerahItem {
  const PerangkatDaerahItem({
    required this.id,
    required this.nama,
    required this.kode,
    required this.jenis,
    required this.jenisLabel,
    this.jumlahPengguna = 0,
    this.jumlahPermintaan = 0,
  });

  factory PerangkatDaerahItem.fromJson(Map<String, dynamic> json) {
    return PerangkatDaerahItem(
      id: json['id'] as int,
      nama: json['nama'] as String,
      kode: json['kode'] as String,
      jenis: json['jenis'] as String,
      jenisLabel: json['jenis_label'] as String? ?? json['jenis'] as String,
      jumlahPengguna: (json['jumlah_pengguna'] as num?)?.toInt() ?? 0,
      jumlahPermintaan: (json['jumlah_permintaan'] as num?)?.toInt() ?? 0,
    );
  }

  final int id;
  final String nama;
  final String kode;
  final String jenis;
  final String jenisLabel;
  final int jumlahPengguna;
  final int jumlahPermintaan;
}

/// Ringkasan dashboard dari GET /api/ringkasan.
class Ringkasan {
  const Ringkasan({
    required this.status,
    required this.labelStatus,
    required this.total,
    required this.terlambat,
    required this.terbaru,
    required this.perPrioritas,
    required this.perOpd,
    required this.bebanDeveloper,
  });

  factory Ringkasan.fromJson(Map<String, dynamic> json) {
    return Ringkasan(
      status: _intMap(json['ringkasan']),
      labelStatus: _stringMap(json['label_status']),
      total: (json['total'] as num?)?.toInt() ?? 0,
      terlambat: (json['terlambat'] as num?)?.toInt() ?? 0,
      terbaru: (json['terbaru'] as List<dynamic>? ?? [])
          .map((e) => Permintaan.fromJson(e as Map<String, dynamic>))
          .toList(),
      perPrioritas: _intMap(json['per_prioritas']),
      perOpd: (json['per_opd'] as List<dynamic>? ?? [])
          .map((e) => OpdRingkasan.fromJson(e as Map<String, dynamic>))
          .toList(),
      bebanDeveloper: (json['beban_developer'] as List<dynamic>? ?? [])
          .map((e) => DeveloperPilihan.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final Map<String, int> status;
  final Map<String, String> labelStatus;
  final int total;
  final int terlambat;
  final List<Permintaan> terbaru;
  final Map<String, int> perPrioritas;
  final List<OpdRingkasan> perOpd;
  final List<DeveloperPilihan> bebanDeveloper;

  int jumlah(String kode) => status[kode] ?? 0;

  static Map<String, int> _intMap(dynamic raw) {
    final hasil = <String, int>{};
    if (raw is Map) {
      raw.forEach((key, value) {
        hasil[key.toString()] = (value as num?)?.toInt() ?? 0;
      });
    }
    return hasil;
  }

  static Map<String, String> _stringMap(dynamic raw) {
    final hasil = <String, String>{};
    if (raw is Map) {
      raw.forEach((key, value) {
        hasil[key.toString()] = value.toString();
      });
    }
    return hasil;
  }
}

/// Jumlah permintaan per perangkat daerah pada ringkasan admin.
class OpdRingkasan {
  const OpdRingkasan({
    required this.id,
    required this.nama,
    required this.jumlah,
  });

  factory OpdRingkasan.fromJson(Map<String, dynamic> json) {
    return OpdRingkasan(
      id: json['id'] as int,
      nama: json['nama'] as String? ?? '-',
      jumlah: (json['jumlah'] as num?)?.toInt() ?? 0,
    );
  }

  final int id;
  final String nama;
  final int jumlah;
}

/// Pilihan formulir dari GET /api/pilihan.
class PilihanData {
  const PilihanData({
    required this.jenis,
    required this.prioritas,
    required this.status,
    required this.jenisPerangkatDaerah,
    required this.peran,
    required this.perangkatDaerah,
    required this.developer,
  });

  factory PilihanData.fromJson(Map<String, dynamic> json) {
    List<Opsi> opsi(dynamic raw) => (raw as List<dynamic>? ?? [])
        .map((e) => Opsi.fromJson(e as Map<String, dynamic>))
        .toList();
    return PilihanData(
      jenis: opsi(json['jenis']),
      prioritas: opsi(json['prioritas']),
      status: opsi(json['status']),
      jenisPerangkatDaerah: opsi(json['jenis_perangkat_daerah']),
      peran: opsi(json['peran']),
      perangkatDaerah: (json['perangkat_daerah'] as List<dynamic>? ?? [])
          .map((e) => PerangkatDaerahItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      developer: (json['developer'] as List<dynamic>? ?? [])
          .map((e) => DeveloperPilihan.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final List<Opsi> jenis;
  final List<Opsi> prioritas;
  final List<Opsi> status;
  final List<Opsi> jenisPerangkatDaerah;
  final List<Opsi> peran;
  final List<PerangkatDaerahItem> perangkatDaerah;
  final List<DeveloperPilihan> developer;

  String labelJenis(String value) => _label(jenis, value);

  String labelPrioritas(String value) => _label(prioritas, value);

  String labelJenisOpd(String value) => _label(jenisPerangkatDaerah, value);

  String labelPeran(String value) => _label(peran, value);

  static String _label(List<Opsi> daftar, String value) {
    for (final opsi in daftar) {
      if (opsi.value == value) return opsi.label;
    }
    return value;
  }
}

/// Halaman daftar pengguna pada manajemen admin.
class PagedUsers {
  const PagedUsers({
    required this.items,
    required this.total,
    required this.page,
    required this.perPage,
  });

  final List<User> items;
  final int total;
  final int page;
  final int perPage;

  bool get hasMore => items.length < total;
}

/// Halaman daftar perangkat daerah pada manajemen admin.
class PagedOpd {
  const PagedOpd({
    required this.items,
    required this.total,
    required this.page,
    required this.perPage,
  });

  final List<PerangkatDaerahItem> items;
  final int total;
  final int page;
  final int perPage;

  bool get hasMore => items.length < total;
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
  ApiException(this.message, {this.statusCode, this.errors = const {}});

  factory ApiException.fromDio(DioExceptionType type) {
    return ApiException(ApiService.networkErrorMessage(type));
  }

  factory ApiException.fromResponse(
      int? statusCode, Map<String, dynamic>? body) {
    final message = body?['message'] as String? ?? defaultMessage(statusCode);
    final fieldErrors = <String, String>{};
    final raw = body?['errors'];
    if (raw is Map) {
      raw.forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          fieldErrors[key.toString()] = value.first.toString();
        } else if (value is String) {
          fieldErrors[key.toString()] = value;
        }
      });
    }
    return ApiException(message, statusCode: statusCode, errors: fieldErrors);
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
  final Map<String, String> errors;

  bool get unauthorized => statusCode == 401;

  String? errorFor(String field) => errors[field];

  @override
  String toString() => message;
}

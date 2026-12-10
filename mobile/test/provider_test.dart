import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile/models/models.dart';
import 'package:mobile/providers/providers.dart';
import 'package:mobile/providers/providers_ringkasan.dart';
import 'package:mobile/providers/providers_server_permintaan.dart';
import 'package:mobile/services/services.dart';

class FakeTokenStorage extends TokenStorage {
  String? token;

  @override
  Future<void> save(String value) async {
    token = value;
  }

  @override
  Future<String?> read() async => token;

  @override
  Future<void> clear() async {
    token = null;
  }
}

class FakeApiService extends ApiService {
  FakeApiService(super.storage, super.config);

  LoginResponse? loginResponse;
  Object? loginError;
  PermintaanListResult? listResult;
  Object? listError;
  User? meResponse;
  PermintaanDetail? detailResponse;
  PermintaanDetail? actionResponse;
  Object? actionError;
  String? catatanTerakhir;
  int? persentaseTerakhir;
  String? prioritasTerakhir;
  int? developerTerakhir;
  bool hapusDipanggil = false;
  Ringkasan? ringkasanResponse;
  PilihanData? pilihanResponse;
  String? statusTerakhir;
  String? prioritasFilterTerakhir;
  int? opdFilterTerakhir;
  int? developerFilterTerakhir;

  @override
  Future<LoginResponse> login(String username, String password) async {
    if (loginError != null) throw loginError!;
    return loginResponse!;
  }

  @override
  Future<PermintaanListResult> permintaan({
    String? status,
    String? prioritas,
    int? perangkatDaerahId,
    int? developerId,
    String? q,
    int page = 1,
    int perPage = 10,
  }) async {
    if (listError != null) throw listError!;
    statusTerakhir = status;
    prioritasFilterTerakhir = prioritas;
    opdFilterTerakhir = perangkatDaerahId;
    developerFilterTerakhir = developerId;
    return listResult!;
  }

  @override
  Future<Ringkasan> ringkasan() async {
    if (ringkasanResponse == null) {
      throw ApiException('Ringkasan tidak tersedia', statusCode: 500);
    }
    return ringkasanResponse!;
  }

  @override
  Future<PilihanData> pilihan() async {
    if (pilihanResponse == null) {
      throw ApiException('Pilihan tidak tersedia', statusCode: 500);
    }
    return pilihanResponse!;
  }

  @override
  Future<User> me() async {
    if (meResponse == null) {
      throw ApiException('Tidak ada sesi', statusCode: 401);
    }
    return meResponse!;
  }

  @override
  Future<PermintaanDetail> permintaanDetail(int id) async {
    if (detailResponse == null) {
      throw ApiException('Tidak ditemukan', statusCode: 404);
    }
    return detailResponse!;
  }

  @override
  Future<PermintaanDetail> kerjakan(int id, {String? catatan}) async {
    catatanTerakhir = catatan;
    if (actionError != null) throw actionError!;
    return actionResponse!;
  }

  @override
  Future<PermintaanDetail> tambahProgres(
    int id, {
    required String catatan,
    int? persentase,
  }) async {
    catatanTerakhir = catatan;
    persentaseTerakhir = persentase;
    if (actionError != null) throw actionError!;
    return actionResponse!;
  }

  @override
  Future<PermintaanDetail> selesaikan(int id, {required String catatan}) async {
    catatanTerakhir = catatan;
    if (actionError != null) throw actionError!;
    return actionResponse!;
  }

  @override
  Future<PermintaanDetail> verifikasi(int id, {String? catatan}) async {
    catatanTerakhir = catatan;
    if (actionError != null) throw actionError!;
    return actionResponse!;
  }

  @override
  Future<PermintaanDetail> tolak(int id, {required String catatan}) async {
    catatanTerakhir = catatan;
    if (actionError != null) throw actionError!;
    return actionResponse!;
  }

  @override
  Future<PermintaanDetail> setujui(
    int id, {
    required String prioritas,
    required int developerId,
    String? catatan,
  }) async {
    prioritasTerakhir = prioritas;
    developerTerakhir = developerId;
    catatanTerakhir = catatan;
    if (actionError != null) throw actionError!;
    return actionResponse!;
  }

  @override
  Future<void> hapusPermintaan(int id) async {
    if (actionError != null) throw actionError!;
    hapusDipanggil = true;
  }
}

Permintaan contohPermintaan({String status = 'diajukan'}) {
  return Permintaan(
    id: 1,
    nomor: 'REQ-2026-0001',
    judul: 'Contoh',
    jenis: 'aplikasi_baru',
    jenisLabel: 'Aplikasi Baru',
    status: status,
    statusLabel: status,
    prioritas: null,
    opd: 'Dinas Contoh A',
    targetTanggal: '2027-01-01',
    updatedAt: null,
  );
}

PermintaanDetail contohDetail({String status = 'disetujui'}) {
  return PermintaanDetail(
    permintaan: contohPermintaan(status: status),
    deskripsi: 'Deskripsi contoh.',
    pemohon: 'Operator',
    developer: 'Developer Satu',
    riwayat: const [],
    progres: const [],
    lampiran: const [],
    aksi: AksiPermintaan(
      kerjakan: status == 'disetujui',
      tambahProgres: status == 'dikerjakan',
      selesai: status == 'dikerjakan',
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeTokenStorage storage;
  late FakeApiService api;
  late ServerConfigService config;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    storage = FakeTokenStorage();
    config = ServerConfigService(prefs);
    api = FakeApiService(storage, config);
  });

  group('AuthProvider', () {
    test('login sukses menyimpan token dan profil', () async {
      api.loginResponse = const LoginResponse(
        token: 'token-uji',
        user: User(
          id: 1,
          nama: 'Admin',
          username: 'admin',
          email: 'admin@test.local',
          peran: 'admin',
          peranLabel: 'Admin',
          opdNama: 'Diskominfo',
        ),
      );
      final auth = AuthProvider(api, storage);

      final berhasil = await auth.login('admin', 'Admin#2026');

      expect(berhasil, isTrue);
      expect(auth.isAuthenticated, isTrue);
      expect(storage.token, 'token-uji');
      expect(auth.error, isNull);
    });

    test('login gagal menyimpan pesan Indonesia', () async {
      api.loginError =
          ApiException('Username/email atau password salah.', statusCode: 401);
      final auth = AuthProvider(api, storage);

      final berhasil = await auth.login('admin', 'salah');

      expect(berhasil, isFalse);
      expect(auth.error, contains('password salah'));
      expect(auth.isAuthenticated, isFalse);
    });
  });

  group('PermintaanProvider', () {
    test('refresh memuat daftar dan meta', () async {
      api.listResult = PermintaanListResult(
        items: [contohPermintaan()],
        meta: const {'page': 1, 'per_page': 10, 'total': 1},
      );
      final auth = AuthProvider(api, storage);
      final provider = PermintaanProvider(api, auth);

      await provider.refresh();

      expect(provider.items, hasLength(1));
      expect(provider.total, 1);
      expect(provider.hasMore, isFalse);
      expect(provider.error, isNull);
    });

    test('401 mengakhiri sesi dan mengosongkan token', () async {
      storage.token = 'token-lama';
      api.listError = ApiException('Sesi berakhir.', statusCode: 401);
      final auth = AuthProvider(api, storage);
      final provider = PermintaanProvider(api, auth);

      await provider.refresh();

      expect(auth.sessionExpired, isTrue);
      expect(auth.isAuthenticated, isFalse);
      expect(storage.token, isNull);
      expect(provider.items, isEmpty);
    });
  });

  group('PermintaanDetailProvider aksi', () {
    test('load mengisi izin aksi dari server', () async {
      api.detailResponse = contohDetail(status: 'disetujui');
      final auth = AuthProvider(api, storage);
      final provider = PermintaanDetailProvider(api, auth);

      await provider.load(1);

      expect(provider.detail, isNotNull);
      expect(provider.detail!.aksi.kerjakan, isTrue);
      expect(provider.detail!.aksi.selesai, isFalse);
      expect(provider.error, isNull);
    });

    test('kerjakan sukses memperbarui detail dan mengirim catatan', () async {
      api.detailResponse = contohDetail(status: 'disetujui');
      api.actionResponse = contohDetail(status: 'dikerjakan');
      final auth = AuthProvider(api, storage);
      final provider = PermintaanDetailProvider(api, auth);
      await provider.load(1);

      final ok = await provider.kerjakan(catatan: 'Mulai hari ini.');

      expect(ok, isTrue);
      expect(provider.detail!.permintaan.status, 'dikerjakan');
      expect(provider.detail!.aksi.tambahProgres, isTrue);
      expect(api.catatanTerakhir, 'Mulai hari ini.');
      expect(provider.actionError, isNull);
    });

    test('kegagalan aksi menyimpan pesan tanpa menghapus detail', () async {
      api.detailResponse = contohDetail(status: 'disetujui');
      api.actionError = ApiException(
        'Catatan penyelesaian wajib diisi.',
        statusCode: 422,
      );
      final auth = AuthProvider(api, storage);
      final provider = PermintaanDetailProvider(api, auth);
      await provider.load(1);

      final ok = await provider.kerjakan(catatan: 'Catatan uji.');

      expect(ok, isFalse);
      expect(provider.actionError, contains('wajib diisi'));
      expect(provider.detail!.permintaan.status, 'disetujui');
      expect(provider.acting, isFalse);
    });

    test('tambahProgres mengirim persentase', () async {
      api.detailResponse = contohDetail(status: 'dikerjakan');
      api.actionResponse = contohDetail(status: 'dikerjakan');
      final auth = AuthProvider(api, storage);
      final provider = PermintaanDetailProvider(api, auth);
      await provider.load(1);

      final ok =
          await provider.tambahProgres('Peta terpasang.', persentase: 60);

      expect(ok, isTrue);
      expect(api.persentaseTerakhir, 60);
      expect(api.catatanTerakhir, 'Peta terpasang.');
    });
  });

  group('PermintaanProvider filter', () {
    test('meneruskan prioritas, OPD, dan developer ke API', () async {
      api.listResult = const PermintaanListResult(items: [], meta: {});
      final auth = AuthProvider(api, storage);
      final provider = PermintaanProvider(api, auth);

      await provider.refresh(
        status: 'disetujui',
        prioritas: 'tinggi',
        perangkatDaerahId: '7',
        developerId: '9',
      );

      expect(provider.statusFilter, 'disetujui');
      expect(provider.prioritasFilter, 'tinggi');
      expect(api.statusTerakhir, 'disetujui');
      expect(api.prioritasFilterTerakhir, 'tinggi');
      expect(api.opdFilterTerakhir, 7);
      expect(api.developerFilterTerakhir, 9);
    });

    test('string kosong menghapus filter', () async {
      api.listResult = const PermintaanListResult(items: [], meta: {});
      final auth = AuthProvider(api, storage);
      final provider = PermintaanProvider(api, auth);

      await provider.refresh(
        prioritas: 'rendah',
        perangkatDaerahId: '2',
        developerId: '3',
      );
      await provider.refresh(
        prioritas: '',
        perangkatDaerahId: '',
        developerId: '',
      );

      expect(provider.adaFilter, isFalse);
      expect(api.prioritasFilterTerakhir, isNull);
      expect(api.opdFilterTerakhir, isNull);
      expect(api.developerFilterTerakhir, isNull);
    });
  });

  group('RingkasanProvider', () {
    test('memuat ringkasan dashboard', () async {
      api.ringkasanResponse = const Ringkasan(
        status: {'diajukan': 2, 'dikerjakan': 1},
        labelStatus: {'diajukan': 'Diajukan', 'dikerjakan': 'Dikerjakan'},
        total: 3,
        terlambat: 1,
        terbaru: [],
        perPrioritas: {},
        perOpd: [],
        bebanDeveloper: [],
      );
      final auth = AuthProvider(api, storage);
      final provider = RingkasanProvider(api, auth);

      await provider.load();

      expect(provider.ringkasan, isNotNull);
      expect(provider.ringkasan!.total, 3);
      expect(provider.ringkasan!.jumlah('diajukan'), 2);
      expect(provider.error, isNull);
    });
  });

  group('PilihanProvider', () {
    test('memuat opsi jenis dan prioritas', () async {
      api.pilihanResponse = const PilihanData(
        jenis: [Opsi(value: 'aplikasi_baru', label: 'Aplikasi Baru')],
        prioritas: [Opsi(value: 'tinggi', label: 'Tinggi')],
        status: [],
        jenisPerangkatDaerah: [],
        peran: [],
        perangkatDaerah: [],
        developer: [],
      );
      final auth = AuthProvider(api, storage);
      final provider = PilihanProvider(api, auth);

      await provider.load();

      expect(provider.siap, isTrue);
      expect(provider.data!.labelJenis('aplikasi_baru'), 'Aplikasi Baru');
      expect(provider.data!.labelPrioritas('tinggi'), 'Tinggi');
    });
  });

  group('PermintaanDetailProvider aksi admin', () {
    PermintaanDetail adminDetail(String status) {
      return PermintaanDetail(
        permintaan: contohPermintaan(status: status),
        deskripsi: 'Deskripsi.',
        pemohon: 'Operator',
        developer: null,
        riwayat: const [],
        progres: const [],
        lampiran: const [],
        aksi: AksiPermintaan(
          verifikasi: status == 'diajukan',
          tolak: status == 'diajukan',
          setujui: status == 'diverifikasi',
        ),
        pilihanPenugasan: const [
          DeveloperPilihan(id: 9, nama: 'Developer Tujuan', tugasAktif: 2),
        ],
      );
    }

    test('verifikasi memperbarui detail', () async {
      api.detailResponse = adminDetail('diajukan');
      api.actionResponse = adminDetail('diverifikasi');
      final auth = AuthProvider(api, storage);
      final provider = PermintaanDetailProvider(api, auth);
      await provider.load(1);

      final ok = await provider.verifikasi(catatan: 'Lengkap.');

      expect(ok, isTrue);
      expect(provider.detail!.permintaan.status, 'diverifikasi');
      expect(api.catatanTerakhir, 'Lengkap.');
    });

    test('setujui mengirim prioritas dan developer', () async {
      api.detailResponse = adminDetail('diverifikasi');
      api.actionResponse = adminDetail('disetujui');
      final auth = AuthProvider(api, storage);
      final provider = PermintaanDetailProvider(api, auth);
      await provider.load(1);

      final ok = await provider.setujui(
        prioritas: 'tinggi',
        developerId: 9,
        catatan: 'Ditugaskan.',
      );

      expect(ok, isTrue);
      expect(api.prioritasTerakhir, 'tinggi');
      expect(api.developerTerakhir, 9);
      expect(provider.detail!.permintaan.status, 'disetujui');
    });

    test('hapus memanggil API dan mengembalikan sukses', () async {
      api.detailResponse = adminDetail('diajukan');
      final auth = AuthProvider(api, storage);
      final provider = PermintaanDetailProvider(api, auth);
      await provider.load(1);

      final ok = await provider.hapus();

      expect(ok, isTrue);
      expect(api.hapusDipanggil, isTrue);
      expect(provider.acting, isFalse);
    });
  });

  group('ServerProvider', () {
    test('menyimpan base URL yang valid setelah normalisasi', () async {
      final server = ServerProvider(config, api);

      final error = await server.saveBaseUrl(' http://192.168.1.10:8000/api/ ');

      expect(error, isNull);
      expect(server.baseUrl, 'http://192.168.1.10:8000/api');
    });

    test('menolak base URL dengan skema selain http/https', () async {
      final server = ServerProvider(config, api);

      final error = await server.saveBaseUrl('ftp://contoh.test/api');

      expect(error, isNotNull);
    });
  });
}

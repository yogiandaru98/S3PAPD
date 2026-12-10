import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/services.dart';
import 'providers.dart';

/// Provider konfigurasi server (base URL) + uji koneksi.
class ServerProvider extends ChangeNotifier {
  ServerProvider(this._config, this._api);

  final ServerConfigService _config;
  final ApiService _api;

  bool _testing = false;
  String? _testMessage;
  bool? _testOk;

  String get baseUrl => _config.baseUrl;
  bool get testing => _testing;
  String? get testMessage => _testMessage;
  bool? get testOk => _testing ? null : _testOk;

  /// Simpan base URL setelah normalisasi + validasi.
  /// Mengembalikan pesan galat (null jika sukses).
  Future<String?> saveBaseUrl(String value) async {
    if (!ServerConfigService.isValidUrl(value)) {
      return 'URL tidak valid. Gunakan alamat http:// atau https:// yang benar.';
    }
    await _config.saveBaseUrl(value);
    notifyListeners();
    return null;
  }

  /// Uji koneksi: GET /me. 401 = terjangkau, network error = tidak.
  Future<void> testConnection() async {
    _testing = true;
    _testMessage = null;
    notifyListeners();
    final ok = await _api.testConnection();
    _testing = false;
    _testOk = ok;
    _testMessage = ok
        ? 'Server terjangkau. Koneksi berhasil.'
        : 'Server tidak terjangkau. Periksa alamat, server, dan jaringan Anda.';
    notifyListeners();
  }

  void resetTest() {
    _testing = false;
    _testMessage = null;
    _testOk = null;
    notifyListeners();
  }
}

/// State daftar permintaan: loading, error, empty, pagination, filter status.
class PermintaanProvider extends ChangeNotifier {
  PermintaanProvider(this._api, this._auth);

  final ApiService _api;
  final AuthProvider _auth;

  final List<Permintaan> _items = [];
  Map<String, dynamic>? _meta;
  bool _loading = false;
  String? _error;
  String _statusFilter = '';
  String _prioritasFilter = '';
  String _opdFilter = '';
  String _developerFilter = '';
  String _query = '';

  List<Permintaan> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  String? get error => _error;
  String get statusFilter => _statusFilter;
  String get prioritasFilter => _prioritasFilter;
  String get opdFilter => _opdFilter;
  String get developerFilter => _developerFilter;
  String get query => _query;
  int get total => (_meta?['total'] as num?)?.toInt() ?? _items.length;
  int get page => (_meta?['page'] as num?)?.toInt() ?? 1;
  bool get hasMore => _items.length < total;
  bool get adaFilter =>
      _statusFilter.isNotEmpty ||
      _prioritasFilter.isNotEmpty ||
      _opdFilter.isNotEmpty ||
      _developerFilter.isNotEmpty;

  /// Muat halaman pertama (dipakai awal, refresh, ganti filter, dan cari).
  /// Parameter null mempertahankan filter saat ini; string kosong menghapusnya.
  Future<void> refresh({
    String? status,
    String? query,
    String? prioritas,
    String? perangkatDaerahId,
    String? developerId,
  }) async {
    if (status != null) _statusFilter = status;
    if (query != null) _query = query.trim();
    if (prioritas != null) _prioritasFilter = prioritas;
    if (perangkatDaerahId != null) _opdFilter = perangkatDaerahId;
    if (developerId != null) _developerFilter = developerId;
    await _fetch(page: 1, reset: true);
  }

  Future<void> loadMore() async {
    if (_loading || !hasMore) return;
    await _fetch(page: page + 1, reset: false);
  }

  Future<void> _fetch({required int page, required bool reset}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _api.permintaan(
        status: _statusFilter.isEmpty ? null : _statusFilter,
        prioritas: _prioritasFilter.isEmpty ? null : _prioritasFilter,
        perangkatDaerahId: _opdFilter.isEmpty ? null : int.tryParse(_opdFilter),
        developerId:
            _developerFilter.isEmpty ? null : int.tryParse(_developerFilter),
        q: _query.isEmpty ? null : _query,
        page: page,
      );
      if (reset) _items.clear();
      _items.addAll(result.items);
      _meta = result.meta;
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await _auth.forceSessionExpired();
      } else {
        _error = e.message;
      }
    } catch (_) {
      _error = 'Terjadi galat tak terduga saat memuat data.';
    }
    _loading = false;
    notifyListeners();
  }

  /// Bersihkan pesan galat (dipakai saat sesi berakhir).
  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }
}

/// State detail satu permintaan.
class PermintaanDetailProvider extends ChangeNotifier {
  PermintaanDetailProvider(this._api, this._auth);

  final ApiService _api;
  final AuthProvider _auth;

  PermintaanDetail? _detail;
  bool _loading = false;
  bool _acting = false;
  String? _error;
  String? _actionError;

  PermintaanDetail? get detail => _detail;
  bool get loading => _loading;
  bool get acting => _acting;
  String? get error => _error;
  String? get actionError => _actionError;

  Future<void> load(int id) async {
    _loading = true;
    _error = null;
    _actionError = null;
    _detail = null;
    notifyListeners();
    try {
      _detail = await _api.permintaanDetail(id);
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await _auth.forceSessionExpired();
      } else {
        _error = e.message;
      }
    } catch (_) {
      _error = 'Terjadi galat tak terduga saat memuat detail.';
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> kerjakan({String? catatan}) {
    return _aksi(() => _api.kerjakan(_detail!.permintaan.id, catatan: catatan));
  }

  Future<bool> tambahProgres(String catatan, {int? persentase}) {
    return _aksi(() => _api.tambahProgres(
          _detail!.permintaan.id,
          catatan: catatan,
          persentase: persentase,
        ));
  }

  Future<bool> selesaikan(String catatan) {
    return _aksi(() => _api.selesaikan(
          _detail!.permintaan.id,
          catatan: catatan,
        ));
  }

  Future<bool> verifikasi({String? catatan}) {
    return _aksi(() => _api.verifikasi(
          _detail!.permintaan.id,
          catatan: catatan,
        ));
  }

  Future<bool> tolak(String catatan) {
    return _aksi(() => _api.tolak(
          _detail!.permintaan.id,
          catatan: catatan,
        ));
  }

  Future<bool> setujui({
    required String prioritas,
    required int developerId,
    String? catatan,
  }) {
    return _aksi(() => _api.setujui(
          _detail!.permintaan.id,
          prioritas: prioritas,
          developerId: developerId,
          catatan: catatan,
        ));
  }

  /// Hapus permintaan; sukses berarti layar pemanggil harus ditutup.
  Future<bool> hapus() async {
    if (_acting) return false;
    _acting = true;
    _actionError = null;
    notifyListeners();
    try {
      await _api.hapusPermintaan(_detail!.permintaan.id);
      return true;
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await _auth.forceSessionExpired();
      } else {
        _actionError = e.message;
      }
      return false;
    } catch (_) {
      _actionError = 'Aksi gagal. Periksa koneksi lalu coba lagi.';
      return false;
    } finally {
      _acting = false;
      notifyListeners();
    }
  }

  Future<bool> _aksi(Future<PermintaanDetail> Function() jalankan) async {
    if (_acting) return false;
    _acting = true;
    _actionError = null;
    notifyListeners();
    try {
      _detail = await jalankan();
      return true;
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await _auth.forceSessionExpired();
      } else {
        _actionError = e.message;
      }
      return false;
    } catch (_) {
      _actionError = 'Aksi gagal. Periksa koneksi lalu coba lagi.';
      return false;
    } finally {
      _acting = false;
      notifyListeners();
    }
  }

  void bersihkanAksiError() {
    if (_actionError == null) return;
    _actionError = null;
    notifyListeners();
  }
}

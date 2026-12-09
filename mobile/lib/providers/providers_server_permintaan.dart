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
  String? saveBaseUrl(String value) {
    if (!ServerConfigService.isValidUrl(value)) {
      return 'URL tidak valid. Gunakan alamat http:// atau https:// yang benar.';
    }
    _config.saveBaseUrl(value); // async tapi prefs sudah ter-cache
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

  List<Permintaan> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  String? get error => _error;
  String get statusFilter => _statusFilter;
  int get total => (_meta?['total'] as num?)?.toInt() ?? _items.length;
  int get page => (_meta?['page'] as num?)?.toInt() ?? 1;
  bool get hasMore => _items.length < total;

  /// Muat halaman pertama (dipakai awal, refresh, dan ganti filter).
  Future<void> refresh({String? status}) async {
    if (status != null) _statusFilter = status;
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
  String? _error;

  PermintaanDetail? get detail => _detail;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load(int id) async {
    _loading = true;
    _error = null;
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
}

import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/services.dart';
import 'providers.dart';

/// Ringkasan dashboard sesuai peran.
class RingkasanProvider extends ChangeNotifier {
  RingkasanProvider(this._api, this._auth);

  final ApiService _api;
  final AuthProvider _auth;

  Ringkasan? _ringkasan;
  bool _loading = false;
  String? _error;

  Ringkasan? get ringkasan => _ringkasan;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _ringkasan = await _api.ringkasan();
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await _auth.forceSessionExpired();
      } else {
        _error = e.message;
      }
    } catch (_) {
      _error = 'Terjadi galat tak terduga saat memuat ringkasan.';
    }
    _loading = false;
    notifyListeners();
  }
}

/// Opsi enum dan master data untuk formulir.
class PilihanProvider extends ChangeNotifier {
  PilihanProvider(this._api, this._auth);

  final ApiService _api;
  final AuthProvider _auth;

  PilihanData? _data;
  bool _loading = false;
  String? _error;

  PilihanData? get data => _data;
  bool get loading => _loading;
  String? get error => _error;
  bool get siap => _data != null;

  Future<void> load({bool paksa = false}) async {
    if (_loading || (_data != null && !paksa)) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _data = await _api.pilihan();
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await _auth.forceSessionExpired();
      } else {
        _error = e.message;
      }
    } catch (_) {
      _error = 'Terjadi galat tak terduga saat memuat pilihan.';
    }
    _loading = false;
    notifyListeners();
  }
}

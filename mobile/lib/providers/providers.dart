import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/services.dart';

/// State autentikasi: token, profil, login, logout, dan sesi berakhir.
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._api, this._storage);

  final ApiService _api;
  final TokenStorage _storage;

  User? _user;
  bool _loading = false;
  String? _error;
  bool _sessionExpired = false;

  User? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get sessionExpired => _sessionExpired;

  /// Login dengan username/email + password.
  Future<bool> login(String username, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _api.login(username, password);
      await _storage.save(res.token);
      _user = res.user;
      _sessionExpired = false;
      _loading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _loading = false;
      _error = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _loading = false;
      _error = 'Terjadi galat tak terduga saat login.';
      notifyListeners();
      return false;
    }
  }

  /// Cek token tersimpan lalu ambil profil; dipakai saat startup.
  Future<bool> tryRestoreSession() async {
    final token = await _storage.read();
    if (token == null || token.isEmpty) return false;
    try {
      _user = await _api.me();
      _sessionExpired = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      if (e.unauthorized) {
        // Token tidak sah lagi: bersihkan dan paksa login.
        await _forceSessionExpired();
      }
      return false;
    }
  }

  /// Logout: cabut token di server, hapus token lokal di finally.
  Future<void> logout() async {
    try {
      await _api.logout();
    } finally {
      await _storage.clear();
      _user = null;
      notifyListeners();
    }
  }

  /// Dipanggil ketika 401 diterima dari permintaan mana pun.
  Future<void> forceSessionExpired() => _forceSessionExpired();

  Future<void> _forceSessionExpired() async {
    await _storage.clear();
    _user = null;
    _sessionExpired = true;
    notifyListeners();
  }

  void clearSessionExpiredFlag() {
    if (_sessionExpired) {
      _sessionExpired = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_error != null) {
      _error = null;
      notifyListeners();
    }
  }
}

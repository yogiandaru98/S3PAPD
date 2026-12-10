import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../services/services.dart';
import 'providers.dart';

/// Daftar pengguna untuk manajemen admin.
class PenggunaProvider extends ChangeNotifier {
  PenggunaProvider(this._api, this._auth);

  final ApiService _api;
  final AuthProvider _auth;

  final List<User> _items = [];
  bool _loading = false;
  String? _error;
  String _query = '';
  int _total = 0;
  int _page = 1;
  bool _hasMore = false;

  List<User> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  String? get error => _error;
  String get query => _query;
  int get total => _total;
  bool get hasMore => _hasMore;

  Future<void> refresh({String? query}) async {
    if (query != null) _query = query.trim();
    await _fetch(page: 1, reset: true);
  }

  Future<void> loadMore() async {
    if (_loading || !_hasMore) return;
    await _fetch(page: _page + 1, reset: false);
  }

  Future<void> _fetch({required int page, required bool reset}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _api.pengguna(q: _query, page: page);
      if (reset) _items.clear();
      _items.addAll(result.items);
      _total = result.total;
      _page = result.page;
      _hasMore = result.hasMore;
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await _auth.forceSessionExpired();
      } else {
        _error = e.message;
      }
    } catch (_) {
      _error = 'Terjadi galat tak terduga saat memuat pengguna.';
    }
    _loading = false;
    notifyListeners();
  }
}

/// Daftar perangkat daerah untuk manajemen admin.
class PerangkatDaerahProvider extends ChangeNotifier {
  PerangkatDaerahProvider(this._api, this._auth);

  final ApiService _api;
  final AuthProvider _auth;

  final List<PerangkatDaerahItem> _items = [];
  bool _loading = false;
  String? _error;

  List<PerangkatDaerahItem> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _api.perangkatDaerah();
      _items
        ..clear()
        ..addAll(result.items);
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await _auth.forceSessionExpired();
      } else {
        _error = e.message;
      }
    } catch (_) {
      _error = 'Terjadi galat tak terduga saat memuat perangkat daerah.';
    }
    _loading = false;
    notifyListeners();
  }
}

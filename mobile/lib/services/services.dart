import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';

/// Menyimpan token Sanctum secara terenkripsi di perangkat.
class TokenStorage {
  TokenStorage();

  static const _key = 's3papd_token';

  final FlutterSecureStorage _box = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<void> save(String token) => _box.write(key: _key, value: token);

  Future<String?> read() => _box.read(key: _key);

  Future<void> clear() => _box.delete(key: _key);
}

/// Konfigurasi server (base URL) yang bisa diubah tanpa compile ulang.
class ServerConfigService {
  ServerConfigService(this._prefs);

  static const baseUrlKey = 'base_url';

  final SharedPreferences _prefs;

  /// Default untuk emulator Android: host di 10.0.2.2.
  /// Perangkat fisik harus memakai IP LAN komputer server.
  static const String defaultBaseUrl = String.fromEnvironment('API_BASE_URL',
      defaultValue: 'http://10.0.2.2:8000/api');

  String get baseUrl {
    final saved = _prefs.getString(baseUrlKey);
    return (saved == null || saved.trim().isEmpty) ? defaultBaseUrl : saved;
  }

  /// Normalisasi: trim spasi dan trailing slash.
  static String normalize(String value) {
    return value.trim().replaceAll(RegExp(r'/+$'), '');
  }

  /// Validasi skema http/https.
  static bool isValidUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> saveBaseUrl(String value) async {
    await _prefs.setString(baseUrlKey, normalize(value));
  }
}

/// Sinyal bahwa token tidak sah: UI harus kembali ke layar login.
class SessionExpiredException implements Exception {
  const SessionExpiredException();
}

/// Klien HTTP Dio dengan base URL dinamis dan Bearer token.
class ApiService {
  ApiService(this._storage, this._config);

  final TokenStorage _storage;
  final ServerConfigService _config;

  late final Dio dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept': 'application/json'},
    ),
  )..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Dibaca per permintaan agar perubahan base URL langsung berlaku.
          options.baseUrl = ServerConfigService.normalize(_config.baseUrl);
          final token = await _storage.read();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          // 401 dari server berarti sesi tamat; biarkan pemanggil menangani.
          handler.next(error);
        },
      ),
    );

  /// Pesan jaringan dalam bahasa Indonesia.
  static String networkErrorMessage(DioExceptionType type) {
    switch (type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Koneksi ke server melebihi batas waktu. Periksa jaringan Anda.';
      case DioExceptionType.connectionError:
        return 'Tidak dapat terhubung ke server. Pastikan server menyala dan base URL benar.';
      case DioExceptionType.badCertificate:
        return 'Sertifikat server tidak valid.';
      case DioExceptionType.cancel:
        return 'Permintaan dibatalkan.';
      case DioExceptionType.badResponse:
        return 'Server mengembalikan respons yang tidak valid.';
      default:
        return 'Terjadi galat jaringan. Periksa koneksi Anda.';
    }
  }

  ApiException _toApiError(Object error) {
    if (error is DioException) {
      final status = error.response?.statusCode;
      final body = error.response?.data;
      if (status == 401) {
        // Token hilang/salah/kedaluwarsa.
        return ApiException.fromResponse(
            401, body is Map<String, dynamic> ? body : null);
      }
      if (body is Map<String, dynamic>) {
        return ApiException.fromResponse(status, body);
      }
      return ApiException(ApiService.networkErrorMessage(error.type),
          statusCode: status);
    }
    return ApiException(ApiException.defaultMessage(null));
  }

  Map<String, dynamic> _jsonBody(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    throw ApiException(ApiException.defaultMessage(null));
  }

  /// POST /login - publik. Menerima username atau email.
  Future<LoginResponse> login(String username, String password) async {
    try {
      final field = username.contains('@') ? 'email' : 'username';
      final res = await dio.post<dynamic>(
        '/login',
        data: {field: username, 'password': password},
      );
      final body = _jsonBody(res.data);
      if (body['success'] != true) {
        throw ApiException(body['message'] as String? ?? 'Login gagal.');
      }
      return LoginResponse.fromJson(_jsonBody(body['data']));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _toApiError(e);
    }
  }

  /// POST /logout - mencabut token aktif.
  Future<void> logout() async {
    try {
      await dio.post<dynamic>('/logout');
    } catch (_) {
      // Token lokal tetap dihapus pemanggil di blok finally.
    }
  }

  /// GET /me.
  Future<User> me() async {
    try {
      final res = await dio.get<dynamic>('/me');
      final body = _jsonBody(res.data);
      return User.fromJson(_jsonBody(body['data']));
    } catch (e) {
      if (e is ApiException) rethrow;
      throw _toApiError(e);
    }
  }

  /// GET /permintaan - daftar sesuai RBAC dengan meta pagination.
  Future<PermintaanListResult> permintaan({
    String? status,
    String? q,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final res = await dio.get<dynamic>(
        '/permintaan',
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
          if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
          'page': page,
          'per_page': perPage,
        },
      );
      final body = _jsonBody(res.data);
      final items = (body['data'] as List<dynamic>? ?? [])
          .map((e) => Permintaan.fromJson(e as Map<String, dynamic>))
          .toList();
      final meta = body['meta'] is Map<String, dynamic>
          ? body['meta'] as Map<String, dynamic>
          : null;
      return PermintaanListResult(items: items, meta: meta);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw _toApiError(e);
    }
  }

  /// GET /permintaan/{id} - detail + riwayat + progres + lampiran.
  Future<PermintaanDetail> permintaanDetail(int id) async {
    try {
      final res = await dio.get<dynamic>('/permintaan/$id');
      final body = _jsonBody(res.data);
      return PermintaanDetail.fromJson(_jsonBody(body['data']));
    } catch (e) {
      if (e is ApiException) rethrow;
      throw _toApiError(e);
    }
  }

  /// POST /permintaan/{id}/kerjakan - developer mulai bekerja.
  Future<PermintaanDetail> kerjakan(int id, {String? catatan}) {
    return _postDetail('/permintaan/$id/kerjakan', {
      if (catatan != null && catatan.trim().isNotEmpty)
        'catatan': catatan.trim(),
    });
  }

  /// POST /permintaan/{id}/progres - tambah catatan progres.
  Future<PermintaanDetail> tambahProgres(
    int id, {
    required String catatan,
    int? persentase,
  }) {
    return _postDetail('/permintaan/$id/progres', {
      'catatan': catatan.trim(),
      if (persentase != null) 'persentase': persentase,
    });
  }

  /// POST /permintaan/{id}/selesai - tandai pekerjaan selesai.
  Future<PermintaanDetail> selesaikan(int id, {required String catatan}) {
    return _postDetail('/permintaan/$id/selesai', {
      'catatan': catatan.trim(),
    });
  }

  Future<PermintaanDetail> _postDetail(
    String path,
    Map<String, dynamic> data,
  ) async {
    try {
      final res = await dio.post<dynamic>(path, data: data);
      final body = _jsonBody(res.data);
      if (body['success'] != true) {
        throw ApiException(body['message'] as String? ?? 'Aksi gagal.');
      }
      return PermintaanDetail.fromJson(_jsonBody(body['data']));
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _toApiError(e);
    }
  }

  /// Uji koneksi ke base URL: GET /me tanpa token.
  /// 401 = server terjangkau; error jaringan = tidak terjangkau.
  Future<bool> testConnection() async {
    try {
      final res = await Dio(
        BaseOptions(
          baseUrl: ServerConfigService.normalize(_config.baseUrl),
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
          headers: {'Accept': 'application/json'},
        ),
      ).get<dynamic>('/me');
      // 200 hanya mungkin jika token tersimpan; tetap berarti terjangkau.
      return res.statusCode != null && res.statusCode! < 500;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 401 || status == 200) return true;
      if (status != null && status < 500) return true;
      return false;
    } catch (_) {
      return false;
    }
  }
}

/// Hasil daftar permintaan + meta pagination.
class PermintaanListResult {
  const PermintaanListResult({required this.items, required this.meta});

  final List<Permintaan> items;
  final Map<String, dynamic>? meta;

  int get total => (meta?['total'] as num?)?.toInt() ?? items.length;
  int get page => (meta?['page'] as num?)?.toInt() ?? 1;
  int get perPage => (meta?['per_page'] as num?)?.toInt() ?? items.length;
}

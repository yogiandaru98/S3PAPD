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
    String? prioritas,
    int? perangkatDaerahId,
    int? developerId,
    String? q,
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final res = await dio.get<dynamic>(
        '/permintaan',
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
          if (prioritas != null && prioritas.isNotEmpty) 'prioritas': prioritas,
          if (perangkatDaerahId != null)
            'perangkat_daerah_id': perangkatDaerahId,
          if (developerId != null) 'developer_id': developerId,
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

  /// GET /ringkasan - agregat dashboard sesuai peran.
  Future<Ringkasan> ringkasan() async {
    try {
      final res = await dio.get<dynamic>('/ringkasan');
      final body = _jsonBody(res.data);
      return Ringkasan.fromJson(_jsonBody(body['data']));
    } catch (e) {
      if (e is ApiException) rethrow;
      throw _toApiError(e);
    }
  }

  /// GET /pilihan - opsi enum dan master data untuk formulir.
  Future<PilihanData> pilihan() async {
    try {
      final res = await dio.get<dynamic>('/pilihan');
      final body = _jsonBody(res.data);
      return PilihanData.fromJson(_jsonBody(body['data']));
    } catch (e) {
      if (e is ApiException) rethrow;
      throw _toApiError(e);
    }
  }

  /// POST /permintaan - operator mengajukan permintaan baru.
  Future<PermintaanDetail> buatPermintaan({
    required String judul,
    required String jenis,
    required String deskripsi,
    required DateTime targetTanggal,
    String? lampiranPath,
    String? lampiranNama,
  }) async {
    try {
      final form = FormData.fromMap({
        'judul': judul.trim(),
        'jenis': jenis,
        'deskripsi': deskripsi.trim(),
        'target_tanggal': _tanggal(targetTanggal),
        if (lampiranPath != null)
          'lampiran': await MultipartFile.fromFile(
            lampiranPath,
            filename: lampiranNama,
          ),
      });
      final res = await dio.post<dynamic>('/permintaan', data: form);
      return _detail(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _toApiError(e);
    }
  }

  /// PUT /permintaan/{id} - operator mengubah data permintaan Diajukan.
  Future<PermintaanDetail> ubahPermintaan(
    int id, {
    required String judul,
    required String jenis,
    required String deskripsi,
    required DateTime targetTanggal,
  }) async {
    try {
      final res = await dio.put<dynamic>('/permintaan/$id', data: {
        'judul': judul.trim(),
        'jenis': jenis,
        'deskripsi': deskripsi.trim(),
        'target_tanggal': _tanggal(targetTanggal),
      });
      return _detail(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _toApiError(e);
    }
  }

  /// POST /permintaan/{id}/lampiran - tambah lampiran ke permintaan.
  Future<PermintaanDetail> unggahLampiran(
    int id,
    String path, {
    String? nama,
  }) async {
    try {
      final form = FormData.fromMap({
        'lampiran': await MultipartFile.fromFile(path, filename: nama),
      });
      final res = await dio.post<dynamic>(
        '/permintaan/$id/lampiran',
        data: form,
      );
      return _detail(res);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw _toApiError(e);
    }
  }

  /// DELETE /permintaan/{id}.
  Future<void> hapusPermintaan(int id) async {
    try {
      await dio.delete<dynamic>('/permintaan/$id');
    } catch (e) {
      throw _toApiError(e);
    }
  }

  /// GET /lampiran/{id} - unduh isi berkas dengan Bearer token.
  Future<List<int>> unduhLampiran(int id) async {
    try {
      final res = await dio.get<List<int>>(
        '/lampiran/$id',
        options: Options(responseType: ResponseType.bytes),
      );
      return res.data ?? const [];
    } catch (e) {
      throw _toApiError(e);
    }
  }

  /// POST /permintaan/{id}/verifikasi - admin.
  Future<PermintaanDetail> verifikasi(int id, {String? catatan}) {
    return _postDetail('/permintaan/$id/verifikasi', {
      if (catatan != null && catatan.trim().isNotEmpty)
        'catatan': catatan.trim(),
    });
  }

  /// POST /permintaan/{id}/tolak - admin.
  Future<PermintaanDetail> tolak(int id, {required String catatan}) {
    return _postDetail('/permintaan/$id/tolak', {'catatan': catatan.trim()});
  }

  /// POST /permintaan/{id}/setujui - admin menetapkan prioritas + developer.
  Future<PermintaanDetail> setujui(
    int id, {
    required String prioritas,
    required int developerId,
    String? catatan,
  }) {
    return _postDetail('/permintaan/$id/setujui', {
      'prioritas': prioritas,
      'developer_id': developerId,
      if (catatan != null && catatan.trim().isNotEmpty)
        'catatan': catatan.trim(),
    });
  }

  /// GET /admin/users.
  Future<PagedUsers> pengguna({
    String? q,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final res = await dio.get<dynamic>('/admin/users', queryParameters: {
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
        'page': page,
        'per_page': perPage,
      });
      final body = _jsonBody(res.data);
      final meta = body['meta'] as Map<String, dynamic>? ?? const {};
      return PagedUsers(
        items: (body['data'] as List<dynamic>? ?? [])
            .map((e) => User.fromJson(e as Map<String, dynamic>))
            .toList(),
        total: (meta['total'] as num?)?.toInt() ?? 0,
        page: (meta['page'] as num?)?.toInt() ?? page,
        perPage: (meta['per_page'] as num?)?.toInt() ?? perPage,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw _toApiError(e);
    }
  }

  /// POST/PUT /admin/users.
  Future<User> simpanPengguna({
    int? id,
    required String nama,
    required String username,
    required String email,
    required String peran,
    int? perangkatDaerahId,
    String? password,
  }) async {
    final data = <String, dynamic>{
      'nama': nama.trim(),
      'username': username.trim(),
      'email': email.trim(),
      'peran': peran,
      'perangkat_daerah_id': perangkatDaerahId,
      if (password != null && password.isNotEmpty) 'password': password,
    };
    try {
      final res = id == null
          ? await dio.post<dynamic>('/admin/users', data: data)
          : await dio.put<dynamic>('/admin/users/$id', data: data);
      final body = _jsonBody(res.data);
      return User.fromJson(_jsonBody(body['data']));
    } catch (e) {
      if (e is ApiException) rethrow;
      throw _toApiError(e);
    }
  }

  /// DELETE /admin/users/{id}.
  Future<void> hapusPengguna(int id) async {
    try {
      await dio.delete<dynamic>('/admin/users/$id');
    } catch (e) {
      throw _toApiError(e);
    }
  }

  /// GET /admin/perangkat-daerah.
  Future<PagedOpd> perangkatDaerah({int page = 1, int perPage = 50}) async {
    try {
      final res = await dio.get<dynamic>('/admin/perangkat-daerah',
          queryParameters: {'page': page, 'per_page': perPage});
      final body = _jsonBody(res.data);
      final meta = body['meta'] as Map<String, dynamic>? ?? const {};
      return PagedOpd(
        items: (body['data'] as List<dynamic>? ?? [])
            .map((e) => PerangkatDaerahItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        total: (meta['total'] as num?)?.toInt() ?? 0,
        page: (meta['page'] as num?)?.toInt() ?? page,
        perPage: (meta['per_page'] as num?)?.toInt() ?? perPage,
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw _toApiError(e);
    }
  }

  /// POST/PUT /admin/perangkat-daerah.
  Future<PerangkatDaerahItem> simpanPerangkatDaerah({
    int? id,
    required String nama,
    required String kode,
    required String jenis,
  }) async {
    final data = {
      'nama': nama.trim(),
      'kode': kode.trim().toUpperCase(),
      'jenis': jenis,
    };
    try {
      final res = id == null
          ? await dio.post<dynamic>('/admin/perangkat-daerah', data: data)
          : await dio.put<dynamic>('/admin/perangkat-daerah/$id', data: data);
      final body = _jsonBody(res.data);
      return PerangkatDaerahItem.fromJson(_jsonBody(body['data']));
    } catch (e) {
      if (e is ApiException) rethrow;
      throw _toApiError(e);
    }
  }

  /// DELETE /admin/perangkat-daerah/{id}.
  Future<void> hapusPerangkatDaerah(int id) async {
    try {
      await dio.delete<dynamic>('/admin/perangkat-daerah/$id');
    } catch (e) {
      throw _toApiError(e);
    }
  }

  /// Format tanggal API (Y-m-d) tanpa konversi zona waktu.
  static String _tanggal(DateTime value) {
    final bulan = value.month.toString().padLeft(2, '0');
    final hari = value.day.toString().padLeft(2, '0');
    return '${value.year}-$bulan-$hari';
  }

  PermintaanDetail _detail(Response<dynamic> res) {
    final body = _jsonBody(res.data);
    if (body['success'] != true) {
      throw ApiException(body['message'] as String? ?? 'Aksi gagal.');
    }
    return PermintaanDetail.fromJson(_jsonBody(body['data']));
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

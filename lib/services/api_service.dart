import 'package:dio/dio.dart';
import 'package:presensi_flutter/config/api_config.dart';
import 'package:presensi_flutter/models/user_model.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiService {
  ApiService._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.defaultBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final baseUrl = await ApiConfig.getBaseUrl();
          options.baseUrl = baseUrl;

          final token = await ApiConfig.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          } else {
            options.headers.remove('Authorization');
          }

          handler.next(options);
        },
      ),
    );
  }

  static final ApiService instance = ApiService._internal();

  late final Dio _dio;

  Dio get dio => _dio;

  Future<void> init() async {
    final baseUrl = await ApiConfig.getBaseUrl();
    _dio.options.baseUrl = baseUrl;
  }

  Future<void> updateBaseUrl(String newUrl) async {
    await ApiConfig.setBaseUrl(newUrl);
    _dio.options.baseUrl = await ApiConfig.getBaseUrl();
  }

  Future<void> login({
    required String employeeId,
    required String password,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConfig.login,
        data: {
          'username': employeeId.trim(),
          'password': password,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final token = response.data?['access_token'] as String?;
      if (token == null || token.isEmpty) {
        throw const ApiException('Token tidak ditemukan pada respons server.');
      }
      await ApiConfig.setToken(token);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(ApiConfig.saya);
      final data = response.data;
      if (data == null) {
        throw const ApiException('Data profil kosong.');
      }
      return UserModel.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<void> logout() async {
    await ApiConfig.clearToken();
  }

  ApiException _mapDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    if (data is Map<String, dynamic> && data['detail'] != null) {
      return ApiException(data['detail'].toString(), statusCode: statusCode);
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          'Koneksi ke server timeout. Pastikan server aktif dan URL benar.',
          statusCode: statusCode,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          'Server tidak dapat dijangkau. Periksa koneksi jaringan atau URL Server.',
          statusCode: statusCode,
        );
      case DioExceptionType.badResponse:
        if (statusCode == 401) {
          return const ApiException(
            'Sesi berakhir atau kredensial tidak valid.',
            statusCode: 401,
          );
        }
        return ApiException(
          'Terjadi kesalahan pada server (kode $statusCode).',
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
        return const ApiException('Permintaan dibatalkan.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.unknown:
        return ApiException(
          'Gagal terhubung ke server. Periksa jaringan atau URL Server.',
          statusCode: statusCode,
        );
    }
  }
}

import 'package:dio/dio.dart';
import 'package:presensi_flutter/config/api_config.dart';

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
}

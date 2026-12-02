import 'package:dio/dio.dart';

// Base URL API 1 : endpoint kamar dan penghuni
const String baseUrlApi1 = "https://6acf95bd03feaa52b21ec22a.mockapi.io/";

// Base URL API 2 : endpoint tagihan (akun MockAPI berbeda)
const String baseUrlApi2 = "https://6acf990f03feaa52b21ec867.mockapi.io/";

class ApiClient {
  final Dio dio;

  // Default menggunakan baseUrlApi1.
  // Untuk endpoint tagihan gunakan: ApiClient(baseUrl: baseUrlApi2)
  ApiClient({String baseUrl = baseUrlApi1})
      : dio = Dio(
          BaseOptions(
            baseUrl: baseUrl,
            connectTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 5),
          ),
        );

  Future<Response> get(String path) async {
    try {
      final response = await dio.get(Uri.encodeFull(path));
      return response;
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<Response> post(String path, dynamic data) async {
    try {
      final response = await dio.post(Uri.encodeFull(path), data: data);
      return response;
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<Response> put(String path, dynamic data) async {
    try {
      final response = await dio.put(Uri.encodeFull(path), data: data);
      return response;
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }

  Future<Response> delete(String path) async {
    try {
      final response = await dio.delete(Uri.encodeFull(path));
      return response;
    } on DioException catch (e) {
      throw Exception(e.message);
    }
  }
}

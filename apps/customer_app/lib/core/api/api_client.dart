import 'package:dio/dio.dart';

import 'api_exception.dart';
import 'pagination.dart';

/// طلبات HTTP نحو `/api/v1/`. الميزات تستدعيه بدل التعامل مع Dio مباشرة.
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool authenticated = true,
  }) {
    return _send(
      () => _dio.get<dynamic>(
        path,
        queryParameters: _query(query),
        options: _options(authenticated),
      ),
    );
  }

  Future<dynamic> post(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, dynamic>? headers,
    bool authenticated = true,
  }) {
    return _send(
      () => _dio.post<dynamic>(
        path,
        data: data,
        queryParameters: _query(query),
        options: _options(authenticated, headers: headers),
      ),
    );
  }

  Future<dynamic> patch(
    String path, {
    Object? data,
    bool authenticated = true,
  }) {
    return _send(
      () => _dio.patch<dynamic>(
        path,
        data: data,
        options: _options(authenticated),
      ),
    );
  }

  Future<void> delete(
    String path, {
    bool authenticated = true,
  }) async {
    await _send(
      () => _dio.delete<dynamic>(
        path,
        options: _options(authenticated),
      ),
    );
  }

  Future<PageResult<T>> getPage<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(Map<String, dynamic> json) parse,
    bool authenticated = true,
  }) async {
    final data = await get(
      path,
      query: query,
      authenticated: authenticated,
    );
    if (data is! Map) {
      throw ApiException(message: 'استجابة غير متوقعة من الخادم');
    }
    return PageResult.fromJson(Map<String, dynamic>.from(data), parse);
  }

  Future<T> _send<T>(Future<Response<T>> Function() call) async {
    try {
      final response = await call();
      return response.data as T;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Options _options(bool authenticated, {Map<String, dynamic>? headers}) {
    return Options(
      headers: headers,
      extra: {'skipAuth': !authenticated},
    );
  }

  Map<String, dynamic>? _query(Map<String, dynamic>? query) {
    if (query == null) return null;
    query.removeWhere((_, value) => value == null);
    return query;
  }
}

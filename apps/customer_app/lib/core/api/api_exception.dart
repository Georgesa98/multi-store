import 'package:dio/dio.dart';

/// خطأ قادم من الـ API أو من الشبكة، بشكل موحّد لبقية التطبيق.
class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.fieldErrors = const {},
    this.requestId,
    this.retryAfter,
  });

  final String message;
  final int? statusCode;

  /// رمز ثابت من الخادم مثل `business_rule` أو `account_locked`.
  final String? code;
  final Map<String, List<String>> fieldErrors;
  final String? requestId;
  final Duration? retryAfter;

  bool get isUnauthorized => statusCode == 401;

  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    final status = response?.statusCode;
    final retryAfter = _retryAfter(response);
    final requestId = response?.headers.value('x-request-id');
    final data = response?.data;

    if (data is Map) {
      final body = data.map((key, value) => MapEntry(key.toString(), value));
      if (body.containsKey('detail')) {
        return ApiException(
          statusCode: status,
          message: body['detail']?.toString() ?? 'حدث خطأ',
          code: body['code']?.toString(),
          requestId: body['request_id']?.toString() ?? requestId,
          retryAfter: retryAfter,
        );
      }
      final fields = _fieldErrors(body);
      final message = fields.values.expand((lines) => lines).join('\n');
      return ApiException(
        statusCode: status,
        message: message.isEmpty ? 'تعذر إكمال الطلب' : message,
        fieldErrors: fields,
        requestId: requestId,
        retryAfter: retryAfter,
      );
    }

    return ApiException(
      statusCode: status,
      message: _networkMessage(error),
      requestId: requestId,
      retryAfter: retryAfter,
    );
  }

  @override
  String toString() => message;

  static Map<String, List<String>> _fieldErrors(Map<String, dynamic> body) {
    final fields = <String, List<String>>{};
    body.forEach((key, value) {
      if (value is List) {
        fields[key] = value.map((item) => item.toString()).toList();
      } else if (value != null) {
        fields[key] = [value.toString()];
      }
    });
    return fields;
  }

  static Duration? _retryAfter(Response<dynamic>? response) {
    final header = response?.headers.value('retry-after');
    if (header == null) return null;
    final seconds = int.tryParse(header);
    if (seconds == null) return null;
    return Duration(seconds: seconds);
  }

  static String _networkMessage(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => 'انتهت مهلة الاتصال بالخادم',
      DioExceptionType.connectionError => 'تعذر الاتصال بالخادم',
      _ => 'حدث خطأ غير متوقع',
    };
  }
}

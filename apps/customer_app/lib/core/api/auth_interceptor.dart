import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';
import 'session_events.dart';

/// يضيف ترويسة الدخول، ويجدّد التوكن مرة واحدة عند 401 ثم يعيد الطلب.
///
/// التجديد يستخدم عميلاً منفصلاً حتى لا يمر طلب التجديد بهذا الاعتراض نفسه.
/// التدوير يلغي الـ refresh القديم، لذلك تُحفظ القيمتان الجديدتان قبل إعادة الطلب.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required Dio refreshDio,
    required TokenStorage storage,
    required SessionEvents session,
  }) : _dio = dio,
       _refreshDio = refreshDio,
       _storage = storage,
       _session = session;

  final Dio _dio;
  final Dio _refreshDio;
  final TokenStorage _storage;
  final SessionEvents _session;

  Future<void>? _refreshing;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] == true) {
      handler.next(options);
      return;
    }
    final access = await _storage.readAccess();
    if (access != null && access.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $access';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final shouldRefresh =
        err.response?.statusCode == 401 &&
        err.requestOptions.extra['retried'] != true &&
        err.requestOptions.extra['skipAuth'] != true;

    if (!shouldRefresh) {
      handler.next(err);
      return;
    }

    final hadSession = await _hasRefreshToken();
    try {
      await _refreshTokens();
      final request = err.requestOptions;
      request.extra['retried'] = true;
      final access = await _storage.readAccess();
      if (access != null && access.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $access';
      }
      handler.resolve(await _dio.fetch<dynamic>(request));
    } catch (_) {
      if (hadSession) {
        await _storage.clear();
        _session.notifyExpired();
      }
      handler.next(err);
    }
  }

  Future<bool> _hasRefreshToken() async {
    final refresh = await _storage.readRefresh();
    return refresh != null && refresh.isNotEmpty;
  }

  Future<void> _refreshTokens() {
    final current = _refreshing;
    if (current != null) return current;
    final future = _refreshOnce();
    _refreshing = future;
    return future.whenComplete(() {
      if (identical(_refreshing, future)) _refreshing = null;
    });
  }

  Future<void> _refreshOnce() async {
    final refresh = await _storage.readRefresh();
    if (refresh == null || refresh.isEmpty) {
      throw StateError('لا توجد جلسة لتجديدها');
    }
    final response = await _refreshDio.post<dynamic>(
      ApiConstants.refreshPath,
      data: {'refresh': refresh},
    );
    final body = response.data;
    if (body is! Map) {
      throw StateError('استجابة التجديد غير مفهومة');
    }
    final access = body['access'];
    final nextRefresh = body['refresh'];
    if (access is! String || access.isEmpty || nextRefresh is! String || nextRefresh.isEmpty) {
      throw StateError('استجابة التجديد ناقصة');
    }
    await _storage.save(access: access, refresh: nextRefresh);
  }
}

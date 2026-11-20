import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../core/api/api_client.dart';
import '../../core/api/auth_interceptor.dart';
import '../../core/api/session_events.dart';
import '../../core/constants/api_constants.dart';
import '../../core/storage/token_storage.dart';
import '../../features/auth/controllers/session_controller.dart';
import '../../features/auth/repositories/auth_repository.dart';
import '../../features/catalog/repositories/catalog_repository.dart';
import '../../features/stores/repositories/store_repository.dart';

/// تُنفَّذ مرة واحدة قبل أول شاشة: التخزين، عميل HTTP، المستودعات، والجلسة.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final storage = TokenStorage();
    final sessionEvents = SessionEvents();
    final baseUrl = _normalizeBaseUrl(ApiConstants.baseUrl);
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: headers,
      ),
    );
    final refreshDio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: headers,
      ),
    );
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        storage: storage,
        session: sessionEvents,
      ),
    );

    final apiClient = ApiClient(dio);
    final authRepository = AuthRepository(apiClient, storage);
    final storeRepository = StoreRepository(apiClient);
    final catalogRepository = CatalogRepository(apiClient);

    Get.put<TokenStorage>(storage, permanent: true);
    Get.put<SessionEvents>(sessionEvents, permanent: true);
    Get.put<ApiClient>(apiClient, permanent: true);
    Get.put<AuthRepository>(authRepository, permanent: true);
    Get.put<StoreRepository>(storeRepository, permanent: true);
    Get.put<CatalogRepository>(catalogRepository, permanent: true);
    Get.put<SessionController>(
      SessionController(authRepository, storage, sessionEvents),
      permanent: true,
    );
  }

  String _normalizeBaseUrl(String url) => url.endsWith('/') ? url : '$url/';
}

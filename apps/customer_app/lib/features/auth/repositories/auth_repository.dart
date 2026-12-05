import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/utils/json_read.dart';
import '../models/app_user.dart';
import '../models/auth_session.dart';

/// كل نداءات المصادقة في مكان واحد. لا يعرف هذا الصنف شيئاً عن الواجهة،
/// ولا يحفظ إلا عبر [TokenStorage].
class AuthRepository {
  AuthRepository(this._api, this._storage);

  final ApiClient _api;
  final TokenStorage _storage;

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      ApiConstants.loginPath,
      data: {'email': email.trim(), 'password': password},
      authenticated: false,
    );
    return _persist(data);
  }

  Future<AuthSession> register({
    required String email,
    required String fullName,
    required String password,
    String phone = '',
  }) async {
    final body = <String, dynamic>{
      'email': email.trim(),
      'full_name': fullName.trim(),
      'password': password,
    };
    if (phone.trim().isNotEmpty) body['phone'] = phone.trim();

    final data = await _api.post(
      ApiConstants.registerPath,
      data: body,
      authenticated: false,
    );
    return _persist(data);
  }

  Future<AppUser> me() async {
    final data = await _api.get(ApiConstants.mePath);
    return AppUser.fromJson(readMap(data));
  }

  Future<void> requestPasswordReset(String email) async {
    await _api.post(
      ApiConstants.passwordResetPath,
      data: {'email': email.trim()},
      authenticated: false,
    );
  }

  Future<void> confirmPasswordReset({
    required String uid,
    required String token,
    required String newPassword,
  }) async {
    await _api.post(
      ApiConstants.passwordResetConfirmPath,
      data: {
        'uid': uid.trim(),
        'token': token.trim(),
        'new_password': newPassword,
      },
      authenticated: false,
    );
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _api.post(
      ApiConstants.passwordChangePath,
      data: {
        'old_password': oldPassword,
        'new_password': newPassword,
      },
    );
  }

  Future<AppUser> updateProfile({
    required String fullName,
    String phone = '',
  }) async {
    final data = await _api.patch(
      ApiConstants.mePath,
      data: {
        'full_name': fullName.trim(),
        'phone': phone.trim(),
      },
    );
    return AppUser.fromJson(readMap(data));
  }

  /// تسجيل الخروج: إبطال الـ refresh على الخادم أهم من نجاح النداء نفسه.
  /// إن فشل (شبكة مقطوعة، توكن منتهٍ) نمسح المحلي على أي حال، ولا ننتظره
  /// أكثر من [revokeTimeout] حتى لا يعلق المستخدم على شاشة الحساب.
  static const revokeTimeout = Duration(seconds: 8);

  Future<void> logout() async {
    final refresh = await _storage.readRefresh();
    try {
      if (refresh != null && refresh.isNotEmpty) {
        await _api
            .post(ApiConstants.logoutPath, data: {'refresh': refresh})
            .timeout(revokeTimeout);
      }
    } catch (_) {
      // متعمّد: الخروج المحلي لا يُمنع بفشل الشبكة.
    } finally {
      await _storage.clear();
    }
  }

  Future<AuthSession> _persist(Object? data) async {
    final session = AuthSession.fromJson(readMap(data));
    if (session.access.isEmpty || session.refresh.isEmpty) {
      throw ApiException(message: 'لم يرجع الخادم توكنات صالحة.');
    }
    await _storage.save(access: session.access, refresh: session.refresh);
    return session;
  }
}

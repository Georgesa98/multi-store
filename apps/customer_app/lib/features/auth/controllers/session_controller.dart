import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/session_events.dart';
import '../../../core/storage/token_storage.dart';
import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

/// مصدر الحقيقة لحالة الجلسة في التطبيق كله.
///
/// يُسجَّل مرة واحدة في [InitialBinding] ويبقى طول عمر العملية. الشاشات تقرأ
/// منه ولا تستدعي المصادقة بنفسها.
class SessionController extends GetxController {
  SessionController(this._auth, this._storage, this._events);

  final AuthRepository _auth;
  final TokenStorage _storage;
  final SessionEvents _events;

  final currentUser = Rxn<AppUser>();
  final busy = false.obs;

  bool get isSignedIn => currentUser.value != null;

  @override
  void onInit() {
    super.onInit();
    // التوكن انتهى والـ refresh فشل: المحاور أفرغ التخزين ونادانا.
    _events.onExpired = _handleExpired;
  }

  /// يُستدعى من شاشة البداية: هل يوجد توكن صالح؟
  ///
  /// `true` يعني ادخل التطبيق، `false` يعني شاشة الدخول. أخطاء الشبكة تُرمى
  /// للأعلى ليقرر العرض إظهار «أعد المحاولة» بدل طرد المستخدم بلا سبب.
  Future<bool> restore() async {
    final access = await _storage.readAccess();
    if (access == null || access.isEmpty) return false;

    try {
      currentUser.value = await _auth.me();
      return true;
    } on ApiException catch (error) {
      if (error.isUnauthorized) {
        await _clearLocalSession();
        return false;
      }
      rethrow;
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    busy.value = true;
    try {
      final session = await _auth.login(email: email, password: password);
      currentUser.value = session.user;
    } finally {
      busy.value = false;
    }
  }

  Future<void> signUp({
    required String email,
    required String fullName,
    required String password,
    String phone = '',
  }) async {
    busy.value = true;
    try {
      final session = await _auth.register(
        email: email,
        fullName: fullName,
        password: password,
        phone: phone,
      );
      currentUser.value = session.user;
    } finally {
      busy.value = false;
    }
  }

  Future<void> signOut({bool goToLogin = true}) async {
    busy.value = true;
    try {
      await _auth.logout();
    } finally {
      currentUser.value = null;
      busy.value = false;
    }
    if (goToLogin) Get.offAllNamed(AppRoutes.login);
  }

  Future<void> reloadProfile() async {
    try {
      currentUser.value = await _auth.me();
    } on ApiException {
      // فشل تحديث الملف الشخصي لا يطرد المستخدم.
    }
  }

  void _handleExpired() {
    currentUser.value = null;
    Get.offAllNamed(AppRoutes.login);
  }

  Future<void> _clearLocalSession() async {
    await _storage.clear();
    currentUser.value = null;
  }

  /// يُمسح التوكن المحلي فقط — دون استدعاء الخادم (مثلاً عند انقطاع الشبكة).
  Future<void> abandonLocalSession() async {
    await _clearLocalSession();
  }
}

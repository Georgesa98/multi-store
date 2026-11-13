import 'api_exception.dart';

/// يحوّل أي خطأ إلى جملة عربية تصلح للعرض.
///
/// الباك اند يرسل `code` ثابتاً (قرار 43 في `backend/AGENTS.md`)، فنعتمد عليه
/// بدل نص الرسالة الإنجليزية. الرسالة الأصلية تُستخدم فقط كخطة أخيرة.
String describeApiError(Object error) {
  if (error is! ApiException) {
    return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
  }

  final seconds = error.retryAfter?.inSeconds;

  return switch (error.code) {
    'authentication_failed' ||
    'not_authenticated' =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    'account_locked' =>
      seconds != null
          ? 'تم إيقاف الحساب مؤقتاً بعد محاولات دخول فاشلة. جرّب بعد $seconds ثانية.'
          : 'تم إيقاف الحساب مؤقتاً بعد محاولات دخول فاشلة.',
    'throttled' =>
      seconds != null
          ? 'محاولات كثيرة جداً. جرّب بعد $seconds ثانية.'
          : 'محاولات كثيرة جداً. حاول بعد قليل.',
    'permission_denied' => 'لا تملك صلاحية لهذا الإجراء.',
    'not_found' => 'العنصر المطلوب غير موجود.',
    'conflict' || 'invalid_transition' => 'لا يمكن تنفيذ هذا الإجراء في الحالة الحالية.',
    'business_rule' => 'لا يمكن إتمام العملية بسبب قاعدة عمل.',
    _ => _fallback(error),
  };
}

String _fallback(ApiException error) {
  if (error.fieldErrors.isNotEmpty) {
    return error.message;
  }
  // رسالة الشبكة أو الخادم كما هي، لأنها عربية أصلاً في ApiException.
  final message = error.message.trim();
  return message.isEmpty ? 'حدث خطأ غير متوقع. حاول مرة أخرى.' : message;
}

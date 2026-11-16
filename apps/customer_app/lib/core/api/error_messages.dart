import 'api_exception.dart';

/// يحوّل أي خطأ إلى جملة عربية تصلح للعرض.
///
/// الباك اند يرسل `code` ثابتاً (قرار 43 في `backend/AGENTS.md`)، فنعتمد عليه
/// بدل نص الرسالة الإنجليزية. أخطاء الحقول وحدها تصل بشكل DRF الخام
/// `{"field": ["English message"]}` بلا `code`، فتُترجم هنا أيضاً: عرض نص
/// إنجليزي داخل واجهة عربية يخرج مقلوب الاتجاه وغير مفهوم.
String describeApiError(Object error) {
  if (error is! ApiException) {
    return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
  }

  if (error.fieldErrors.isNotEmpty) {
    return _describeFieldErrors(error.fieldErrors);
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
    'conflict' ||
    'invalid_transition' =>
      'لا يمكن تنفيذ هذا الإجراء في الحالة الحالية.',
    'business_rule' => 'لا يمكن إتمام العملية بسبب قاعدة عمل.',
    'parse_error' => 'تعذّر قراءة الاستجابة من الخادم.',
    _ => _fallback(error),
  };
}

/// أسماء الحقول كما تظهر في النموذج، لتقول الرسالة أين المشكلة.
const _fieldLabels = {
  'email': 'البريد الإلكتروني',
  'password': 'كلمة المرور',
  'full_name': 'الاسم الكامل',
  'phone': 'رقم الهاتف',
  'refresh': 'رمز الجلسة',
};

/// سطر واحد لكل حقل مرفوض. نصوص DRF معروفة ومحدودة، فنطابق أول رسالة منها.
String _describeFieldErrors(Map<String, List<String>> errors) {
  return errors.entries
      .map(
        (entry) => _fieldLine(
          entry.key,
          entry.value.isEmpty ? '' : entry.value.first,
        ),
      )
      .join('\n');
}

String _fieldLine(String field, String english) {
  final label = _fieldLabels[field] ?? field;
  final text = english.toLowerCase();

  if (text.contains('blank') || text.contains('required')) {
    return '$label مطلوب.';
  }
  if (text.contains('already exists')) {
    return field == 'email'
        ? 'هذا البريد الإلكتروني مستخدم بحساب آخر.'
        : 'هذه القيمة مستخدمة مسبقاً.';
  }
  if (text.contains('valid email')) {
    return 'شكل البريد الإلكتروني غير صحيح.';
  }
  if (text.contains('unique') || text.contains('in use')) {
    return 'هذه القيمة مستخدمة مسبقاً.';
  }
  if (text.contains('too common')) {
    return 'كلمة المرور شائعة جداً، اختر كلمة أقوى.';
  }
  if (text.contains('too similar')) {
    return 'كلمة المرور قريبة من بياناتك الشخصية، اختر غيرها.';
  }
  if (text.contains('entirely numeric')) {
    return 'كلمة المرور أرقام فقط، أضف إليها حروفاً.';
  }
  if (text.contains('too short') || text.contains('at least')) {
    return 'كلمة المرور قصيرة جداً.';
  }
  if (text.contains('valid phone') || text.contains('phone number')) {
    return 'رقم الهاتف غير صحيح.';
  }

  // لا نص مطابق: نقول أين المشكلة بلا تكرار إنجليزي غير مفهوم.
  return '$label: قيمة غير مقبولة.';
}

String _fallback(ApiException error) {
  // رسالة الشبكة أو الخادم كما هي، لأنها عربية أصلاً في ApiException.
  final message = error.message.trim();
  return message.isEmpty ? 'حدث خطأ غير متوقع. حاول مرة أخرى.' : message;
}

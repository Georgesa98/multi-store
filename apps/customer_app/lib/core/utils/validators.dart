/// تحقّق محلي من المدخلات.
///
/// الخادم هو المرجع النهائي، لكن إظهار الخطأ قبل الإرسال يوفّر رحلة شبكة
/// ويعطي رسالة عربية واضحة.
class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
  static final _digits = RegExp(r'^[0-9+\s()-]{6,32}$');

  /// Django's `MinimumLengthValidator` الافتراضي هو 8 محارف.
  static const passwordMinLength = 8;

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'البريد الإلكتروني مطلوب.';
    if (!_email.hasMatch(text)) return 'شكل البريد الإلكتروني غير صحيح.';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'كلمة المرور مطلوبة.';
    if (text.length < passwordMinLength) {
      return 'كلمة المرور يجب أن تكون $passwordMinLength محارف على الأقل.';
    }
    return null;
  }

  static String? required(String? value, String message) {
    if ((value?.trim() ?? '').isEmpty) return message;
    return null;
  }

  /// الهاتف اختياري في التسجيل، لكن إن كُتب فلا بد أن يكون شكله معقولاً.
  static String? optionalPhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!_digits.hasMatch(text)) return 'رقم الهاتف غير صحيح.';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'أعد كتابة كلمة المرور.';
    if (value != original) return 'كلمتا المرور غير متطابقتين.';
    return null;
  }
}

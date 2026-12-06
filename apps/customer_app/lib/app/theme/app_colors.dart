import 'package:flutter/material.dart';

/// الهوية البصرية للمنصّة: ثلاثة ألوان أساسية ومشتقاتها.
///
/// السماوي الكهربائي لون إشارة لا لون نص: على الأبيض تباينه 1.6:1 فقط، لذا
/// يُستخدم خلفيةً وتحديداً ومؤشراً، والنص فوقه دائماً كحلي. وحين يلزم نص
/// سماوي على خلفية بيضاء نستخدم [cyanInk] المُغمَّق.
class AppColors {
  const AppColors._();

  /// #0B1F3A — لون النص الأساسي والأزرار الرئيسية.
  static const midnight = Color(0xFF0B1F3A);

  /// #00D4FF — لون الإشارة: تحديد، مؤشر، شارة، تدرّج.
  static const cyan = Color(0xFF00D4FF);

  /// #FFFFFF — سطح الصفحة والبطاقات.
  static const white = Color(0xFFFFFFFF);

  /// سماوي مُغمَّق ليقرأ كنص أو أيقونة على الأبيض (تباين ≈ 5:1).
  static const cyanInk = Color(0xFF007C99);

  /// خلفية سماوية باهتة للبطاقات والأقراص المختارة.
  static const cyanSoft = Color(0xFFE1F8FF);

  /// خلفية الصفحة البديلة حين نحتاج تمييزاً عن الأبيض.
  static const mist = Color(0xFFF4F8FC);

  /// حدود وأسطر خفيفة.
  static const line = Color(0xFFDDE7F1);

  /// نص ثانوي: رمادي مزرق يقرأ على الأبيض (تباين ≈ 5.4:1).
  static const slate = Color(0xFF566B80);
}

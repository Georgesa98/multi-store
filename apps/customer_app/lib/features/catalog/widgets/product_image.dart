import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// صورة منتج، أو الحرف الأول منه عندما لا توجد صورة.
///
/// الخادم يرسل مساراً نسبياً إلى `/media/` وهو غير مخدوم في الإنتاج، فنطلب
/// رابطاً كاملاً فقط ونعرض بديلاً محلياً بدل أيقونة مكسورة.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    required this.initial,
    this.size = 72,
  });

  final String url;
  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      color: AppColors.cyanSoft,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
          color: AppColors.midnight,
        ),
      ),
    );
    final hasUrl = url.startsWith('http://') || url.startsWith('https://');

    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.2),
      child: SizedBox(
        width: size,
        height: size,
        child: hasUrl
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : fallback,
              )
            : fallback,
      ),
    );
  }
}

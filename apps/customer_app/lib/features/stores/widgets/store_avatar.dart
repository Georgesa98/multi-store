import 'package:flutter/material.dart';

import '../models/store_public.dart';

/// شعار المتجر، أو الحرف الأول منه عندما لا يوجد شعار.
///
/// الصور تُطلب من `/media/` على الخادم، وهي غير مضمونة الوجود، لذلك لكل صورة
/// بديل محلي بدل أيقونة مكسورة.
class StoreAvatar extends StatelessWidget {
  const StoreAvatar({super.key, required this.store, this.size = 52});

  final StorePublic store;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Container(
      width: size,
      height: size,
      color: scheme.primaryContainer,
      alignment: Alignment.center,
      child: Text(
        store.initial,
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
          color: scheme.onPrimaryContainer,
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.28),
      child: SizedBox(
        width: size,
        height: size,
        child: store.hasLogo
            ? Image.network(
                store.logo,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              )
            : fallback,
      ),
    );
  }
}

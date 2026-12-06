import 'dart:math';

/// مفتاح لمرة واحدة لنداء الدفع — يعيد الخادم نفس المجموعة عند إعادة الإرسال.
String newIdempotencyKey() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${DateTime.now().millisecondsSinceEpoch}-$hex';
}
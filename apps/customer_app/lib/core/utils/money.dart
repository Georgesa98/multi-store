/// يعرض مبلغاً كما يصل من الـ API نصاً، مثل `125000.00`، دون تحويله إلى double.
String formatMoney(String raw, {String currency = 'ل.س'}) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '—';

  final negative = trimmed.startsWith('-');
  final unsigned = negative ? trimmed.substring(1) : trimmed;
  final pieces = unsigned.split('.');
  final wholeDigits = pieces.first.replaceAll(RegExp(r'[^0-9]'), '');
  if (wholeDigits.isEmpty) return '$trimmed $currency';

  final whole = StringBuffer();
  for (var i = 0; i < wholeDigits.length; i++) {
    if (i > 0 && (wholeDigits.length - i) % 3 == 0) {
      whole.write(',');
    }
    whole.write(wholeDigits[i]);
  }

  final fraction = pieces.length > 1
      ? pieces[1].replaceAll(RegExp(r'[^0-9]'), '').padRight(2, '0')
      : '00';
  final decimals = fraction.length >= 2
      ? fraction.substring(0, 2)
      : fraction.padRight(2, '0');
  final sign = negative ? '-' : '';
  return '$sign$whole.$decimals $currency';
}

/// رمز العملة كما يصل من الخادم (`SYP`) إلى ما يُكتب بعد المبلغ.
///
/// الخادم يرسل رمزاً تقنياً؛ عرض `SYP` بجانب رقم عربي يبدو كنص إنجليزي سائب.
String currencyLabel(String code) {
  switch (code.trim().toUpperCase()) {
    case 'SYP':
      return 'ل.س';
    case 'USD':
      return r'$';
    default:
      final normalized = code.trim();
      return normalized.isEmpty ? 'ل.س' : normalized;
  }
}

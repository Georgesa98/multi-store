import 'package:customer_app/core/utils/media_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolveMediaUrl يحوّل مسار media النسبي', () {
    expect(
      hasResolvableMediaUrl('/media/catalog/x.png'),
      isTrue,
    );
    expect(
      resolveMediaUrl('/media/catalog/x.png'),
      contains('/media/catalog/x.png'),
    );
  });

  test('resolveMediaUrl يترك الرابط الكامل كما هو', () {
    const absolute = 'https://cdn.example/media/a.png';
    expect(resolveMediaUrl(absolute), absolute);
  });
}
import 'package:customer_app/features/auth/models/app_user.dart';
import 'package:customer_app/features/stores/models/store_public.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StorePublic', () {
    test('يقرأ الحقول كما يرسلها الباك اند', () {
      final store = StorePublic.fromJson({
        'id': '3f0c...',
        'slug': 'pizza-house',
        'name': 'بيت البيتزا',
        'description': 'بيتزا على الحطب',
        'address_text': 'شارع الحمرا',
        'logo': null,
        'cover': '',
        'lat': '33.510000',
        'lng': '36.290000',
        'currency': 'SYP',
        'is_open': true,
      });

      expect(store.slug, 'pizza-house');
      expect(store.name, 'بيت البيتزا');
      expect(store.isOpen, isTrue);
      expect(store.logo, isEmpty);
      expect(store.lat, 33.51);
      expect(store.lng, 36.29);
      expect(store.initial, 'ب');
    });

    test('العنوان الناقص لا يرمي استثناء', () {
      final store = StorePublic.fromJson({'id': '1', 'slug': 's', 'name': 'n'});
      expect(store.isOpen, isFalse);
      expect(store.currency, 'SYP');
      expect(store.hasLogo, isFalse);
    });

    test('hasLogo يتطلب عنواناً كاملاً لا مساراً نسبياً', () {
      final relative = StorePublic.fromJson({
        'id': '1',
        'slug': 's',
        'name': 'n',
        'logo': 'media/logos/s.png',
      });
      final absolute = StorePublic.fromJson({
        'id': '2',
        'slug': 's2',
        'name': 'n2',
        'logo': 'https://host/media/logos/s.png',
      });

      expect(relative.hasLogo, isFalse);
      expect(absolute.hasLogo, isTrue);
    });
  });

  group('OpeningHours', () {
    test('يختصر الوقت ويسمّي اليوم', () {
      final hours = OpeningHours.fromJson({
        'weekday': 0,
        'open_time': '09:00:00',
        'close_time': '17:30:00',
        'is_closed': false,
      });

      expect(hours.weekdayName, 'الاثنين');
      expect(hours.label, '09:00 — 17:30');
    });

    test('يعرض مغلق عندما is_closed', () {
      final hours = OpeningHours.fromJson({
        'weekday': 4,
        'open_time': '00:00:00',
        'close_time': '00:00:00',
        'is_closed': true,
      });

      expect(hours.weekdayName, 'الجمعة');
      expect(hours.label, 'مغلق');
    });
  });

  group('StoreDetail', () {
    test('يفك تفاصيل المتجر مع الشركات', () {
      final detail = StoreDetail.fromJson({
        'id': '1',
        'slug': 's',
        'name': 'متجر',
        'is_open': true,
        'phone': '0999',
        'opening_hours': [
          {
            'weekday': 1,
            'open_time': '10:00:00',
            'close_time': '22:00:00',
            'is_closed': false,
          },
        ],
        'delivery_companies': [
          {'id': 'c1', 'slug': 'fast', 'name': 'توصيل سريع'},
        ],
      });

      expect(detail.phone, '0999');
      expect(detail.openingHours, hasLength(1));
      expect(detail.deliveryCompanies.single.name, 'توصيل سريع');
    });
  });

  group('AppUser', () {
    test('الاسم الكامل يتقدّم على البريد في العرض', () {
      final user = AppUser.fromJson({
        'id': '1',
        'email': 'a@b.com',
        'full_name': 'سامر علي',
        'phone': '0999',
        'role': 'customer',
        'is_active': true,
      });

      expect(user.displayName, 'سامر علي');
      expect(user.roleLabel, 'عميل');
      expect(user.initials, 'سع');
    });

    test('البريد بديل عندما يكون الاسم فارغاً', () {
      final user = AppUser.fromJson({
        'id': '1',
        'email': 'a@b.com',
        'full_name': '',
        'role': 'customer',
      });

      expect(user.displayName, 'a@b.com');
    });
  });
}

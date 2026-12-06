import '../../../core/utils/json_read.dart';

/// متجر كما يظهر في قائمة التصفّح `GET /stores/`.
class StorePublic {
  const StorePublic({
    required this.id,
    required this.slug,
    required this.name,
    required this.description,
    required this.addressText,
    required this.logo,
    required this.cover,
    required this.currency,
    required this.isOpen,
    this.lat,
    this.lng,
  });

  final String id;
  final String slug;
  final String name;
  final String description;
  final String addressText;
  final String logo;
  final String cover;
  final String currency;
  final bool isOpen;
  final double? lat;
  final double? lng;

  String get initial => name.trim().isEmpty ? '؟' : name.trim().substring(0, 1);

  /// لا نطلب إلا عنواناً كاملاً. الخادم قد يرسل مساراً نسبياً، و`/media/`
  /// غير مخدوم في الإنتاج بعد، فالشعار البديل أصدق من أيقونة مكسورة.
  bool get hasLogo => logo.startsWith('http://') || logo.startsWith('https://');

  factory StorePublic.fromJson(Map<String, dynamic> json) {
    return StorePublic(
      id: readString(json['id']),
      slug: readString(json['slug']),
      name: readString(json['name']),
      description: readString(json['description']),
      addressText: readString(json['address_text']),
      logo: readNullableString(json['logo']) ?? '',
      cover: readNullableString(json['cover']) ?? '',
      currency: readString(json['currency'], fallback: 'SYP'),
      isOpen: readBool(json['is_open']),
      lat: readNullableDouble(json['lat']),
      lng: readNullableDouble(json['lng']),
    );
  }
}

/// ساعة عمل واحدة. `weekday` من 0 (الاثنين) إلى 6 (الأحد).
class OpeningHours {
  const OpeningHours({
    required this.weekday,
    required this.openTime,
    required this.closeTime,
    required this.isClosed,
  });

  final int weekday;
  final String openTime;
  final String closeTime;
  final bool isClosed;

  static const _names = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  String get weekdayName =>
      weekday >= 0 && weekday < _names.length ? _names[weekday] : '—';

  /// `09:00:00` → `09:00`.
  String get label {
    if (isClosed) return 'مغلق';
    return '${_short(openTime)} — ${_short(closeTime)}';
  }

  static String _short(String time) {
    final parts = time.split(':');
    if (parts.length < 2) return time;
    return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
  }

  factory OpeningHours.fromJson(Map<String, dynamic> json) {
    return OpeningHours(
      weekday: readInt(json['weekday']),
      openTime: readString(json['open_time']),
      closeTime: readString(json['close_time']),
      isClosed: readBool(json['is_closed']),
    );
  }
}

/// شركة توصيل متعاقدة مع المتجر، كما يعلنها `GET /stores/{slug}/`.
class PublicCompany {
  const PublicCompany({required this.id, required this.slug, required this.name});

  final String id;
  final String slug;
  final String name;

  factory PublicCompany.fromJson(Map<String, dynamic> json) {
    return PublicCompany(
      id: readString(json['id']),
      slug: readString(json['slug']),
      name: readString(json['name']),
    );
  }
}

/// صفحة المتجر: نفس بيانات القائمة + الهاتف وساعات العمل والشركات.
class StoreDetail {
  const StoreDetail({
    required this.store,
    required this.phone,
    required this.openingHours,
    required this.deliveryCompanies,
  });

  final StorePublic store;
  final String phone;
  final List<OpeningHours> openingHours;
  final List<PublicCompany> deliveryCompanies;

  factory StoreDetail.fromJson(Map<String, dynamic> json) {
    return StoreDetail(
      store: StorePublic.fromJson(json),
      phone: readString(json['phone']),
      openingHours: readMapList(json['opening_hours'])
          .map(OpeningHours.fromJson)
          .toList(),
      deliveryCompanies: readMapList(json['delivery_companies'])
          .map(PublicCompany.fromJson)
          .toList(),
    );
  }
}

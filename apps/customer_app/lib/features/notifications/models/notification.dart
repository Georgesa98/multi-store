import '../../../core/utils/json_read.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.data,
    required this.readAt,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final String? readAt;
  final String createdAt;

  bool get isUnread => readAt == null || readAt!.isEmpty;

  String? get orderId {
    final id = data['order_id'];
    if (id == null) return null;
    final text = id.toString().trim();
    return text.isEmpty ? null : text;
  }

  String get displayBody => localizeNotificationBody(type, body);

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    Map<String, dynamic> data = const {};
    if (rawData is Map) {
      data = Map<String, dynamic>.from(rawData);
    }

    return AppNotification(
      id: readString(json['id']),
      type: readString(json['type']),
      title: readString(json['title']),
      body: readString(json['body']),
      data: data,
      readAt: readNullableString(json['read_at']),
      createdAt: readString(json['created_at']),
    );
  }
}

/// ترجمة بسيطة لنصوص الإشعار القادمة من الخادم (إنجليزي) عند الإمكان.
String localizeNotificationBody(String type, String body) {
  if (body.trim().isEmpty) return body;
  if (type != 'order_update') return body;

  final received = RegExp(
    r'^Order (\S+) at (.+) was received\.$',
  ).firstMatch(body);
  if (received != null) {
    final number = received.group(1)!;
    final store = received.group(2)!;
    return 'تم استلام طلبك $number من $store.';
  }

  if (body.startsWith('Order ')) {
    return body
        .replaceFirst('Order ', 'طلب ')
        .replaceFirst(' is now ', ' أصبح الآن ')
        .replaceAll('cancelled', 'ملغى')
        .replaceAll('delivered', 'مُسلَّم')
        .replaceAll('out for delivery', 'في الطريق إليك')
        .replaceAll('confirmed', 'مؤكَّد')
        .replaceAll('preparing', 'قيد التحضير');
  }
  return body;
}
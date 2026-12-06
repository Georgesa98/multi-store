import '../../../core/utils/json_read.dart';

/// نتيجة `POST /stores/{slug}/delivery-quote/`.
class DeliveryQuote {
  const DeliveryQuote({
    required this.companyId,
    required this.companyName,
    required this.zoneId,
    required this.zoneName,
    required this.fee,
    required this.minOrderTotal,
    required this.etaMinutes,
    required this.currency,
  });

  final String companyId;
  final String companyName;
  final String zoneId;
  final String zoneName;
  final String fee;
  final String minOrderTotal;
  final int etaMinutes;
  final String currency;

  factory DeliveryQuote.fromJson(Map<String, dynamic> json) {
    return DeliveryQuote(
      companyId: readString(json['company_id']),
      companyName: readString(json['company_name']),
      zoneId: readString(json['zone_id']),
      zoneName: readString(json['zone_name']),
      fee: readString(json['fee']),
      minOrderTotal: readString(json['min_order_total']),
      etaMinutes: readInt(json['eta_minutes']),
      currency: readString(json['currency'], fallback: 'SYP'),
    );
  }
}
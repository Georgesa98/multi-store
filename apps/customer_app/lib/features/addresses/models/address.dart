import '../../../core/utils/json_read.dart';

/// عنوان توصيل محفوظ للعميل.
class CustomerAddress {
  const CustomerAddress({
    required this.id,
    required this.label,
    required this.line1,
    required this.line2,
    required this.city,
    required this.notes,
    required this.lat,
    required this.lng,
    required this.isDefault,
  });

  final String id;
  final String label;
  final String line1;
  final String line2;
  final String city;
  final String notes;
  final String? lat;
  final String? lng;
  final bool isDefault;

  bool get hasCoordinates {
    final la = lat?.trim();
    final ln = lng?.trim();
    return la != null && la.isNotEmpty && ln != null && ln.isNotEmpty;
  }

  String get title =>
      label.trim().isEmpty ? line1.trim() : label.trim();

  String get subtitle {
    final parts = <String>[
      if (line1.trim().isNotEmpty) line1.trim(),
      if (city.trim().isNotEmpty) city.trim(),
    ];
    return parts.join('، ');
  }

  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    return CustomerAddress(
      id: readString(json['id']),
      label: readString(json['label']),
      line1: readString(json['line1']),
      line2: readString(json['line2']),
      city: readString(json['city']),
      notes: readString(json['notes']),
      lat: readNullableString(json['lat']),
      lng: readNullableString(json['lng']),
      isDefault: readBool(json['is_default']),
    );
  }

  Map<String, dynamic> toRequest({bool? isDefault}) {
    return {
      'label': label,
      'line1': line1,
      'line2': line2,
      'city': city,
      'notes': notes,
      if (lat?.isNotEmpty == true) 'lat': lat,
      if (lng?.isNotEmpty == true) 'lng': lng,
      if (isDefault != null) 'is_default': isDefault,
    };
  }
}
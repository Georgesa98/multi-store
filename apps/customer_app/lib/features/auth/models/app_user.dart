import '../../../core/utils/json_read.dart';

/// الحساب كما يرجع من `GET /auth/me/`.
class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phone,
    required this.role,
    required this.isActive,
  });

  final String id;
  final String email;
  final String fullName;
  final String phone;
  final String role;
  final bool isActive;

  /// الاسم للعرض: الاسم الكامل إن وُجد، وإلا البريد.
  String get displayName => fullName.trim().isNotEmpty ? fullName : email;

  String get initials {
    final name = displayName.trim();
    if (name.isEmpty) return '؟';
    final parts = name.split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
    return parts.take(2).map((part) => part.substring(0, 1)).join();
  }

  String get roleLabel => switch (role) {
    'super_admin' => 'مدير المنصّة',
    'store_admin' => 'مدير متجر',
    'store_staff' => 'موظف متجر',
    'delivery_admin' => 'مدير شركة توصيل',
    'delivery_staff' => 'موظف شركة توصيل',
    'courier' => 'مندوب توصيل',
    _ => 'عميل',
  };

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: readString(json['id']),
      email: readString(json['email']),
      fullName: readString(json['full_name']),
      phone: readString(json['phone']),
      role: readString(json['role']),
      isActive: readBool(json['is_active'], fallback: true),
    );
  }
}

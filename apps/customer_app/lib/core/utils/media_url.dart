import '../constants/api_constants.dart';

/// يحوّل مسار `/media/...` أو `media/...` إلى عنوان كامل على نفس مضيف الـ API.
String resolveMediaUrl(String? raw) {
  if (raw == null) return '';
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  final base = ApiConstants.baseUrl;
  final origin = base.replaceFirst(RegExp(r'/api/v1/?$'), '');
  final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
  return '$origin$path';
}

bool hasResolvableMediaUrl(String? raw) {
  final url = resolveMediaUrl(raw);
  return url.startsWith('http://') || url.startsWith('https://');
}
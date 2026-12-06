/// صفحة من قائمة الـ API.
///
/// قوائم التصفح تحمل `count`. قوائم السجل (الطلبات والإشعارات) تستخدم
/// مؤشراً `cursor` ولا تعيد `count`.
class PageResult<T> {
  const PageResult({
    required this.results,
    this.count,
    this.next,
    this.previous,
  });

  final List<T> results;
  final int? count;
  final String? next;
  final String? previous;

  bool get hasMore => next != null && next!.isNotEmpty;

  /// رقم الصفحة التالية لقوائم `?page=`.
  int? get nextPage => _queryInt(next, 'page');

  /// مؤشر الصفحة التالية لقوائم `?cursor=`.
  String? get nextCursor => _query(next, 'cursor');

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) parse,
  ) {
    final raw = json['results'];
    final results = <T>[];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map) {
          results.add(parse(Map<String, dynamic>.from(item)));
        }
      }
    }
    return PageResult(
      count: json['count'] is int ? json['count'] as int : null,
      next: json['next'] as String?,
      previous: json['previous'] as String?,
      results: results,
    );
  }

  static String? _query(String? url, String name) {
    if (url == null || url.isEmpty) return null;
    final value = Uri.parse(url).queryParameters[name];
    if (value == null || value.isEmpty) return null;
    return value;
  }

  static int? _queryInt(String? url, String name) =>
      int.tryParse(_query(url, name) ?? '');
}

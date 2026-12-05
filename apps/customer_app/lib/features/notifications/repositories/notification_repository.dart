import '../../../core/api/api_client.dart';
import '../../../core/api/pagination.dart';
import '../../../core/constants/api_constants.dart';
import '../models/notification.dart';

class NotificationRepository {
  NotificationRepository(this._api);

  final ApiClient _api;

  Future<PageResult<AppNotification>> list({
    String? cursor,
    int pageSize = 20,
    bool unreadOnly = false,
  }) {
    return _api.getPage<AppNotification>(
      ApiConstants.notificationsPath,
      query: {
        if (cursor != null) 'cursor': cursor,
        'page_size': pageSize,
        if (unreadOnly) 'unread': 'true',
      },
      parse: AppNotification.fromJson,
    );
  }

  Future<void> markRead(String id) {
    return _api.post(ApiConstants.notificationReadPath(id));
  }

  Future<void> markAllRead() {
    return _api.post(ApiConstants.notificationsReadAllPath);
  }

  /// لا يعيد الخادم `count` على قوائم المؤشر؛ نعدّ ما حمّلنا ونحدّ العرض عند 99+.
  Future<int> unreadBadgeCount({int pageSize = 50}) async {
    final page = await list(unreadOnly: true, pageSize: pageSize);
    var count = page.results.length;
    if (page.hasMore && count >= pageSize) return 99;
    return count;
  }
}
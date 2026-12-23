import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import 'notification_models.dart';

class NotificationService {
  const NotificationService(this._client);

  static const pageSize = 20;

  final ApiClient _client;

  Future<NotificationsPage> page({int? beforeId, int limit = pageSize}) async =>
      NotificationsPage.fromJson(
        await _client.get(
          ApiEndpoints.notifications,
          query: {'limit': limit, 'before_id': ?beforeId},
        ),
      );

  Future<int> markAllRead() async =>
      JsonReader.of(
        await _client.post(ApiEndpoints.notificationsRead, body: {'all': true}),
      ).integerOrNull('unread_count') ??
      0;
}

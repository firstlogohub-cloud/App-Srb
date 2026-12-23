import '../../../core/network/api_response.dart';

enum NotificationKind {
  bookingConfirmed,
  bookingRejected,
  bookingReminder,
  packageConfirmed,
  packageRejected,
  other;

  static NotificationKind parse(String value) => switch (value) {
    'booking_confirmed' => bookingConfirmed,
    'booking_rejected' => bookingRejected,
    'booking_reminder' => bookingReminder,
    'package_confirmed' => packageConfirmed,
    'package_rejected' => packageRejected,
    _ => other,
  };

  bool get isBooking =>
      this == bookingConfirmed ||
      this == bookingRejected ||
      this == bookingReminder;

  bool get isPackage => this == packageConfirmed || this == packageRejected;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.ref,
    required this.linkId,
    required this.salonName,
    required this.createdAt,
    required this.read,
  });

  factory AppNotification.fromJson(JsonReader json) => AppNotification(
    id: json.integer('id'),
    kind: NotificationKind.parse(json.text('type')),
    title: json.text('title'),
    body: json.text('body'),
    ref: json.text('ref'),
    linkId: json.integerOrNull('link_id'),
    salonName: json.text('salon_name'),
    createdAt: json.dateTime('created_at'),
    read: json.booleanOrNull('read') ?? true,
  );

  final int id;
  final NotificationKind kind;
  final String title;
  final String body;
  final String ref;
  final int? linkId;
  final String salonName;
  final DateTime createdAt;
  final bool read;
}

class NotificationsPage {
  const NotificationsPage({
    required this.unreadCount,
    required this.items,
    required this.nextBeforeId,
  });

  factory NotificationsPage.fromJson(Object? json) {
    final reader = JsonReader.of(json);
    return NotificationsPage(
      unreadCount: reader.integerOrNull('unread_count') ?? 0,
      items: ResultsResponse.fromJson(json, AppNotification.fromJson).results,
      nextBeforeId: reader.integerOrNull('next_before_id'),
    );
  }

  final int unreadCount;
  final List<AppNotification> items;
  final int? nextBeforeId;
}

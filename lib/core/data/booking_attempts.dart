import 'dart:convert';

import '../../features/bookings/data/booking_models.dart';
import '../network/api_exception.dart';
import '../storage/secure_storage_service.dart';
import '../utils/idempotency_key.dart';

const _settleTime = Duration(minutes: 2);

bool _isSettling(DateTime sentAt) =>
    DateTime.now().difference(sentAt).abs() < _settleTime;

class BookingAttempt {
  const BookingAttempt({
    required this.key,
    required this.linkId,
    required this.serviceIds,
    required this.start,
    required this.employeeId,
    required this.sentAt,
    this.ref,
  });

  factory BookingAttempt.create(int linkId, CreateBookingRequest request) =>
      BookingAttempt(
        key: newIdempotencyKey(),
        linkId: linkId,
        serviceIds: [...request.serviceIds]..sort(),
        start: request.start,
        employeeId: request.employeeId,
        sentAt: DateTime.now(),
      );

  static BookingAttempt? fromJson(Object? json) {
    if (json case {
      'key': final String key,
      'link_id': final int linkId,
      'service_ids': final List<dynamic> services,
      'start': final String start,
      'employee_id': final int? employeeId,
    }) {
      final at = DateTime.tryParse(start);
      if (at == null) return null;
      return BookingAttempt(
        key: key,
        linkId: linkId,
        serviceIds: services.whereType<int>().toList(),
        start: at,
        employeeId: employeeId,
        sentAt: _sentAt(json),
        ref: switch (json) {
          {'ref': final String ref} => ref,
          _ => null,
        },
      );
    }
    return null;
  }

  final String key;
  final int linkId;
  final List<int> serviceIds;
  final DateTime start;
  final int? employeeId;
  final DateTime sentAt;
  final String? ref;

  bool get isOver =>
      start.isBefore(DateTime.now().subtract(const Duration(days: 1)));

  bool get isSettling => ref == null && _isSettling(sentAt);

  BookingAttempt _copy({DateTime? sentAt, String? ref}) => BookingAttempt(
    key: key,
    linkId: linkId,
    serviceIds: serviceIds,
    start: start,
    employeeId: employeeId,
    sentAt: sentAt ?? this.sentAt,
    ref: ref ?? this.ref,
  );

  BookingAttempt resent() => _copy(sentAt: DateTime.now());

  BookingAttempt received(String ref) => _copy(ref: ref);

  bool sameRequest(BookingAttempt other) =>
      _sameVisit(other.linkId, other.start, other.serviceIds) &&
      employeeId == other.employeeId;

  bool matches(BookingDto booking) =>
      booking.ref == ref || _sameBooking(booking);

  bool _sameBooking(BookingDto booking) =>
      ref == null &&
      booking.fromApp != false &&
      (employeeId == null || booking.employee?.id == employeeId) &&
      _sameVisit(booking.linkId, booking.start, [
        for (final s in booking.services) s.id,
      ]);

  bool _sameVisit(int link, DateTime at, List<int> services) =>
      link == linkId &&
      at == start &&
      services.length == serviceIds.length &&
      services.toSet().containsAll(serviceIds);

  Map<String, dynamic> toJson() => {
    'key': key,
    'link_id': linkId,
    'service_ids': serviceIds,
    'start': start.toIso8601String(),
    'employee_id': employeeId,
    'sent_at': sentAt.toIso8601String(),
    'ref': ?ref,
  };
}

class RescheduleAttempt {
  const RescheduleAttempt({
    required this.start,
    required this.employeeId,
    required this.sentAt,
  });

  factory RescheduleAttempt.create(RescheduleRequest request) =>
      RescheduleAttempt(
        start: request.start,
        employeeId: request.employeeId,
        sentAt: DateTime.now(),
      );

  static RescheduleAttempt? tryParse(String? source) {
    if (_decode(source) case {
      'start': final String start,
      'employee_id': final int? employeeId,
    }) {
      final at = DateTime.tryParse(start);
      if (at == null) return null;
      return RescheduleAttempt(
        start: at,
        employeeId: employeeId,
        sentAt: _sentAt(_decode(source)),
      );
    }
    return null;
  }

  final DateTime start;
  final int? employeeId;
  final DateTime sentAt;

  bool get isOver =>
      start.isBefore(DateTime.now().subtract(const Duration(days: 1)));

  bool get isSettling => _isSettling(sentAt);

  bool sameRequest(RescheduleAttempt other) =>
      start == other.start && employeeId == other.employeeId;

  bool isAppliedTo(BookingDto booking) =>
      start == booking.start &&
      (employeeId == null || booking.employee?.id == employeeId);

  String toJson() => jsonEncode({
    'start': start.toIso8601String(),
    'employee_id': employeeId,
    'sent_at': sentAt.toIso8601String(),
  });
}

Object? _decode(String? source) {
  if (source == null) return null;
  try {
    return jsonDecode(source);
  } on FormatException {
    return null;
  }
}

DateTime _sentAt(Object? json) {
  if (json case {'sent_at': final String value}) {
    return DateTime.tryParse(value) ?? DateTime.now();
  }
  return DateTime.now();
}

class AttemptNotSaved extends ApiException {
  const AttemptNotSaved() : super(ApiFailureKind.conflict);
}

class BookingAttempts {
  BookingAttempts(this._storage);

  final KeyValueStorage _storage;
  final Map<String, String> _memory = {};

  String _booking(int customerId) =>
      '${StorageKeys.bookingAttempt}_$customerId';

  String _reschedule(int customerId, String ref) =>
      '${StorageKeys.rescheduleAttempt}_${customerId}_$ref';

  Future<List<BookingAttempt>> bookings(int customerId) async {
    final source = await _read(_booking(customerId));
    if (source == null) return const [];
    final json = _decode(source);
    final entries = json is List ? json : [json];
    final attempts = <BookingAttempt>[];
    for (final entry in entries) {
      final attempt = BookingAttempt.fromJson(entry);
      if (attempt == null) throw const AttemptNotSaved();
      if (!attempt.isOver) attempts.add(attempt);
    }
    return attempts;
  }

  Future<RescheduleAttempt?> reschedule(int customerId, String ref) async {
    final name = _reschedule(customerId, ref);
    final attempt = RescheduleAttempt.tryParse(await _read(name));
    if (attempt == null || !attempt.isOver) return attempt;
    await _clear(name);
    return null;
  }

  Future<void> saveBooking(int customerId, BookingAttempt attempt) async {
    final others = await _others(customerId, attempt);
    await _saveBookings(customerId, [...others, attempt]);
  }

  Future<void> clearBooking(int customerId, BookingAttempt attempt) async {
    final others = await _others(customerId, attempt);
    if (others.isEmpty) return _clear(_booking(customerId));
    await _saveBookings(customerId, others);
  }

  Future<List<BookingAttempt>> _others(
    int customerId,
    BookingAttempt attempt,
  ) async => [
    for (final other in await bookings(customerId))
      if (other.key != attempt.key) other,
  ];

  Future<void> _saveBookings(int customerId, List<BookingAttempt> attempts) =>
      _save(
        _booking(customerId),
        jsonEncode([for (final attempt in attempts) attempt.toJson()]),
      );

  Future<void> saveReschedule(
    int customerId,
    String ref,
    RescheduleAttempt attempt,
  ) => _save(_reschedule(customerId, ref), attempt.toJson());

  Future<void> clearReschedule(int customerId, String ref) =>
      _clear(_reschedule(customerId, ref));

  Future<String?> _read(String name) async {
    try {
      return _memory[name] ?? await _storage.readOrThrow(name);
    } on Exception {
      throw const AttemptNotSaved();
    }
  }

  Future<void> _save(String name, String value) async {
    try {
      await _storage.write(name, value);
      _memory[name] = value;
    } on Exception {
      throw const AttemptNotSaved();
    }
  }

  Future<void> _clear(String name) async {
    _memory.remove(name);
    try {
      await _storage.delete(name);
    } on Exception {
      return;
    }
  }
}

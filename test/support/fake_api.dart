import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:srb_customer_app/core/config/app_config.dart';
import 'package:srb_customer_app/core/data/app_services.dart';
import 'package:srb_customer_app/core/storage/secure_storage_service.dart';

const testConfig = AppConfig(
  environment: AppEnvironment.production,
  baseUrl: 'https://api.test/api/customer/v1/',
);

class FakeResponse {
  const FakeResponse(this.status, this.body);

  factory FakeResponse.error(int status, String code, [String message = '']) =>
      FakeResponse(status, {'code': code, 'message': message, 'details': {}});

  final int status;
  final Object body;
}

typedef FakeHandler = Object Function(RequestOptions request);

class FakeApi implements HttpClientAdapter {
  FakeApi({this.branchCount = 1});

  final int branchCount;
  final List<RequestOptions> requests = [];
  final Map<String, FakeHandler> overrides = {};
  final List<Map<String, dynamic>> bookings = [];
  String access = 'access-1';
  String refresh = 'refresh-1';
  String name = 'Mohammed Alotaibi';
  String email = '';
  String city = '';
  String? birthDate;
  String phone = '966500000001';
  bool notificationsEnabled = true;
  bool whatsappReminders = true;
  final extraPackages = <Map<String, dynamic>>[];
  Map<String, dynamic>? nextPackageBooking;
  final notifications = <Map<String, dynamic>>[];

  static Map<String, dynamic> notification(
    int id,
    String type,
    String ref, {
    bool read = false,
  }) => {
    'id': id,
    'type': type,
    'title': type == 'booking_confirmed'
        ? 'Booking confirmed'
        : 'Package confirmed',
    'body': 'Rukn Salon - ${date(2)} 12:30',
    'ref': ref,
    'link_id': 6,
    'salon_name': 'Rukn Salon',
    'created_at': '${date(0)}T09:00:00',
    'read': read,
  };
  int _tokens = 1;
  bool loyaltyEnabled = false;
  final List<Map<String, dynamic>> packageRequests = [];
  Map<String, dynamic> contact = {
    'phone': '966112345671',
    'phone_url': 'tel:+966112345671',
    'whatsapp': '966511111111',
    'whatsapp_url': 'https://wa.me/966511111111',
    'latitude': 24.7,
    'longitude': 46.7,
    'map_url': 'https://www.google.com/maps?q=24.7,46.7',
    'logo_url': '',
  };

  Map<String, dynamic> addPackageRequest({
    String status = 'pending',
    String method = 'salon',
  }) {
    final request = <String, dynamic>{
      'id': packageRequests.length + 1,
      'link_id': 6,
      'salon_name': 'Rukn Salon',
      'package_id': 1,
      'package_name': 'Groom Package',
      'price': '150.00',
      'payment_method': method,
      'status': status,
      'created_at': '${date(0)}T10:00:00',
      'decided_at': status == 'pending' ? null : '${date(0)}T11:00:00',
    };
    packageRequests.insert(0, request);
    return request;
  }

  List<Map<String, dynamic>>? workingHours;

  static const loyaltyAccount = {
    'link_id': 6,
    'salon_name': 'Rukn Salon',
    'program_name': 'SRB Rewards',
    'points': 535,
    'lifetime_points': 600,
    'visits': 7,
    'tier': {'id': 6, 'name': 'Silver', 'minimum_points': 500},
    'next_tier': {'id': 7, 'name': 'Gold', 'minimum_points': 1500},
    'expires': false,
    'progress': {'remaining': 965, 'measure': 535, 'percent': 3},
    'earn_rule': {'spend_amount': 1.0, 'points': 1},
    'redeem_rule': {'points': 100, 'amount': 10.0, 'reward_name': 'SAR 10 off'},
    'balance_value': 50.0,
  };

  static String _resource(RequestOptions r) {
    if (!r.path.endsWith('/')) {
      throw StateError('Path must end with a slash: ${r.path}');
    }
    return r.path.substring(0, r.path.length - 1);
  }

  static String _key(RequestOptions r) => '${r.method} ${_resource(r)}';

  Iterable<RequestOptions> calls(String key) =>
      requests.where((r) => _key(r) == key);

  List<Map<String, dynamic>> get branches => [
    for (var i = 0; i < branchCount; i++)
      {
        'link_id': 6 + i,
        'salon_name': i == 0 ? 'Rukn Salon' : 'Seer Salon',
        'branch_name': 'Nuzha Branch',
        'area': 'Nuzha',
      },
  ];

  Map<String, dynamic> get profile => {
    'id': 5,
    'phone': phone,
    'name': name,
    'language': 'en',
    'email': email,
    'city': city,
    'birth_date': birthDate,
    'notifications_enabled': notificationsEnabled,
    'whatsapp_reminders': whatsappReminders,
  };

  static String date(int offset) {
    final n = DateTime.now();
    final d = DateTime(n.year, n.month, n.day + offset);
    String two(int v) => '$v'.padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)}';
  }

  static Map<String, dynamic> booking(
    String ref, {
    String status = 'pending',
    int day = 2,
    String start = '12:30',
    bool canCancel = true,
    bool canReschedule = true,
    Map<String, dynamic>? package,
  }) => {
    'ref': ref,
    'link_id': int.parse(ref.split('-').first),
    'salon_name': 'Rukn Salon',
    'date': date(day),
    'start_time': start,
    'end_time': '12:40',
    'duration_minutes': 10,
    'employee': {'id': 3, 'name': 'Ahmed'},
    'services': [
      {'id': 34, 'name': 'Haircut', 'price': '21.74'},
    ],
    'total_price': '21.74',
    'status': status,
    'can_cancel': canCancel,
    'can_reschedule': canReschedule,
    'free_cancel_until': '${date(day - 1)}T12:30',
    'from_app': true,
    'reschedule_count': 0,
    'rating': null,
    'can_rate': status == 'completed',
    'rating_reward_points': 0,
    'from_package': package != null,
    'package': package,
  };

  static const ratingOptions = {
    'positive': {
      'title': 'What did you like?',
      'tags': [
        {'code': 'service', 'label': 'Service'},
        {'code': 'cleanliness', 'label': 'Cleanliness'},
      ],
    },
    'improve': {
      'title': 'What can we improve?',
      'tags': [
        {'code': 'service', 'label': 'Service'},
        {'code': 'waiting', 'label': 'Waiting time'},
      ],
    },
    'max_comment': 500,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final override = overrides[_key(options)];
    final result = override?.call(options) ?? _route(options);
    final response = result is FakeResponse
        ? result
        : FakeResponse(200, result);
    return ResponseBody.fromString(
      jsonEncode(response.body),
      response.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  Object _route(RequestOptions r) {
    switch (_key(r)) {
      case 'POST auth/otp/request':
        return {'expires_in': 300, 'resend_after': 60};
      case 'POST auth/otp/verify':
        if ((r.data as Map)['code'] != '123456') {
          return FakeResponse.error(400, 'otp_invalid', 'Wrong code.');
        }
        return {
          'access': access,
          'refresh': refresh,
          'customer': profile,
          'branches': branches,
        };
      case 'POST auth/token/refresh':
        if ((r.data as Map)['refresh'] != refresh) {
          return FakeResponse.error(401, 'invalid_token');
        }
        _tokens++;
        access = 'access-$_tokens';
        refresh = 'refresh-$_tokens';
        return {'access': access, 'refresh': refresh};
    }
    if (r.headers['Authorization'] == null) {
      return FakeResponse.error(401, 'not_authenticated');
    }
    if (r.headers['Authorization'] != 'Bearer $access') {
      return FakeResponse.error(401, 'invalid_token');
    }
    final p = _resource(r).split('/');
    switch ((r.method, p)) {
      case ('POST', ['auth', 'logout']) || ('POST', ['devices']):
        return {'ok': true};
      case ('GET', ['me']):
        return profile;
      case ('PATCH', ['me']):
        final body = r.data as Map;
        name = body['name'] as String? ?? name;
        email = body['email'] as String? ?? email;
        city = body['city'] as String? ?? city;
        birthDate = body['birth_date'] as String? ?? birthDate;
        notificationsEnabled =
            body['notifications_enabled'] as bool? ?? notificationsEnabled;
        whatsappReminders =
            body['whatsapp_reminders'] as bool? ?? whatsappReminders;
        return profile;
      case ('POST', ['me', 'phone', 'request']):
        return {'expires_in': 300, 'resend_after': 60};
      case ('POST', ['me', 'phone', 'verify']):
        final body = r.data as Map;
        if (body['code'] != '123456') {
          return FakeResponse.error(400, 'otp_invalid', 'Wrong code.');
        }
        phone = '966${(body['phone'] as String).substring(1)}';
        return profile;
      case ('GET', ['branches']):
        return {'results': branches};
      case ('GET', ['branches', final id]):
        return {
          ...branches.firstWhere((b) => '${b['link_id']}' == id),
          'city': 'Riyadh',
          'street': '',
          'address': '',
          'description': '',
          ...contact,
          'cancel_free_hours': 24,
          'working_hours': ?workingHours,
        };
      case ('GET', ['branches', _, 'services']):
        return {
          'results': [
            {
              'id': 34,
              'name': 'Haircut',
              'price': '21.74',
              'duration_minutes': 10,
            },
            {
              'id': 33,
              'name': 'Beard trim',
              'price': '20.00',
              'duration_minutes': 15,
            },
          ],
        };
      case ('GET', ['branches', _, 'employees']):
        return {
          'results': [
            {'id': 3, 'name': 'Ahmed'},
          ],
        };
      case ('GET', ['branches', _, 'quote']):
        return {
          'services': <Object>[],
          'duration_minutes': 10,
          'total_price': '21.74',
        };
      case ('GET', ['branches', _, 'availability']):
        final day = r.queryParameters['date'];
        return {
          'date': day,
          'duration_minutes': 10,
          'total_price': '21.74',
          'slots': [
            {
              'time': '${day}T12:30',
              'employee_ids': [3, 56],
            },
            {
              'time': '${day}T18:00',
              'employee_ids': [3],
            },
          ],
        };
      case ('POST', ['branches', final id, 'bookings']):
        final data = r.data as Map;
        final created = booking('$id-${42 + bookings.length}')
          ..['date'] = data['date']
          ..['start_time'] = data['start'];
        bookings.add(created);
        return FakeResponse(201, created);
      case ('GET', ['branches', _, 'packages']):
        return {
          'results': [
            {
              'id': 1,
              'name': 'Groom Package',
              'description': '',
              'kind': 'visit',
              'price': '150.00',
              'original_total': '200.00',
              'saving': '50.00',
              'validity_days': 0,
              'total_sessions': 4,
              'items': [
                {'service_id': 34, 'name': 'Haircut', 'sessions': 2},
              ],
            },
          ],
        };
      case ('POST', ['branches', _, 'packages', _, 'request']):
        if (packageRequests.any((x) => x['status'] == 'pending')) {
          return FakeResponse.error(
            409,
            'package_request_exists',
            'You already have a pending request.',
          );
        }
        return FakeResponse(
          201,
          addPackageRequest(
            method: (r.data as Map)['payment_method'] as String,
          ),
        );
      case ('GET', ['package-requests']):
        return {'results': packageRequests};
      case ('POST', ['package-requests', final id, 'cancel']):
        final request = packageRequests.firstWhere((x) => '${x['id']}' == id);
        if (request['status'] != 'pending') {
          return FakeResponse.error(
            409,
            'request_not_pending',
            'This request is no longer pending.',
          );
        }
        return request..['status'] = 'cancelled';
      case ('GET', ['bookings']):
        const past = {'cancelled', 'rejected', 'completed'};
        final wantPast = r.queryParameters['scope'] == 'past';
        return {
          'results': bookings
              .where((b) => past.contains(b['status']) == wantPast)
              .toList(),
        };
      case ('GET', ['ratings', 'options']):
        return ratingOptions;
      case ('GET', ['ratings', 'pending']):
        return {
          'results': bookings.where((b) => b['can_rate'] == true).toList(),
        };
      case ('POST', ['bookings', final ref, 'rating']):
        final b = bookings.firstWhere((b) => b['ref'] == ref);
        if (b['rating'] != null) {
          return FakeResponse.error(409, 'already_rated', 'Already rated.');
        }
        final data = r.data as Map;
        final reward = b['rating_reward_points'];
        b['can_rate'] = false;
        b['rating'] = {
          'stars': data['stars'],
          'tags': data['tags'] ?? <Object>[],
          'comment': data['comment'] ?? '',
          'points_awarded': reward,
          'rated_at': '2026-12-17T17:30:14',
        };
        return FakeResponse(201, {
          'rating': b['rating'],
          'points_awarded': reward,
          'balance': 545,
        });
      case ('GET', ['bookings', final ref]):
        return bookings.firstWhere((b) => b['ref'] == ref);
      case ('GET', ['bookings', final ref, 'cancel-preview']):
        return {
          'ref': ref,
          'free_cancel': false,
          'free_cancel_until': '2026-12-04T12:30',
          'cancel_free_hours': 24,
        };
      case ('POST', ['bookings', final ref, 'cancel']):
        final b = bookings.firstWhere((b) => b['ref'] == ref);
        b['status'] = 'cancelled';
        b['can_cancel'] = false;
        b['can_reschedule'] = false;
        return {...b, 'late_cancel': true};
      case ('POST', ['bookings', final ref, 'reschedule']):
        final b = bookings.firstWhere((b) => b['ref'] == ref);
        final data = r.data as Map;
        b['date'] = data['date'];
        b['start_time'] = data['start'];
        b['status'] = 'pending';
        return b;
      case ('GET', ['loyalty']):
        return {
          'results': [if (loyaltyEnabled) loyaltyAccount],
          'total_points': loyaltyEnabled ? 535 : 0,
        };
      case ('GET', ['branches', _, 'loyalty']):
        if (!loyaltyEnabled) return {'enabled': false};
        return {
          ...loyaltyAccount,
          'enabled': true,
          'tiers': [
            {'id': 6, 'name': 'Silver', 'minimum_points': 500},
            {'id': 7, 'name': 'Gold', 'minimum_points': 1500},
          ],
        };
      case ('GET', ['branches', _, 'loyalty', 'history']):
        final offset = r.queryParameters['offset'] as int;
        return {
          'count': 2,
          'next_offset': offset == 0 ? 1 : null,
          'results': [
            {
              'id': 734 - offset,
              'type': offset == 0 ? 'earn' : 'redeem',
              'label': offset == 0 ? 'Earned' : 'Redeemed',
              'points': offset == 0 ? 130 : -50,
              'balance_after': offset == 0 ? 535 : 405,
              'reason': '',
              'branch_name': 'Nuzha Branch',
              'order_id': 1223578,
              'created_at': '2026-11-30T19:40:30',
              'expires_at': null,
            },
          ],
        };
      case ('GET', ['notifications']):
        final limit = int.parse('${r.queryParameters['limit'] ?? 20}');
        return {
          'unread_count': notifications.where((n) => n['read'] != true).length,
          'results': notifications.take(limit).toList(),
          'next_before_id': null,
        };
      case ('POST', ['notifications', 'read']):
        for (final n in notifications) {
          n['read'] = true;
        }
        return {'unread_count': 0};
      case ('GET', ['my-packages']):
        return {
          'results': [
            {
              'id': '6-9',
              'link_id': 6,
              'salon_name': 'Rukn Salon',
              'name': 'Hair Ten',
              'kind': 'sessions',
              'status': 'active',
              'purchased_at': '2026-11-20',
              'expires_at': null,
              'total_sessions': 10,
              'remaining_sessions': 7,
              'items': [
                {
                  'service_id': 34,
                  'name': 'Haircut',
                  'total': 10,
                  'used': 3,
                  'remaining': 7,
                },
              ],
              'next_booking': nextPackageBooking,
              'price': '250.00',
            },
            ...extraPackages,
          ],
        };
    }
    return FakeResponse.error(404, 'not_found');
  }

  @override
  void close({bool force = false}) {}
}

AppServices fakeServices(FakeApi api, [MemoryStorage? storage]) =>
    AppServices.create(
      config: testConfig,
      storage: storage ?? MemoryStorage(),
      languageCode: () => 'en',
      adapter: api,
    );

import '../../../core/data/models/package_request.dart';
import '../../../core/data/models/subscription.dart';
import '../../../core/network/api_response.dart';

abstract final class PackageRequestDto {
  static PackageRequest fromJson(JsonReader json) => PackageRequest(
    id: json.integer('id'),
    salonId: json.integer('link_id'),
    packageId: json.integer('package_id'),
    name: json.text('package_name'),
    price: json.decimal('price'),
    status: parseStatus(json.string('status')),
    createdAt: json.dateTime('created_at'),
    decidedAt: json.dateTimeOrNull('decided_at'),
  );

  static PackageRequestStatus parseStatus(String value) => switch (value) {
    'pending' => PackageRequestStatus.pending,
    'done' => PackageRequestStatus.done,
    'rejected' => PackageRequestStatus.rejected,
    'cancelled' => PackageRequestStatus.cancelled,
    _ => PackageRequestStatus.unknown,
  };

  static Map<String, dynamic> body(PaymentMethod method) => {
    'payment_method': switch (method) {
      PaymentMethod.salon => 'salon',
      PaymentMethod.online => 'online',
    },
  };
}

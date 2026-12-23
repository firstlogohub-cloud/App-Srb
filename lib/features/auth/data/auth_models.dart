import '../../../core/network/api_exception.dart';
import '../../../core/network/api_response.dart';
import '../../../core/storage/session_manager.dart';
import '../../account/data/profile_models.dart';
import '../../salons/data/branch_models.dart';

class OtpRequest {
  const OtpRequest({required this.countryCode, required this.phone});

  final String countryCode;
  final String phone;

  Map<String, dynamic> toJson() => {
    'country_code': countryCode,
    'phone': phone,
  };
}

class OtpTicket {
  const OtpTicket({
    required this.expiresIn,
    required this.resendAfter,
    this.devCode,
  });

  factory OtpTicket.fromJson(JsonReader json) => OtpTicket(
    expiresIn: json.integer('expires_in'),
    resendAfter: json.integer('resend_after'),
    devCode: _devCode(json),
  );

  static String? _devCode(JsonReader json) {
    try {
      final code = json.stringOrNull('dev_code');
      return code != null && RegExp(r'^\d{6}$').hasMatch(code) ? code : null;
    } on ApiException {
      return null;
    }
  }

  final int expiresIn;
  final int resendAfter;
  final String? devCode;
}

class OtpVerifyRequest {
  const OtpVerifyRequest({
    required this.otp,
    required this.code,
    this.language,
  });

  final OtpRequest otp;
  final String code;
  final String? language;

  Map<String, dynamic> toJson() => {
    ...otp.toJson(),
    'code': code,
    'language': ?language,
  };
}

class AuthSession {
  const AuthSession({
    required this.tokens,
    required this.customer,
    required this.branches,
  });

  factory AuthSession.fromJson(JsonReader json) => AuthSession(
    tokens: AuthTokens(
      access: json.string('access'),
      refresh: json.string('refresh'),
    ),
    customer: switch (json.objectOrNull('customer')) {
      null => null,
      final customer => ProfileDto.fromJson(customer),
    },
    branches: json.has('branches') ? _branches(json) : null,
  );

  static List<BranchDto> _branches(JsonReader json) {
    final (branches, unreadable) = json.readableList(
      'branches',
      BranchDto.fromJson,
    );
    if (branches.isEmpty && unreadable > 0) {
      throw const ApiException.unexpectedFormat();
    }
    return branches;
  }

  final AuthTokens tokens;
  final ProfileDto? customer;
  final List<BranchDto>? branches;
}

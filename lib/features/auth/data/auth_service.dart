import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/api_response.dart';
import '../../../core/storage/session_manager.dart';
import '../../../core/network/api_exception.dart';
import 'auth_models.dart';

enum LogoutOutcome { confirmed, sessionAlreadyEnded, unconfirmed }

class LogoutResult {
  const LogoutResult(this.outcome, {this.localCleared = true});

  final LogoutOutcome outcome;
  final bool localCleared;
}

class AuthService {
  const AuthService(this._client, this._session);

  final ApiClient _client;
  final SessionManager _session;

  Future<OtpTicket> requestOtp(OtpRequest request) async => OtpTicket.fromJson(
    JsonReader.of(
      await _client.post(
        ApiEndpoints.otpRequest,
        body: request.toJson(),
        anonymous: true,
      ),
    ),
  );

  Future<AuthSession> verifyOtp(OtpVerifyRequest request) async {
    final session = AuthSession.fromJson(
      JsonReader.of(
        await _client.post(
          ApiEndpoints.otpVerify,
          body: request.toJson(),
          anonymous: true,
        ),
      ),
    );
    await _session.save(session.tokens);
    return session;
  }

  Future<LogoutResult> logout() async {
    final tokens = _session.tokens;
    if (tokens == null) {
      return const LogoutResult(LogoutOutcome.sessionAlreadyEnded);
    }
    final exchange = _client.pendingExchange;
    final (cleared, outcome) = await (
      _session.clear(),
      _endServerSession(tokens, exchange),
    ).wait;
    return LogoutResult(outcome, localCleared: cleared);
  }

  Future<LogoutOutcome> _endServerSession(
    AuthTokens tokens,
    Future<AuthTokens>? exchange,
  ) async {
    var current = tokens;
    var refreshed = false;
    if (exchange != null) {
      try {
        current = await exchange;
        refreshed = true;
      } on ApiException catch (e) {
        return _failedExchange(e);
      }
    }
    try {
      return await _sendLogout(current);
    } on ApiException catch (e) {
      if (refreshed || e.code != ApiErrorCode.invalidToken) {
        return LogoutOutcome.unconfirmed;
      }
    }
    try {
      current = await _client.exchange(current);
    } on ApiException catch (e) {
      return _failedExchange(e);
    }
    try {
      return await _sendLogout(current);
    } on ApiException {
      return LogoutOutcome.unconfirmed;
    }
  }

  LogoutOutcome _failedExchange(ApiException error) =>
      error.code == ApiErrorCode.invalidToken
      ? LogoutOutcome.sessionAlreadyEnded
      : LogoutOutcome.unconfirmed;

  Future<LogoutOutcome> _sendLogout(AuthTokens tokens) async {
    final json = JsonReader.of(
      await _client.post(
        ApiEndpoints.logout,
        body: {'refresh': tokens.refresh},
        headers: {'Authorization': 'Bearer ${tokens.access}'},
        anonymous: true,
      ),
    );
    return json.boolean('ok')
        ? LogoutOutcome.confirmed
        : LogoutOutcome.unconfirmed;
  }
}

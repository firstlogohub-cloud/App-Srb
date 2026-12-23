import '../../../core/network/api_response.dart';

class LoyaltyTier {
  const LoyaltyTier({required this.id, required this.name});

  factory LoyaltyTier.fromJson(JsonReader json) =>
      LoyaltyTier(id: json.integer('id'), name: json.text('name'));

  static LoyaltyTier? orNull(JsonReader? json) =>
      json == null ? null : LoyaltyTier.fromJson(json);

  final int id;
  final String name;
}

class LoyaltyProgress {
  const LoyaltyProgress({required this.remaining});

  factory LoyaltyProgress.fromJson(JsonReader json) =>
      LoyaltyProgress(remaining: json.integerOrNull('remaining'));

  final int? remaining;
}

class EarnRule {
  const EarnRule({required this.spendAmount, required this.points});

  static EarnRule? orNull(JsonReader? json) => switch (json) {
    null => null,
    final json => switch ((
      json.decimalOrNull('spend_amount'),
      json.integerOrNull('points'),
    )) {
      (final amount?, final points?) when amount > 0 && points > 0 => EarnRule(
        spendAmount: amount,
        points: points,
      ),
      _ => null,
    },
  };

  final double spendAmount;
  final int points;
}

class RedeemRule {
  const RedeemRule({required this.points, required this.amount});

  static RedeemRule? orNull(JsonReader? json) => switch (json) {
    null => null,
    final json => switch ((
      json.integerOrNull('points'),
      json.decimalOrNull('amount'),
    )) {
      (final points?, final amount?) when points > 0 && amount > 0 =>
        RedeemRule(points: points, amount: amount),
      _ => null,
    },
  };

  final int points;
  final double amount;

  double valueOf(int balance) => (balance ~/ points) * amount;
}

class LoyaltyAccount {
  const LoyaltyAccount({
    required this.linkId,
    required this.points,
    required this.tier,
    required this.nextTier,
    required this.progress,
    this.earnRule,
    this.redeemRule,
    this.balanceValue,
  });

  static LoyaltyAccount? fromDetails(JsonReader json) =>
      json.boolean('enabled') ? LoyaltyAccount.fromJson(json) : null;

  factory LoyaltyAccount.fromJson(JsonReader json) => LoyaltyAccount(
    linkId: json.integer('link_id'),
    points: json.integer('points'),
    tier: LoyaltyTier.orNull(json.objectOrNull('tier')),
    nextTier: LoyaltyTier.orNull(json.objectOrNull('next_tier')),
    progress: switch (json.objectOrNull('progress')) {
      null => null,
      final progress => LoyaltyProgress.fromJson(progress),
    },
    earnRule: EarnRule.orNull(json.objectOrNull('earn_rule')),
    redeemRule: RedeemRule.orNull(json.objectOrNull('redeem_rule')),
    balanceValue: json.decimalOrNull('balance_value'),
  );

  LoyaltyAccount withPoints(int points) => LoyaltyAccount(
    linkId: linkId,
    points: points,
    tier: tier,
    nextTier: nextTier,
    progress: progress,
    earnRule: earnRule,
    redeemRule: redeemRule,
    balanceValue: redeemRule?.valueOf(points) ?? balanceValue,
  );

  final int linkId;
  final int points;
  final LoyaltyTier? tier;
  final LoyaltyTier? nextTier;
  final LoyaltyProgress? progress;
  final EarnRule? earnRule;
  final RedeemRule? redeemRule;
  final double? balanceValue;
}

class LoyaltyEntry {
  const LoyaltyEntry({
    required this.id,
    required this.label,
    required this.points,
    required this.orderId,
    required this.createdAt,
    required this.expiresAt,
  });

  factory LoyaltyEntry.fromJson(JsonReader json) => LoyaltyEntry(
    id: json.integer('id'),
    label: json.text('label'),
    points: json.integer('points'),
    orderId: json.integerOrNull('order_id'),
    createdAt: json.dateTime('created_at'),
    expiresAt: json.dateTimeOrNull('expires_at'),
  );

  final int id;
  final String label;
  final int points;
  final int? orderId;
  final DateTime createdAt;
  final DateTime? expiresAt;
}

class LoyaltyHistoryPage {
  const LoyaltyHistoryPage({
    required this.entries,
    required this.nextOffset,
    required this.isComplete,
  });

  factory LoyaltyHistoryPage.fromJson(Object? json) {
    final page = ResultsResponse.fromJson(json, LoyaltyEntry.fromJson);
    return LoyaltyHistoryPage(
      entries: page.results,
      nextOffset: JsonReader.of(json).integerOrNull('next_offset'),
      isComplete: page.isComplete,
    );
  }

  final List<LoyaltyEntry> entries;
  final int? nextOffset;
  final bool isComplete;
}

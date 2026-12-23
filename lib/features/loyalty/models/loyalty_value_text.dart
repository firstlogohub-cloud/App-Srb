import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/formatters.dart';
import '../data/loyalty_models.dart';

String loyaltyWorthText(
  LoyaltyAccount? account,
  AppStrings t,
  AppFormatters fmt,
) => switch (account?.balanceValue) {
  final value? => t.ptsWorthOf(v: fmt.money(value)),
  null => t.ptsWorth,
};

String loyaltyRuleText(
  LoyaltyAccount? account,
  AppStrings t,
  AppFormatters fmt,
) => [
  if (account?.earnRule case final earn?)
    t.ptsEarnRule(
      a: fmt.money(earn.spendAmount),
      p: t.pointsCount(earn.points),
    ),
  if (account?.redeemRule case final redeem?)
    t.ptsRedeemRule(p: fmt.points(redeem.points), a: fmt.money(redeem.amount)),
].join(' · ');

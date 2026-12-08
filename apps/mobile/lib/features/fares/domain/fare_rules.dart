import 'package:smartride_api/smartride_api.dart';

/// Mirrors the backend (app/domain/billing/fare.py): more than 30 % off the baseline is flagged for review.
const flagDeviation = 0.30;
const minFare = 50;
const bumpChips = [50, 100, 150];

bool isFlagged(int amount, int marketFair) => marketFair > 0 && (amount - marketFair).abs() / marketFair > flagDeviation;

/// Signed percent from the baseline, e.g. "+40%" or "-12%".
String deviationLabel(int amount, int marketFair) {
  final p = ((amount - marketFair) / marketFair * 100).round();
  return p == 0 ? 'at the fair price' : '${p > 0 ? '+' : ''}$p% vs fair price';
}

/// Slider bounds: from the minimum fare to 60 % above the top of the fair range, rounded to 10.
(int, int) sliderRange(FareSession f) => (minFare, ((f.fairHighPkr * 1.6) / 10).round() * 10);

/// The other side's last amount that the caller could accept, if any.
int? acceptable(FareSession f) {
  final mine = f.role == FareSessionRoleEnum.rider ? FareBidByEnum.rider : FareBidByEnum.driver;
  for (final b in f.bids.reversed) {
    if (b.action == FareBidActionEnum.offer || b.action == FareBidActionEnum.counter) {
      return b.by == mine ? null : b.amountPkr;
    }
  }
  return null;
}

bool myTurn(FareSession f) =>
    f.status == FareSessionStatusEnum.open &&
    ((f.turn == FareSessionTurnEnum.rider && f.role == FareSessionRoleEnum.rider) ||
        (f.turn == FareSessionTurnEnum.driver && f.role == FareSessionRoleEnum.driver));

String bidLine(FareBid b, FareSession f) {
  final who = (b.by == FareBidByEnum.rider) == (f.role == FareSessionRoleEnum.rider) ? 'You' : f.with_;
  final amt = b.amountPkr == null ? '' : ' PKR ${b.amountPkr}';
  return switch (b.action) {
    FareBidActionEnum.offer => '$who offered$amt',
    FareBidActionEnum.counter => '$who countered with$amt',
    FareBidActionEnum.accept => '$who accepted$amt',
    FareBidActionEnum.baseline => '$who let the fair price stand (PKR ${b.amountPkr})',
    FareBidActionEnum.reject => '$who declined; the ride goes back to matching',
    _ => '$who ${b.action.name}$amt',
  };
}

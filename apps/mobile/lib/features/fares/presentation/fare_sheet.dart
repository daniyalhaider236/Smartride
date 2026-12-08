import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../commute/data/commute_repository.dart';
import '../data/fare_repository.dart';
import '../domain/fare_rules.dart';

/// Fare negotiation (Task-2.6; FR09-01/02, UC09, TC-09 steps 1-3): the fuel baseline and fair range come first,
/// then the rider offers and the driver accepts, counters or declines. Either side may let the fair price stand.
/// Answers arrive by push; while the sheet is open and it is the other side's turn it also refreshes every 10 s.
class FareSheet extends ConsumerStatefulWidget {
  const FareSheet({super.key, this.rideId, this.fareId}) : assert(rideId != null || fareId != null);
  final String? rideId;
  final String? fareId;

  static Future<void> open(BuildContext context, {String? rideId, String? fareId}) {
    final theme = Theme.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.radiusSheet))),
      builder: (_) => Theme(data: theme, child: FareSheet(rideId: rideId, fareId: fareId)),
    );
  }

  @override
  ConsumerState<FareSheet> createState() => _FareSheetState();
}

class _FareSheetState extends ConsumerState<FareSheet> {
  FareSession? _fare;
  String? _error;
  String? _busy;
  int _amount = 0;
  Timer? _poll;

  FareRepository get _repo => ref.read(fareRepositoryProvider);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final f = widget.fareId != null ? await _repo.get(widget.fareId!) : await _repo.forRide(widget.rideId!);
      if (mounted) _show(f, resetAmount: _fare == null || myTurn(f) != myTurn(_fare!));
    } on ApiFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  void _show(FareSession f, {bool resetAmount = true}) {
    setState(() {
      _fare = f;
      _error = null;
      if (resetAmount) _amount = acceptable(f) ?? f.agreedPkr ?? f.marketFairPkr;
    });
    _poll?.cancel();
    if (f.status == FareSessionStatusEnum.open && !myTurn(f)) {
      _poll = Timer.periodic(const Duration(seconds: 10), (_) async {
        try {
          final n = await _repo.get(f.id);
          if (mounted && (n.bids.length != _fare?.bids.length || n.status != _fare?.status)) _show(n);
        } on ApiFailure {
          // Keep the last view; push or the next tick will catch up.
        }
      });
    }
  }

  Future<void> _act(String action, {int? amount}) async {
    setState(() => _busy = action);
    try {
      final f = await _repo.act(_fare!.id, action, amount: amount);
      _show(f);
      ref.invalidate(openFaresProvider);
      if (f.status != FareSessionStatusEnum.open) {
        ref.invalidate(ridesProvider);
        ref.invalidate(walletProvider);
      }
    } on ApiFailure catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      await _load();
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final f = _fare;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          Tokens.spaceXl, Tokens.spaceLg, Tokens.spaceXl, Tokens.spaceXl + MediaQuery.viewInsetsOf(context).bottom),
      child: f == null
          ? SizedBox(
              height: 200,
              child: Center(
                  child: _error == null ? const CircularProgressIndicator() : Text(_error!, style: t.bodyMedium)))
          : SingleChildScrollView(child: _body(context, f)),
    );
  }

  Widget _body(BuildContext context, FareSession f) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final rider = f.role == FareSessionRoleEnum.rider;
    final accept = acceptable(f);
    final turn = myTurn(f);
    final (lo, hi) = sliderRange(f);
    final when = '${f.leg == Leg.outbound ? 'Pickup' : 'Return'} ${f.pickupTime}';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Text(rider ? 'Fare with ${f.with_}, your driver' : 'Fare with ${f.with_}', style: t.titleLarge),
      const SizedBox(height: Tokens.spaceXs),
      Text('$when · ${f.distanceKm.toStringAsFixed(1)} km', style: t.bodySmall!.copyWith(color: c.textMuted)),
      const SizedBox(height: Tokens.spaceLg),
      // Step 1: the baseline before any bid.
      Container(
        padding: const EdgeInsets.all(Tokens.spaceLg),
        decoration: BoxDecoration(
          border: Border.all(color: c.border),
          borderRadius: BorderRadius.circular(Tokens.radiusInner),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Row(label: 'Base fuel cost', value: 'PKR ${f.fuelCostPkr}'),
          _Row(label: 'Fair range', value: 'PKR ${f.fairLowPkr}-${f.fairHighPkr}'),
          _Row(label: 'Fair price', value: 'PKR ${f.marketFairPkr}', strong: true),
          const SizedBox(height: Tokens.spaceMd),
          FairRangeBar(min: lo, max: hi, low: f.fairLowPkr, high: f.fairHighPkr, value: turn ? _amount : null),
        ]),
      ),
      const SizedBox(height: Tokens.spaceLg),
      if (f.status == FareSessionStatusEnum.agreed)
        _Note(
            ok: true,
            text: 'Agreed: PKR ${f.agreedPkr}. '
                '${rider ? 'Pay ${f.with_} in cash' : '${f.with_} pays you in cash'} at the end of the week; see Wallet.')
      else if (f.status == FareSessionStatusEnum.rejected)
        _Note(ok: false, text: rider
            ? '${f.with_} declined. Your ride goes back to tonight\'s matching.'
            : 'You declined. The ride goes back to matching.')
      else if (turn) ...[
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('PKR $_amount', style: t.headlineSmall),
          const SizedBox(width: Tokens.spaceSm),
          Expanded(child: Text(deviationLabel(_amount, f.marketFairPkr), style: t.bodySmall)),
        ]),
        Slider(
          value: _amount.clamp(lo, hi).toDouble(),
          min: lo.toDouble(),
          max: hi.toDouble(),
          divisions: (hi - lo) ~/ 10,
          label: 'PKR $_amount',
          onChanged: _busy != null ? null : (v) => setState(() => _amount = v.round()),
        ),
        Wrap(spacing: Tokens.spaceSm, children: [
          for (final b in bumpChips)
            ActionChip(
              label: Text('+$b'),
              onPressed: _busy != null ? null : () => setState(() => _amount = (f.marketFairPkr + b).clamp(lo, hi)),
            ),
        ]),
        if (isFlagged(_amount, f.marketFairPkr)) ...[
          const SizedBox(height: Tokens.spaceSm),
          _Note(ok: false, text: 'More than 30% from the fair price. SmartRide will flag this bid for review.'),
        ],
        const SizedBox(height: Tokens.spaceLg),
        if (accept != null) ...[
          AppButton(
              label: 'Accept PKR $accept',
              icon: Icons.check_rounded,
              loading: _busy == 'accept',
              onPressed: _busy == null ? () => _act('accept') : null),
          const SizedBox(height: Tokens.spaceSm),
        ],
        AppButton(
          label: '${rider ? 'Offer' : 'Counter with'} PKR $_amount',
          variant: accept != null ? AppButtonVariant.secondary : AppButtonVariant.primary,
          loading: _busy == (rider ? 'offer' : 'counter'),
          onPressed: _busy == null ? () => _act(rider ? 'offer' : 'counter', amount: _amount) : null,
        ),
        if (!rider) ...[
          const SizedBox(height: Tokens.spaceSm),
          AppButton(
              label: 'Decline this rider',
              variant: AppButtonVariant.secondary,
              loading: _busy == 'reject',
              onPressed: _busy == null ? () => _act('reject') : null),
        ],
      ] else
        _Note(ok: true, text: 'Waiting for ${f.with_} to answer. We will notify you.'),
      if (f.status == FareSessionStatusEnum.open)
        TextButton(
          onPressed: _busy == null ? () => _act('baseline') : null,
          child: Text('Agree at the fair price (PKR ${f.marketFairPkr})'),
        ),
      if (f.bids.isNotEmpty) ...[
        const SizedBox(height: Tokens.spaceMd),
        Text('History', style: t.titleSmall),
        const SizedBox(height: Tokens.spaceXs),
        for (final b in f.bids)
          Padding(
            padding: const EdgeInsets.only(bottom: Tokens.spaceXs),
            child: Row(children: [
              Expanded(child: Text(bidLine(b, f), style: t.bodySmall)),
              if (b.flagged) Icon(Icons.flag_outlined, size: 16, color: c.warningText, semanticLabel: 'Flagged'),
            ]),
          ),
      ],
    ]);
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.strong = false});
  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final style = strong ? t.titleMedium : t.bodyMedium;
    return Padding(
      padding: const EdgeInsets.only(bottom: Tokens.spaceXs),
      child: Row(children: [Expanded(child: Text(label, style: style)), Text(value, style: style)]),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.ok, required this.text});
  final bool ok;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(Tokens.spaceMd),
      decoration: BoxDecoration(
        color: ok ? c.successSurface : c.warningSurface,
        borderRadius: BorderRadius.circular(Tokens.radiusInner),
      ),
      child: Text(text,
          style: Theme.of(context).textTheme.bodySmall!.copyWith(color: ok ? c.successText : c.warningText)),
    );
  }
}

/// The fair range as a band on a track, with the current amount as a marker (FR09-01 "visual fair price range").
class FairRangeBar extends StatelessWidget {
  const FairRangeBar(
      {super.key, required this.min, required this.max, required this.low, required this.high, this.value});
  final int min;
  final int max;
  final int low;
  final int high;
  final int? value;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    double at(int v) => ((v - min) / (max - min)).clamp(0.0, 1.0);
    return Semantics(
      label: 'Fair range PKR $low to $high${value == null ? '' : ', your amount PKR $value'}',
      child: SizedBox(
        height: 18,
        child: LayoutBuilder(builder: (_, box) {
          final w = box.maxWidth;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned(
                left: 0, right: 0, top: 6, height: 6,
                child: DecoratedBox(
                    decoration: BoxDecoration(color: c.border, borderRadius: BorderRadius.circular(Tokens.radiusPill)))),
            Positioned(
                left: w * at(low), width: w * (at(high) - at(low)), top: 6, height: 6,
                child: DecoratedBox(
                    decoration:
                        BoxDecoration(color: c.successText, borderRadius: BorderRadius.circular(Tokens.radiusPill)))),
            if (value != null)
              Positioned(
                  left: w * at(value!) - 2, width: 4, top: 0, height: 18,
                  child: DecoratedBox(
                      decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(2)))),
          ]);
        }),
      ),
    );
  }
}

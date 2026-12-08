import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../data/rating_repository.dart';

/// Rides the user chose to skip rating in this session (UC14 alternative flow: skipping never blocks anything).
final skippedRatingsProvider = StateProvider<Set<String>>((ref) => const {});

String _when(PendingRating p) =>
    '${p.leg == Leg.outbound ? 'Morning' : 'Evening'} ride${p.pickupTime == null ? '' : ', pickup ${p.pickupTime}'}';

/// Prompts for the rides still waiting for the user's rating (FR14-01). Shows nothing when there are none.
class PendingRatingsSection extends ConsumerWidget {
  const PendingRatingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skipped = ref.watch(skippedRatingsProvider);
    final list = (ref.watch(pendingRatingsProvider).valueOrNull ?? const <PendingRating>[])
        .where((p) => !skipped.contains(p.rideId))
        .toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final p in list) ...[
        RatePromptCard(pending: p),
        const SizedBox(height: Tokens.spaceLg),
      ],
    ]);
  }
}

class RatePromptCard extends ConsumerWidget {
  const RatePromptCard({super.key, required this.pending});
  final PendingRating pending;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final driver = pending.raterRole == PendingRatingRaterRoleEnum.driver;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(Icons.star_outline_rounded),
          const SizedBox(width: Tokens.spaceSm),
          Expanded(child: Text(driver ? 'Rate ${pending.with_}' : 'How was your ride with ${pending.with_}?',
              style: t.titleMedium)),
        ]),
        const SizedBox(height: Tokens.spaceXs),
        Text('${_when(pending)}. Ratings keep matching fair for everyone.', style: t.bodySmall),
        const SizedBox(height: Tokens.spaceMd),
        AppButton(label: 'Rate', onPressed: () => RatingSheet.open(context, pending)),
        TextButton(
          onPressed: () => ref.read(skippedRatingsProvider.notifier).update((s) => {...s, pending.rideId}),
          child: const Text('Skip'),
        ),
      ]),
    );
  }
}

/// Five stars and tags for one ride (FR14-01, UC14 step 1). One rating per ride; it cannot be changed later.
class RatingSheet extends ConsumerStatefulWidget {
  const RatingSheet({super.key, required this.pending});
  final PendingRating pending;

  static Future<void> open(BuildContext context, PendingRating pending) {
    final theme = Theme.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Tokens.radiusSheet))),
      builder: (_) => Theme(data: theme, child: RatingSheet(pending: pending)),
    );
  }

  @override
  ConsumerState<RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends ConsumerState<RatingSheet> {
  int _stars = 0;
  final _tags = <String>{};
  bool _busy = false;

  Future<void> _send() async {
    setState(() => _busy = true);
    final p = widget.pending;
    try {
      await ref.read(ratingRepositoryProvider).rate(
          p.rideId, _stars, [for (final t in p.tags) if (_tags.contains(t.key)) t.key]);
      ref.invalidate(pendingRatingsProvider);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thanks for rating.')));
      }
    } on ApiFailure catch (f) {
      ref.invalidate(pendingRatingsProvider);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final p = widget.pending;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceLg, Tokens.spaceXl, Tokens.spaceXl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text('Rate ${p.with_}', style: t.titleLarge),
        const SizedBox(height: Tokens.spaceXs),
        Text(_when(p), style: t.bodySmall!.copyWith(color: c.textMuted)),
        const SizedBox(height: Tokens.spaceLg),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
              iconSize: 40,
              tooltip: '$i star${i == 1 ? '' : 's'}',
              onPressed: _busy ? null : () => setState(() => _stars = i),
              icon: Icon(i <= _stars ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: i <= _stars ? c.warningText : c.textMuted),
            ),
        ]),
        const SizedBox(height: Tokens.spaceMd),
        Wrap(spacing: Tokens.spaceSm, runSpacing: Tokens.spaceSm, children: [
          for (final tag in p.tags)
            FilterChip(
              label: Text(tag.label),
              selected: _tags.contains(tag.key),
              onSelected: _busy
                  ? null
                  : (on) => setState(() => on ? _tags.add(tag.key) : _tags.remove(tag.key)),
            ),
        ]),
        const SizedBox(height: Tokens.spaceXl),
        AppButton(
          label: _stars == 0 ? 'Choose stars' : 'Send rating',
          loading: _busy,
          onPressed: _stars == 0 || _busy ? null : _send,
        ),
      ]),
    );
  }
}

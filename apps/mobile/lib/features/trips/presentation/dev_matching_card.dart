import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../commute/data/commute_repository.dart';
import '../data/trip_repository.dart';

/// Debug builds only: run matching now instead of waiting for 10:15 PM (demo trigger, decision H-5).
class DevMatchingCard extends ConsumerStatefulWidget {
  const DevMatchingCard({super.key});

  @override
  ConsumerState<DevMatchingCard> createState() => _DevMatchingCardState();
}

class _DevMatchingCardState extends ConsumerState<DevMatchingCard> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      final placed = await ref.read(tripRepositoryProvider).runMatchingAhead();
      ref.invalidate(upcomingTripsProvider);
      ref.invalidate(ridesProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(placed == 0 ? 'Matching ran. No new matches.' : 'Matching ran. $placed seat(s) filled.')));
      }
    } on ApiFailure catch (f) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Developer', style: t.titleMedium),
        const SizedBox(height: Tokens.spaceXs),
        Text('Run matching for the coming week now instead of at 10:15 PM.', style: t.bodySmall),
        const SizedBox(height: Tokens.spaceMd),
        AppButton(label: 'Run matching now', icon: Icons.bolt, variant: AppButtonVariant.secondary,
            height: Tokens.sizeButtonSecondary, loading: _busy, onPressed: _busy ? null : _run),
      ]),
    );
  }
}

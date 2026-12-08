import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../commute/data/commute_repository.dart';

/// Shown when SmartRide asked "are you coming?" before a pickup (Task-5.7, FR07-02). Answering closes the case, so
/// no standby driver is alerted (FR07-03). Skipping is still possible on the day card below.
class ComingCheckCard extends ConsumerStatefulWidget {
  const ComingCheckCard({super.key, required this.ride});
  final RideInstance ride;

  @override
  ConsumerState<ComingCheckCard> createState() => _ComingCheckCardState();
}

class _ComingCheckCardState extends ConsumerState<ComingCheckCard> {
  bool _busy = false;

  Future<void> _coming() async {
    setState(() => _busy = true);
    try {
      await ref.read(commuteRepositoryProvider).imComing(widget.ride.id);
      ref.invalidate(ridesProvider);
    } on ApiFailure catch (f) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Tokens.spaceLg),
      decoration: BoxDecoration(
        color: c.warningSurface,
        borderRadius: BorderRadius.circular(Tokens.radiusCard),
        border: Border.all(color: c.warningText.withValues(alpha: 0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(Icons.directions_walk_rounded, color: c.warningText),
          const SizedBox(width: Tokens.spaceSm),
          Expanded(
            child: Text('Pickup at ${widget.ride.pickupTime}: are you coming?',
                style: t.titleMedium!.copyWith(color: c.warningText)),
          ),
        ]),
        const SizedBox(height: Tokens.spaceXs),
        Text('Let your driver know you will be there. If plans changed, skip the ride below.', style: t.bodySmall),
        const SizedBox(height: Tokens.spaceMd),
        AppButton(label: "I'm coming", icon: Icons.check_rounded, loading: _busy, onPressed: _busy ? null : _coming),
      ]),
    );
  }
}

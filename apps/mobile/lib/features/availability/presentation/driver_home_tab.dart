import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/schedule_fields.dart';
import '../../../core/widgets/vehicle_art.dart';
import '../../commute/presentation/rider_home_tab.dart' show ErrorCard;
import '../data/availability_repository.dart';
import '../../verification/data/verification_repository.dart';
import '../../verification/presentation/verification_screen.dart';
import 'availability_form_screen.dart';

/// Driver home: the weekly route and an on/off switch for matching (Task-4.11).
class DriverHomeTab extends ConsumerWidget {
  const DriverHomeTab({super.key, required this.firstName});
  final String firstName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availability = ref.watch(availabilityProvider);
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(availabilityProvider);
        ref.invalidate(driverVerificationProvider);
        await ref.read(availabilityProvider.future);
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceSm, Tokens.spaceXl, Tokens.spaceXxl),
        children: [
          HeroBanner(
            eyebrow: 'DRIVER',
            title: 'Hello, $firstName',
            subtitle: 'Fill your empty seats with riders going your way.',
            passengers: 3,
          ),
          const SizedBox(height: Tokens.spaceXxl),
          const VerificationStatusCard(),
          availability.when(
            loading: () => const Center(
                child: Padding(padding: EdgeInsets.all(Tokens.spaceXxl), child: CircularProgressIndicator())),
            error: (e, _) =>
                ErrorCard(message: ApiFailure.from(e).message, onRetry: () => ref.invalidate(availabilityProvider)),
            data: (a) => a == null ? const _SetUpCard() : AvailabilityCard(availability: a),
          ),
        ],
      ),
    );
  }
}

class _SetUpCard extends StatelessWidget {
  const _SetUpCard();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Set your route', style: t.titleMedium),
          const SizedBox(height: Tokens.spaceSm),
          Text('Tell us where you drive, on which days and when. We fill your empty seats with riders on the way.',
              style: t.bodySmall),
          const SizedBox(height: Tokens.spaceLg),
          AppButton(label: 'Set route', icon: Icons.alt_route, height: Tokens.sizeButtonDriverPrimary,
              onPressed: () => AvailabilityFormScreen.open(context)),
        ],
      ),
    );
  }
}

class AvailabilityCard extends ConsumerStatefulWidget {
  const AvailabilityCard({super.key, required this.availability});
  final Availability availability;

  @override
  ConsumerState<AvailabilityCard> createState() => _AvailabilityCardState();
}

class _AvailabilityCardState extends ConsumerState<AvailabilityCard> {
  bool _busy = false;

  Future<void> _toggle(bool on) async {
    setState(() => _busy = true);
    try {
      await ref.read(availabilityRepositoryProvider).save(AvailabilityDraft.of(widget.availability, isActive: on));
      ref.invalidate(availabilityProvider);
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
    final a = widget.availability;
    final active = a.isActive ?? true;
    final (days, windowLines) = scheduleSummary([
      for (final d in availabilityDays(a))
        (d.$1, 'Leave ${d.$2.$1.$1}–${d.$2.$1.$2}${d.$2.$2 == null ? '' : ' · return ${d.$2.$2!.$1}–${d.$2.$2!.$2}'}')
    ]);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: active,
            onChanged: _busy ? null : _toggle,
            title: Text(active ? 'Taking riders' : 'Paused', style: t.titleMedium),
            subtitle: Text(active ? 'You are included in tonight\'s matching.' : 'You will not be matched until you turn this on.',
                style: t.bodySmall),
          ),
          Divider(color: c.border),
          const SizedBox(height: Tokens.spaceSm),
          Text('${a.origin.label ?? 'Start'}  →  ${a.destination.label ?? 'Destination'}', style: t.titleMedium),
          const SizedBox(height: Tokens.spaceSm),
          Text(days, style: t.labelLarge),
          const SizedBox(height: Tokens.spaceXs),
          for (final line in windowLines) Text(line, style: t.bodyMedium!.copyWith(color: c.textMuted)),
          const SizedBox(height: Tokens.spaceXs),
          Text('${a.seats} seat${a.seats == 1 ? '' : 's'} offered', style: t.bodyMedium!.copyWith(color: c.textMuted)),
          const SizedBox(height: Tokens.spaceLg),
          AppButton(label: 'Change route', variant: AppButtonVariant.secondary, height: Tokens.sizeButtonSecondary,
              onPressed: () => AvailabilityFormScreen.open(context, existing: a)),
        ],
      ),
    );
  }
}

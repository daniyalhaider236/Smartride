import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/brand.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/vehicle_art.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/auth_repository.dart';
import '../../fares/presentation/wallet_screen.dart';
import '../../trips/presentation/dev_matching_card.dart';

class AccountTab extends ConsumerStatefulWidget {
  const AccountTab({super.key, required this.user});
  final User user;

  @override
  ConsumerState<AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends ConsumerState<AccountTab> {
  bool _busy = false;

  Future<void> _switch() async {
    final toDriver = widget.user.activeRole == Role.rider;
    if (toDriver && widget.user.hasDriverProfile != true) {
      context.push('/vehicle');
      return;
    }
    setState(() => _busy = true);
    try {
      final u = await ref.read(authRepositoryProvider).updateMe(activeRole: toDriver ? Role.driver : Role.rider);
      ref.read(sessionProvider.notifier).updated(u);
    } on ApiFailure catch (f) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final isDriver = widget.user.activeRole == Role.driver;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceSm, Tokens.spaceXl, Tokens.spaceXxl),
      children: [
        HeroBanner(
          eyebrow: isDriver ? 'DRIVER' : 'RIDER',
          title: widget.user.displayName ?? 'Your account',
          height: 168,
          passengers: isDriver ? 3 : 1,
          trailing: Row(children: [
            const Icon(Icons.verified, color: Brand.mint, size: 18),
            const SizedBox(width: Tokens.spaceXs),
            Text('Phone verified', style: t.bodySmall!.copyWith(color: Colors.white)),
          ]),
        ),
        const SizedBox(height: Tokens.spaceXxl),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isDriver ? 'Driver mode' : 'Rider mode', style: t.titleMedium),
              const SizedBox(height: Tokens.spaceXs),
              Text(isDriver ? 'You are offering seats on your route.' : 'You are booking rides for your commute.',
                  style: t.bodySmall),
              const SizedBox(height: Tokens.spaceLg),
              AppButton(
                label: isDriver ? 'Switch to rider mode' : 'Switch to driver mode',
                variant: AppButtonVariant.secondary,
                loading: _busy,
                onPressed: _switch,
              ),
            ],
          ),
        ),
        const SizedBox(height: Tokens.spaceLg),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('Wallet', style: t.titleMedium),
            const SizedBox(height: Tokens.spaceXs),
            Text(isDriver ? 'Agreed fares and the cash your riders pay each week.'
                : 'Agreed fares and what you pay your driver each week.', style: t.bodySmall),
            const SizedBox(height: Tokens.spaceLg),
            AppButton(
                label: 'Open wallet',
                icon: Icons.account_balance_wallet_outlined,
                variant: AppButtonVariant.secondary,
                onPressed: () => WalletScreen.open(context)),
          ]),
        ),
        const SizedBox(height: Tokens.spaceLg),
        const DevMatchingCard(),
        const SizedBox(height: Tokens.spaceLg),
        AppButton(
          label: 'Sign out',
          variant: AppButtonVariant.secondary,
          onPressed: () => ref.read(sessionProvider.notifier).signOut(),
        ),
      ],
    );
  }
}

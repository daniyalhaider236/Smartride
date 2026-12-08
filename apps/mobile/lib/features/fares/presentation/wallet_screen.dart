import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../commute/presentation/rider_home_tab.dart' show ErrorCard;
import '../data/fare_repository.dart';

const _entryLabel = {
  WalletEntryEntryEnum.escrowHold: 'Held for an agreed ride',
  WalletEntryEntryEnum.escrowCredit: 'Due for an agreed ride',
  WalletEntryEntryEnum.cashSettled: 'Week settled in cash',
};

String _date(Date d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';

/// Simulated wallet and the weekly cash settlement (Task-2.6; FR09-03, TC-09 step 4). No real money moves:
/// agreed fares are held here, riders pay their driver in cash once a week, and the driver marks it received.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  static Future<void> open(BuildContext context) {
    final theme = Theme.of(context);
    return Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => Theme(data: theme, child: const WalletScreen())));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Wallet')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(walletProvider);
          await ref.read(walletProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceSm, Tokens.spaceXl, Tokens.spaceXxl),
          children: wallet.when(
            loading: () => [const Center(child: CircularProgressIndicator())],
            error: (e, _) =>
                [ErrorCard(message: ApiFailure.from(e).message, onRetry: () => ref.invalidate(walletProvider))],
            data: (w) => _content(context, w),
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, Wallet w) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final driver = w.role == WalletRoleEnum.driver;
    final owed = w.escrowBalancePkr.abs();
    return [
      AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(driver ? 'Due to you' : 'You owe', style: t.bodySmall!.copyWith(color: c.textMuted)),
          Text('PKR $owed', style: t.headlineMedium),
          const SizedBox(height: Tokens.spaceXs),
          Text(
              owed == 0
                  ? 'All settled.'
                  : driver
                      ? 'Riders pay you in cash once a week. Mark each week when you receive it.'
                      : 'Pay your driver in cash at the end of the week.',
              style: t.bodySmall),
          const SizedBox(height: Tokens.spaceXs),
          Text('Simulated wallet: no card or bank payments are taken.',
              style: t.bodySmall!.copyWith(color: c.textMuted)),
        ]),
      ),
      const SizedBox(height: Tokens.spaceXl),
      Text('Weekly settlement', style: t.titleMedium),
      const SizedBox(height: Tokens.spaceSm),
      if (w.settlements.isEmpty) Text('No agreed fares yet.', style: t.bodySmall),
      for (final s in w.settlements) ...[
        SettlementCard(settlement: s, driver: driver),
        const SizedBox(height: Tokens.spaceSm),
      ],
      if (w.entries.isNotEmpty) ...[
        const SizedBox(height: Tokens.spaceLg),
        Text('Entries', style: t.titleMedium),
        const SizedBox(height: Tokens.spaceSm),
        for (final e in w.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(_entryLabel[e.entry] ?? e.entry.name),
            subtitle: Text('Week of ${_date(e.weekStart)}'),
            trailing: Text('${e.amountPkr > 0 ? '+' : ''}${e.amountPkr}', style: t.titleSmall),
          ),
      ],
    ];
  }
}

class SettlementCard extends ConsumerStatefulWidget {
  const SettlementCard({super.key, required this.settlement, required this.driver});
  final WeeklySettlement settlement;
  final bool driver;

  @override
  ConsumerState<SettlementCard> createState() => _SettlementCardState();
}

class _SettlementCardState extends ConsumerState<SettlementCard> {
  bool _busy = false;

  Future<void> _settle() async {
    setState(() => _busy = true);
    try {
      await ref.read(fareRepositoryProvider).settle(widget.settlement.id);
      ref.invalidate(walletProvider);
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
    final s = widget.settlement;
    final settled = s.status == WeeklySettlementStatusEnum.settled;
    final rides = '${s.rides} ride${s.rides == 1 ? '' : 's'}';
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text('Week of ${_date(s.weekStart)} · ${s.with_}', style: t.titleSmall)),
          Text('PKR ${s.amountPkr}', style: t.titleSmall),
        ]),
        const SizedBox(height: Tokens.spaceXs),
        Text('$rides · ${settled ? 'Settled in cash' : 'Cash due'}',
            style: t.bodySmall!.copyWith(color: settled ? c.successText : c.textMuted)),
        if (widget.driver && !settled) ...[
          const SizedBox(height: Tokens.spaceMd),
          AppButton(
              label: 'Cash received',
              icon: Icons.check_rounded,
              variant: AppButtonVariant.secondary,
              loading: _busy,
              onPressed: _busy ? null : _settle),
        ],
      ]),
    );
  }
}

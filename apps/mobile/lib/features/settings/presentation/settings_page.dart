import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/appearance.dart';
import '../../../core/theme/brand.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_card.dart';
import '../../auth/application/session_controller.dart';
import '../../safety/presentation/emergency_contacts_card.dart';
import '../../tracking/battery_setup_screen.dart';

/// Settings: appearance for everyone (light, dark, match phone) and deleting the account.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final chosen = ref.watch(appearanceProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceSm, Tokens.spaceXl, Tokens.spaceXxxl),
      children: [
        Text('Settings', style: t.headlineMedium),
        const SizedBox(height: Tokens.spaceXs),
        Text('Make SmartRide yours.', style: t.bodySmall),
        const SizedBox(height: Tokens.spaceXxl),
        _SectionLabel('Appearance'),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              for (final a in Appearance.values) ...[
                Expanded(
                  child: _AppearanceTile(
                    appearance: a,
                    selected: a == chosen,
                    onTap: () => ref.read(appearanceProvider.notifier).choose(a),
                  ),
                ),
                if (a != Appearance.values.last) const SizedBox(width: Tokens.spaceSm),
              ],
            ]),
            const SizedBox(height: Tokens.spaceMd),
            Text(
              switch (chosen) {
                Appearance.light => 'Bright and clear, best in daylight.',
                Appearance.dark => 'Easy on the eyes at night and before sunrise.',
                Appearance.system => 'Follows your phone\'s light or dark setting.',
              },
              style: t.bodySmall,
            ),
          ]),
        ),
        const SizedBox(height: Tokens.spaceXxl),
        _SectionLabel('Safety'),
        const EmergencyContactsCard(),
        const SizedBox(height: Tokens.spaceMd),
        AppCard(
          child: Material(
            type: MaterialType.transparency, // the tile's ink draws on the card
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.battery_charging_full, color: c.primary),
              title: Text('Reliable trip tracking', style: t.titleMedium),
              subtitle: Text('Battery settings that keep location sharing on during trips', style: t.bodySmall),
              trailing: Icon(Icons.chevron_right, color: c.textMuted),
              onTap: () => BatterySetupScreen.open(context),
            ),
          ),
        ),
        const SizedBox(height: Tokens.spaceXxl),
        _SectionLabel('Your account'),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.sos.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(Tokens.radiusInner),
                ),
                child: Icon(Icons.delete_forever_rounded, color: c.sos),
              ),
              const SizedBox(width: Tokens.spaceMd),
              Expanded(child: Text('Delete account', style: t.titleMedium)),
            ]),
            const SizedBox(height: Tokens.spaceSm),
            Text(
              'Removes your name, phone number and sign-in, and cancels your upcoming rides and trips. '
              'This cannot be undone.',
              style: t.bodySmall,
            ),
            const SizedBox(height: Tokens.spaceLg),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: c.sos,
                side: BorderSide(color: c.sos, width: Tokens.borderControl),
                minimumSize: const Size.fromHeight(Tokens.sizeButtonSecondary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusButton)),
                textStyle: t.labelLarge,
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Delete my account'),
              onPressed: () => showDialog<void>(context: context, builder: (_) => const DeleteAccountDialog()),
            ),
          ]),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: Tokens.spaceXs, bottom: Tokens.spaceSm),
        child: Text(text.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall!.copyWith(letterSpacing: 1.1)),
      );
}

/// One appearance choice, shown as a tiny phone screen in that appearance.
class _AppearanceTile extends StatelessWidget {
  const _AppearanceTile({required this.appearance, required this.selected, required this.onTap});
  final Appearance appearance;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      button: true,
      label: '${appearance.label} appearance',
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.radiusInner),
        onTap: onTap,
        child: AnimatedContainer(
          duration: Tokens.motionNormal,
          padding: const EdgeInsets.all(Tokens.spaceSm),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tokens.radiusInner),
            border: Border.all(color: selected ? c.primary : c.border, width: selected ? 2 : 1),
            color: selected ? c.primary.withValues(alpha: 0.08) : Colors.transparent,
          ),
          child: Column(children: [
            AspectRatio(aspectRatio: 0.8, child: _MiniScreen(appearance: appearance)),
            const SizedBox(height: Tokens.spaceSm),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(appearance.icon, size: 16, color: selected ? c.primary : c.textMuted),
              const SizedBox(width: Tokens.spaceXs),
              Flexible(
                child: Text(appearance.label,
                    style: t.labelSmall!.copyWith(color: selected ? c.primary : c.text), overflow: TextOverflow.ellipsis),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _MiniScreen extends StatelessWidget {
  const _MiniScreen({required this.appearance});
  final Appearance appearance;

  @override
  Widget build(BuildContext context) {
    Widget screen(TokenColors k) => Container(
          color: k.canvas,
          padding: const EdgeInsets.all(5),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              height: 18,
              decoration: BoxDecoration(gradient: Brand.gradient, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < 2; i++) ...[
              Container(
                height: 13,
                decoration: BoxDecoration(
                  color: k.card,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: k.border, width: 0.6),
                ),
              ),
              const SizedBox(height: 3),
            ],
            Container(height: 7, width: 30, color: k.primary),
          ]),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: switch (appearance) {
        Appearance.light => screen(Tokens.rider),
        Appearance.dark => screen(Tokens.driverNight),
        Appearance.system => Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(child: ClipRect(child: OverflowBox(alignment: Alignment.centerLeft, maxWidth: 200, child: screen(Tokens.rider)))),
            Expanded(child: ClipRect(child: OverflowBox(alignment: Alignment.centerRight, maxWidth: 200, child: screen(Tokens.driverNight)))),
          ]),
      },
    );
  }
}

/// Confirms deletion. The person types DELETE so it cannot happen by a stray tap.
class DeleteAccountDialog extends ConsumerStatefulWidget {
  const DeleteAccountDialog({super.key});

  @override
  ConsumerState<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends ConsumerState<DeleteAccountDialog> {
  final _typed = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final nav = Navigator.of(context);
      await ref.read(sessionProvider.notifier).deleteAccount();
      if (nav.mounted) nav.pop();
    } on ApiFailure catch (f) {
      if (mounted) setState(() => _error = f.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final ready = _typed.text.trim().toUpperCase() == 'DELETE';
    return AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: c.sos, size: 32),
      title: const Text('Delete your account?'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('This will:', style: t.bodyMedium),
        const SizedBox(height: Tokens.spaceXs),
        for (final line in const [
          'erase your name, phone number and sign-in',
          'cancel your commute and every upcoming ride',
          'cancel trips you were going to drive; your riders get matched again',
        ])
          Padding(
            padding: const EdgeInsets.only(top: Tokens.spaceXs),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.only(top: 7), child: Icon(Icons.circle, size: 5, color: c.textMuted)),
              const SizedBox(width: Tokens.spaceSm),
              Expanded(child: Text(line, style: t.bodySmall)),
            ]),
          ),
        const SizedBox(height: Tokens.spaceSm),
        Text('Past trips and safety reports are kept without your name. You cannot undo this.', style: t.bodySmall),
        const SizedBox(height: Tokens.spaceLg),
        TextField(
          controller: _typed,
          enabled: !_busy,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(labelText: 'Type DELETE to confirm'),
          onChanged: (_) => setState(() {}),
        ),
        if (_error != null) ...[
          const SizedBox(height: Tokens.spaceSm),
          Text(_error!, style: t.bodySmall!.copyWith(color: c.sos)),
        ],
      ]),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context), child: const Text('Keep my account')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: c.sos, foregroundColor: c.onSos),
          onPressed: ready && !_busy ? _delete : null,
          child: _busy
              ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: c.onSos))
              : const Text('Delete'),
        ),
      ],
    );
  }
}

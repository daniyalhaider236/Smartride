import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/form_page.dart';
import '../application/session_controller.dart';
import '../data/auth_repository.dart';

/// First-run profile: first name and how the person will use SmartRide.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});
  static const path = '/setup';

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _name = TextEditingController();
  Role _role = Role.rider;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter your first name.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final user = await ref.read(authRepositoryProvider).updateMe(displayName: name);
      if (_role == Role.driver) {
        if (mounted) context.go('/vehicle');
        ref.read(sessionProvider.notifier).updated(user);
      } else {
        ref.read(sessionProvider.notifier).updated(user);
      }
    } on ApiFailure catch (f) {
      setState(() => _error = f.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Welcome to SmartRide',
      subtitle: 'Co-riders and drivers see only your first name.',
      showBack: false,
      error: _error,
      action: AppButton(label: 'Continue', loading: _busy, onPressed: _continue),
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.givenName],
          maxLength: 60,
          decoration: const InputDecoration(labelText: 'First name'),
        ),
        const SizedBox(height: Tokens.spaceLg),
        Text('How will you use SmartRide?', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: Tokens.spaceMd),
        _RoleOption(
          title: 'I need a ride',
          subtitle: 'Set your weekly commute and get matched with a driver.',
          selected: _role == Role.rider,
          onTap: () => setState(() => _role = Role.rider),
        ),
        const SizedBox(height: Tokens.spaceMd),
        _RoleOption(
          title: 'I drive and have seats',
          subtitle: 'Offer seats along your own daily route. You can still book rides.',
          selected: _role == Role.driver,
          onTap: () => setState(() => _role = Role.driver),
        ),
      ],
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({required this.title, required this.subtitle, required this.selected, required this.onTap});
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Tokens.radiusCard),
        onTap: onTap,
        child: AnimatedContainer(
          duration: Tokens.motionFast,
          constraints: const BoxConstraints(minHeight: Tokens.sizeTouchMin),
          padding: const EdgeInsets.all(Tokens.spaceLg),
          decoration: BoxDecoration(
            color: selected ? c.successSurface : c.card,
            borderRadius: BorderRadius.circular(Tokens.radiusCard),
            border: Border.all(color: selected ? c.primary : c.border, width: selected ? Tokens.borderFocus : Tokens.borderHairline),
          ),
          child: Row(
            children: [
              Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? c.primary : c.textMuted),
              const SizedBox(width: Tokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text(title, style: t.labelLarge), Text(subtitle, style: t.bodySmall)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

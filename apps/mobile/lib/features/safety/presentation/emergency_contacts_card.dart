import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_card.dart';
import '../data/emergency_contacts_repository.dart';

/// Settings card: up to 3 people who are told when you raise an SOS (Task-3.5, FR12).
class EmergencyContactsCard extends ConsumerStatefulWidget {
  const EmergencyContactsCard({super.key});

  @override
  ConsumerState<EmergencyContactsCard> createState() => _EmergencyContactsCardState();
}

class _EmergencyContactsCardState extends ConsumerState<EmergencyContactsCard> {
  bool _busy = false;

  Future<void> _save(List<Contact> next) async {
    setState(() => _busy = true);
    try {
      await ref.read(emergencyContactsRepositoryProvider).save(next);
      ref.invalidate(emergencyContactsProvider);
    } on ApiFailure catch (f) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add(List<Contact> current) async {
    final added = await showDialog<Contact>(context: context, builder: (_) => const _AddContactDialog());
    if (added != null) await _save([...current, added]);
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final contacts = ref.watch(emergencyContactsProvider);
    final list = contacts.valueOrNull ?? const <Contact>[];
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: c.sos.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(Tokens.radiusInner)),
            child: Icon(Icons.contact_emergency_rounded, color: c.sos),
          ),
          const SizedBox(width: Tokens.spaceMd),
          Expanded(child: Text('Emergency contacts', style: t.titleMedium)),
        ]),
        const SizedBox(height: Tokens.spaceSm),
        Text('When you hold SOS, these people get a text with your live location, even if you have no mobile data.',
            style: t.bodySmall),
        const SizedBox(height: Tokens.spaceMd),
        if (contacts.isLoading && list.isEmpty) const LinearProgressIndicator(),
        for (final (i, p) in list.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(backgroundColor: c.primary.withValues(alpha: 0.12),
                child: Text(p.name.isEmpty ? '?' : p.name[0].toUpperCase(), style: TextStyle(color: c.primary))),
            title: Text(p.name, style: t.labelLarge),
            subtitle: Text(p.phone, style: t.bodySmall),
            trailing: IconButton(
              tooltip: 'Remove ${p.name}',
              icon: Icon(Icons.close_rounded, color: c.textMuted),
              onPressed: _busy ? null : () => _save([...list]..removeAt(i)),
            ),
          ),
        if (list.length < EmergencyContactsRepository.max)
          OutlinedButton.icon(
            onPressed: _busy || contacts.isLoading ? null : () => _add(list),
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: Text(list.isEmpty ? 'Add an emergency contact' : 'Add another'),
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(Tokens.sizeButtonSecondary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusButton))),
          ),
      ]),
    );
  }
}

class _AddContactDialog extends StatefulWidget {
  const _AddContactDialog();

  @override
  State<_AddContactDialog> createState() => _AddContactDialogState();
}

class _AddContactDialogState extends State<_AddContactDialog> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _done() {
    final phone = normalisePhone(_phone.text);
    if (_name.text.trim().isEmpty || phone == null) {
      setState(() => _error = 'Enter a name and a mobile number, like 0300 1234567.');
      return;
    }
    Navigator.pop(context, (name: _name.text.trim(), phone: phone));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Add emergency contact'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _name, maxLength: 40, textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: Tokens.spaceSm),
          TextField(controller: _phone, keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: 'Mobile number', hintText: '0300 1234567', errorText: _error)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _done, child: const Text('Add')),
        ],
      );
}

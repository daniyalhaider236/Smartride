import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/form_page.dart';
import '../application/session_controller.dart';
import '../data/auth_repository.dart';

/// Driver vehicle details; saving it enables driver mode.
class VehicleScreen extends ConsumerStatefulWidget {
  const VehicleScreen({super.key});
  static const path = '/vehicle';

  @override
  ConsumerState<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends ConsumerState<VehicleScreen> {
  final _model = TextEditingController();
  final _colour = TextEditingController();
  final _plate = TextEditingController();
  int _seats = 3;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_model, _colour, _plate]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_model.text.trim().isEmpty || _plate.text.trim().length < 2) {
      setState(() => _error = 'Enter your car model and number plate.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.saveVehicle(
        makeModel: _model.text.trim(),
        colour: _colour.text.trim().isEmpty ? null : _colour.text.trim(),
        plate: _plate.text.trim(),
        seats: _seats,
      );
      final user = await repo.updateMe(activeRole: Role.driver);
      ref.read(sessionProvider.notifier).updated(user);
      if (mounted) context.go('/driver');
    } on ApiFailure catch (f) {
      setState(() => _error = f.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return FormPage(
      title: 'Your vehicle',
      subtitle: 'Riders see the model, colour and plate so they can find you.',
      error: _error,
      action: AppButton(label: 'Save and start driving', loading: _busy, onPressed: _save),
      children: [
        TextField(controller: _model, textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Make and model', hintText: 'Suzuki Cultus')),
        const SizedBox(height: Tokens.spaceLg),
        TextField(controller: _colour, textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Colour (optional)', hintText: 'White')),
        const SizedBox(height: Tokens.spaceLg),
        TextField(
          controller: _plate,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [LengthLimitingTextInputFormatter(15)],
          decoration: const InputDecoration(labelText: 'Number plate', hintText: 'LEA-1234'),
        ),
        const SizedBox(height: Tokens.spaceXl),
        Text('Seats you can offer', style: t.titleMedium),
        const SizedBox(height: Tokens.spaceSm),
        SegmentedButton<int>(
          segments: [for (var i = 1; i <= 4; i++) ButtonSegment(value: i, label: Text('$i'))],
          selected: {_seats},
          onSelectionChanged: (s) => setState(() => _seats = s.first),
        ),
      ],
    );
  }
}

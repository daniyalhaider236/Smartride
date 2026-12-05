import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/form_page.dart';
import '../application/session_controller.dart';
import '../data/auth_repository.dart';

/// Converts "03001234567", "3001234567" or "+923001234567" to E.164, or null.
String? toE164(String raw) {
  final s = raw.replaceAll(RegExp(r'[\s-]'), '');
  if (RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(s)) return s;
  final pk = RegExp(r'^(?:0)?(3\d{9})$').firstMatch(s);
  return pk == null ? null : '+92${pk.group(1)}';
}

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});
  static const path = '/phone';

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _ctrl = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final phone = toE164(_ctrl.text);
    if (phone == null) {
      setState(() => _error = 'Enter a Pakistani mobile number like 0300 1234567.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(authRepositoryProvider).requestCode(phone);
      if (!mounted) return;
      switch (result) {
        case CodeSent(:final verificationId, :final resendToken):
          context.push('/otp', extra: OtpArgs(phone, verificationId, resendToken));
        case AutoVerified(:final credential):
          final user = await ref.read(authRepositoryProvider).signInWithCredential(credential);
          ref.read(sessionProvider.notifier).signedIn(user);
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
      title: 'Your phone number',
      subtitle: 'We will send a 6-digit code by SMS. Your number is never shown to other riders or drivers.',
      error: _error,
      action: AppButton(label: 'Send code', loading: _busy, onPressed: _send),
      children: [
        TextField(
          controller: _ctrl,
          autofocus: true,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')), LengthLimitingTextInputFormatter(16)],
          decoration: const InputDecoration(labelText: 'Mobile number', hintText: '0300 1234567'),
          onSubmitted: (_) => _send(),
        ),
      ],
    );
  }
}

class OtpArgs {
  const OtpArgs(this.phone, this.verificationId, this.resendToken);
  final String phone;
  final String verificationId;
  final int? resendToken;
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/form_page.dart';
import '../application/session_controller.dart';
import '../data/auth_repository.dart';
import 'phone_screen.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.args});
  static const path = '/otp';
  final OtpArgs args;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _ctrl = TextEditingController();
  late String _verificationId = widget.args.verificationId;
  late int? _resendToken = widget.args.resendToken;
  bool _busy = false;
  String? _error;
  int _wait = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _wait = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_wait <= 1) t.cancel();
      if (mounted) setState(() => _wait--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_ctrl.text.length != 6) {
      setState(() => _error = 'Enter the 6-digit code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final user = await ref.read(authRepositoryProvider).signInWithCode(_verificationId, _ctrl.text);
      ref.read(sessionProvider.notifier).signedIn(user);
    } on ApiFailure catch (f) {
      if (mounted) setState(() => _error = f.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _error = null);
    try {
      final r = await ref.read(authRepositoryProvider).requestCode(widget.args.phone, resendToken: _resendToken);
      if (r is CodeSent) {
        _verificationId = r.verificationId;
        _resendToken = r.resendToken;
      }
      _startTimer();
    } on ApiFailure catch (f) {
      setState(() => _error = f.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormPage(
      title: 'Enter the code',
      subtitle: 'Sent by SMS to ${widget.args.phone}',
      error: _error,
      action: AppButton(label: 'Verify', loading: _busy, onPressed: _verify),
      children: [
        TextField(
          controller: _ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
          decoration: const InputDecoration(labelText: '6-digit code'),
          onChanged: (v) {
            if (v.length == 6) _verify();
          },
        ),
        const SizedBox(height: Tokens.spaceLg),
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton(
            label: _wait > 0 ? 'Resend code in ${_wait}s' : 'Resend code',
            variant: AppButtonVariant.secondary,
            height: Tokens.sizeButtonSecondary,
            onPressed: _wait > 0 ? null : _resend,
          ),
        ),
      ],
    );
  }
}

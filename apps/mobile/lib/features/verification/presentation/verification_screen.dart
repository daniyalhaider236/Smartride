import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartride_api/smartride_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/form_page.dart';
import '../data/verification_repository.dart';
import 'document_capture_screen.dart';

/// Captures a document; replaced in widget tests (the camera needs a device).
typedef DocumentCapturer = Future<Uint8List?> Function(BuildContext context, String label);

final documentCapturerProvider = Provider<DocumentCapturer>((ref) => DocumentCaptureScreen.open);

/// Driver document verification (Task-2.2; FR02-01, UC02 steps 1-3, alternative: resubmit after rejection).
class VerificationScreen extends ConsumerStatefulWidget {
  const VerificationScreen({super.key});

  static Future<void> open(BuildContext context) {
    final theme = Theme.of(context);
    return Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => Theme(data: theme, child: const VerificationScreen())));
  }

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  final _scans = <DocumentKind, Uint8List>{};
  final _cnic = TextEditingController();
  final _licence = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _cnic.dispose();
    _licence.dispose();
    super.dispose();
  }

  bool get _cnicOk => RegExp(r'^\d{13}$').hasMatch(_cnic.text.replaceAll(RegExp(r'\D'), ''));
  bool get _ready => _scans.length == documentWire.length && _cnicOk && _licence.text.trim().length >= 3;

  Future<void> _capture(DocumentKind kind) async {
    final bytes = await ref.read(documentCapturerProvider)(context, documentLabel[kind]!);
    if (bytes != null && mounted) setState(() => _scans[kind] = bytes);
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(verificationRepositoryProvider);
    try {
      final keys = <DocumentKind, String>{};
      for (final e in _scans.entries) {
        keys[e.key] = await repo.upload(e.key, e.value);
      }
      await repo.submit(_cnic.text, _licence.text.trim(), keys);
      ref.invalidate(driverVerificationProvider);
      if (mounted) Navigator.of(context).pop();
    } on ApiFailure catch (f) {
      if (mounted) setState(() => _error = f.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(driverVerificationProvider).value;
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final rejected = status?.status == DriverVerificationStatusEnum.rejected;
    return FormPage(
      title: 'Verify your documents',
      subtitle: 'A safety officer checks them before you are matched with riders. Scans stay private.',
      error: _error,
      action: AppButton(label: 'Send for review', icon: Icons.send_rounded, loading: _busy,
          onPressed: _ready && !_busy ? _submit : null),
      children: [
        if (rejected) ...[
          Container(
            padding: const EdgeInsets.all(Tokens.spaceMd),
            decoration: BoxDecoration(color: c.warningSurface, borderRadius: BorderRadius.circular(Tokens.radiusInner)),
            child: Text('Not approved: ${status!.rejectionReason ?? 'see the message from SmartRide'}. '
                'Please capture your documents again.', style: t.bodyMedium!.copyWith(color: c.warningText)),
          ),
          const SizedBox(height: Tokens.spaceLg),
        ],
        for (final kind in documentWire.keys) ...[
          _DocumentTile(label: documentLabel[kind]!, scan: _scans[kind], onTap: _busy ? null : () => _capture(kind)),
          const SizedBox(height: Tokens.spaceSm),
        ],
        const SizedBox(height: Tokens.spaceLg),
        TextField(
          controller: _cnic,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'CNIC number', hintText: '35202-1234567-1'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: Tokens.spaceMd),
        TextField(
          controller: _licence,
          decoration: const InputDecoration(labelText: 'Driving licence number'),
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.label, required this.scan, required this.onTap});
  final String label;
  final Uint8List? scan;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    final done = scan != null;
    return AppCard(
      child: InkWell(
        onTap: onTap,
        child: Row(children: [
          SizedBox(
            width: 64,
            height: 40,
            child: done
                ? ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.memory(scan!, fit: BoxFit.cover))
                : Icon(Icons.badge_outlined, color: c.textMuted),
          ),
          const SizedBox(width: Tokens.spaceMd),
          Expanded(child: Text(label, style: t.titleSmall)),
          Text(done ? 'Retake' : 'Scan', style: t.labelLarge!.copyWith(color: c.primary)),
          const SizedBox(width: Tokens.spaceXs),
          Icon(done ? Icons.check_circle_rounded : Icons.camera_alt_outlined, color: done ? c.successText : c.primary),
        ]),
      ),
    );
  }
}

/// Driver home card: verification status and the way in (Task-2.2).
class VerificationStatusCard extends ConsumerWidget {
  const VerificationStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(driverVerificationProvider).value;
    if (s == null || s.status == DriverVerificationStatusEnum.approved) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    final (title, body, action) = switch (s.status) {
      DriverVerificationStatusEnum.pending => (
          'Documents under review',
          'A safety officer is checking your documents. We will notify you.',
          null
        ),
      DriverVerificationStatusEnum.rejected => (
          'Documents not approved',
          '${s.rejectionReason ?? 'Please check your documents'}. Capture them again to resubmit.',
          'Resubmit documents'
        ),
      _ => (
          'Verify your documents',
          'Scan your CNIC, driving licence and vehicle registration to be matched with riders.',
          'Scan documents'
        ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: Tokens.spaceLg),
      child: AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title, style: t.titleMedium),
          const SizedBox(height: Tokens.spaceXs),
          Text(body, style: t.bodySmall),
          if (action != null) ...[
            const SizedBox(height: Tokens.spaceMd),
            AppButton(label: action, icon: Icons.document_scanner_outlined,
                onPressed: () => VerificationScreen.open(context)),
          ],
        ]),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../data/sos_repository.dart';

/// How long the SOS button must be held. Long enough to avoid pocket presses, short enough for an emergency.
const sosHold = Duration(seconds: 2);

/// Solid red hold-to-send SOS (FDR-0002: SOS solid red and unmistakable; Phase F3: save only).
/// Holding fills the button; letting go early cancels. The alert is saved on the server; delivery to contacts
/// is not part of the prototype, and the confirmation says so plainly.
class SosHoldButton extends ConsumerStatefulWidget {
  const SosHoldButton({super.key, this.tripId, required this.locate});
  final String? tripId;

  /// Best known position at the moment of the alert, or null.
  final ({double lat, double lng})? Function() locate;

  @override
  ConsumerState<SosHoldButton> createState() => _SosHoldButtonState();
}

class _SosHoldButtonState extends ConsumerState<SosHoldButton> with SingleTickerProviderStateMixin {
  late final _hold = AnimationController(vsync: this, duration: sosHold)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _send();
    });
  bool _sending = false;

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _down() {
    if (_sending) return;
    HapticFeedback.selectionClick();
    _hold.forward(from: 0);
  }

  void _up() {
    if (_hold.status != AnimationStatus.completed) _hold.reverse();
  }

  Future<void> _send() async {
    HapticFeedback.heavyImpact();
    setState(() => _sending = true);
    final alertId = SosRepository.newAlertId(); // reused on retry so the server keeps one alert
    final at = widget.locate();
    while (mounted) {
      try {
        final alert = await ref.read(sosRepositoryProvider)
            .raise(alertId: alertId, tripId: widget.tripId, lat: at?.lat, lng: at?.lng);
        if (mounted) await _result(saved: true, hasLocation: alert.location != null);
        break;
      } on ApiFailure catch (f) {
        if (!mounted || !await _result(saved: false, message: f.message)) break;
      }
    }
    if (mounted) {
      setState(() => _sending = false);
      _hold.value = 0;
    }
  }

  /// Shows the outcome. Returns true when the person asks to try again.
  Future<bool> _result({required bool saved, bool hasLocation = false, String? message}) async {
    final again = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (d) => AlertDialog(
        icon: Icon(saved ? Icons.check_circle : Icons.error, color: AppColors.of(context).sos),
        title: Text(saved ? 'SOS alert saved' : 'SOS not sent yet'),
        content: Text(saved
            ? 'Your alert${hasLocation ? ' and location were' : ' was'} saved by SmartRide. '
                'In this prototype nobody is notified automatically. If you are in danger, call 15 (police) or 1122 (rescue) now.'
            : '${message ?? 'Could not reach SmartRide.'} If you are in danger, call 15 (police) or 1122 (rescue) now.'),
        actions: [
          if (!saved) TextButton(onPressed: () => Navigator.pop(d, true), child: const Text('Try again')),
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(saved ? 'OK' : 'Close')),
        ],
      ),
    );
    return again ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'SOS. Press and hold for two seconds to raise an alert.',
      onLongPress: _sending ? null : _send,
      // Raw pointer events: the hold starts at once and is not cancelled if the panel behind it scrolls.
      child: Listener(
        onPointerDown: (_) => _down(),
        onPointerUp: (_) => _up(),
        onPointerCancel: (_) => _up(),
        child: AnimatedBuilder(
          animation: _hold,
          builder: (context, _) => ClipRRect(
            borderRadius: BorderRadius.circular(Tokens.radiusButton),
            child: SizedBox(
              height: Tokens.sizeButtonPrimary,
              child: Stack(fit: StackFit.expand, children: [
                ColoredBox(color: c.sos),
                FractionallySizedBox( // darker fill shows hold progress; keeps white text contrast
                  alignment: Alignment.centerLeft,
                  widthFactor: _hold.value,
                  child: const ColoredBox(color: Color(0x40000000)),
                ),
                Center(
                  child: _sending
                      ? SizedBox.square(
                          dimension: Tokens.sizeIcon,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: c.onSos))
                      : Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.sos, color: c.onSos),
                          const SizedBox(width: Tokens.spaceSm),
                          Text(_hold.value > 0 ? 'Keep holding…' : 'Hold for SOS',
                              style: t.labelLarge!.copyWith(color: c.onSos, fontWeight: FontWeight.w700)),
                        ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

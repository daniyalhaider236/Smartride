import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../data/emergency_contacts_repository.dart';
import '../data/sos_repository.dart';

/// How long the SOS button must be held (FR12-01: hold 3 seconds, so it cannot fire from a pocket).
const sosHold = Duration(seconds: 3);

/// Seconds the person has to say "I'm safe" before the alert counts as escalated (FR12-03; the server escalates).
const safeCountdown = 30;

/// Opens a phone, SMS or web link. Swappable in tests.
typedef Launch = Future<bool> Function(Uri uri);
final launcherProvider = Provider<Launch>((ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication));

/// Pre-filled text to the emergency contacts through the phone's own SMS app and SIM: no mobile data needed
/// (Vector 2, ADR-0003 §2.3). Samsung's Messages app wants numbers separated by commas.
Uri sosSmsUri(List<Contact> contacts, String alertId, String? place) {
  final body = 'SOS! I need help. I pressed the SmartRide emergency button. Live location: '
      '${SosRepository.trackingLink(alertId)}${place == null ? '' : ' (last position $place)'} . '
      'Call me, or police on 15.';
  return Uri.parse('sms:${contacts.map((c) => c.phone).join(',')}?body=${Uri.encodeComponent(body)}');
}

/// Solid red hold-to-send SOS (FDR-0002). Holding 3 s fires both vectors at once: the server alert (saved, then sent
/// to the emergency contacts with no further action) and the phone's own SMS to them with the live link. Then the
/// SOS screen offers calls to 15 and 1122 and a 30-second "I'm safe" countdown.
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
    ..addListener(_haptics)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) _fire();
    });
  int _buzzed = 0;
  bool _open = false;

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  /// Escalating haptics (TC-12 step 1): light at 1 s, medium at 2 s, heavy when it fires.
  void _haptics() {
    final secs = (_hold.value * sosHold.inSeconds).floor();
    if (secs > _buzzed && secs < sosHold.inSeconds) {
      _buzzed = secs;
      secs == 1 ? HapticFeedback.lightImpact() : HapticFeedback.mediumImpact();
    }
  }

  void _down() {
    if (_open) return;
    _buzzed = 0;
    HapticFeedback.selectionClick();
    _hold.forward(from: 0);
  }

  void _up() {
    if (_hold.status != AnimationStatus.completed) _hold.reverse();
  }

  Future<void> _fire() async {
    HapticFeedback.heavyImpact();
    setState(() => _open = true);
    await Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => SosScreen(alertId: SosRepository.newAlertId(), tripId: widget.tripId, at: widget.locate()),
    ));
    if (mounted) {
      setState(() => _open = false);
      _hold.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: 'SOS. Press and hold for three seconds to raise an alert.',
      onLongPress: _open ? null : _fire,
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
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.sos, color: c.onSos),
                    const SizedBox(width: Tokens.spaceSm),
                    Text(
                        _hold.value > 0
                            ? 'Keep holding… ${(sosHold.inSeconds * (1 - _hold.value)).ceil()}'
                            : 'Hold 3 s for SOS',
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

/// What happens after SOS fires: server alert in the background (retried until it lands), the SMS app opened to the
/// contacts, one-tap calls, and the 30-second "I'm safe" countdown.
class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key, required this.alertId, this.tripId, this.at});
  final String alertId;
  final String? tripId;
  final ({double lat, double lng})? at;

  @override
  ConsumerState<SosScreen> createState() => _SosScreenState();
}

enum _Server { sending, saved, retrying }

class _SosScreenState extends ConsumerState<SosScreen> {
  _Server _server = _Server.sending;
  bool _notified = false;
  List<Contact> _contacts = const [];
  int _left = safeCountdown;
  bool _safe = false;
  Timer? _tick;
  bool _alive = true;

  String? get _place => widget.at == null
      ? null
      : '${widget.at!.lat.toStringAsFixed(5)},${widget.at!.lng.toStringAsFixed(5)}';

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _safe) return;
      setState(() => _left = (_left - 1).clamp(0, safeCountdown));
    });
    _start();
  }

  @override
  void dispose() {
    _alive = false;
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final repo = ref.read(emergencyContactsRepositoryProvider);
    _contacts = await repo.cached();
    if (_contacts.isEmpty) {
      // Nothing cached yet on this phone: one quick try online (load() falls back to the cache when offline).
      _contacts = await repo.load().timeout(const Duration(seconds: 3), onTimeout: () => const <Contact>[]);
    }
    if (mounted) setState(() {});
    if (_contacts.isNotEmpty) await _text(); // Vector 2 first: it needs no network
    await _sendToServer(); // Vector 1, retried until it lands or the screen closes
  }

  Future<void> _text() => ref.read(launcherProvider)(sosSmsUri(_contacts, widget.alertId, _place));

  Future<void> _sendToServer() async {
    final sos = ref.read(sosRepositoryProvider);
    while (_alive && _server != _Server.saved) {
      try {
        final alert = await sos.raise(alertId: widget.alertId, tripId: widget.tripId, lat: widget.at?.lat,
            lng: widget.at?.lng);
        if (!mounted) return;
        setState(() {
          _server = _Server.saved;
          _notified = alert.notified;
        });
      } on ApiFailure {
        if (!mounted) return;
        setState(() => _server = _Server.retrying);
        await Future<void>.delayed(const Duration(seconds: 3));
      }
    }
  }

  Future<void> _imSafe() async {
    setState(() => _safe = true);
    _tick?.cancel();
    try {
      if (_server == _Server.saved) await ref.read(sosRepositoryProvider).safe(widget.alertId);
    } on ApiFailure {
      // The server escalates if it never hears this; the person is safe either way.
    }
    _alive = false; // stop retrying an alert the person has cancelled
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final t = Theme.of(context).textTheme;
    final escalated = _left == 0 && !_safe;
    final launch = ref.read(launcherProvider);
    final status = switch (_server) {
      _Server.sending => 'Sending your alert to SmartRide…',
      _Server.retrying => 'No connection. Still trying; your text message works without data.',
      _Server.saved => _notified
          ? 'Alert saved. Your emergency contacts are being told.'
          : 'Alert saved. Add emergency contacts in Settings so someone is told next time.',
    };
    return PopScope(
      canPop: _safe || escalated,
      child: Scaffold(
        backgroundColor: _safe ? c.canvas : c.sos,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Tokens.spaceXl),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(_safe ? 'Glad you are safe' : 'SOS sent',
                  style: t.displayLarge!.copyWith(color: _safe ? c.text : c.onSos)),
              const SizedBox(height: Tokens.spaceSm),
              Text(_safe ? 'Your alert is closed. Texts not yet sent are stopped.' : status,
                  style: t.bodyLarge!.copyWith(color: _safe ? c.textMuted : c.onSos)),
              const Spacer(),
              if (!_safe) ...[
                _Action(icon: Icons.local_police, label: 'Call police 15', onTap: () => launch(Uri.parse('tel:15'))),
                const SizedBox(height: Tokens.spaceMd),
                _Action(icon: Icons.local_hospital, label: 'Call rescue 1122',
                    onTap: () => launch(Uri.parse('tel:1122'))),
                if (_contacts.isNotEmpty) ...[
                  const SizedBox(height: Tokens.spaceMd),
                  _Action(icon: Icons.sms, label: 'Text my contacts again', onTap: _text),
                ],
                const Spacer(),
                Text(
                  escalated
                      ? 'SmartRide\'s safety team has been alerted.'
                      : 'If you are safe, tap below. Otherwise the safety team is alerted in $_left s.',
                  style: t.titleMedium!.copyWith(color: c.onSos),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Tokens.spaceMd),
              ],
              SizedBox(
                height: Tokens.sizeButtonDriverPrimary,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _safe ? c.primary : Colors.white,
                    foregroundColor: _safe ? c.onPrimary : c.sos,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusButton)),
                    textStyle: t.titleMedium,
                  ),
                  onPressed: _safe || escalated ? () => Navigator.of(context).pop() : _imSafe,
                  child: Text(_safe || escalated ? 'Close' : "I'm safe ($_left)"),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SizedBox(
      height: Tokens.sizeButtonPrimary,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white, width: Tokens.borderControl),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusButton)),
          textStyle: t.labelLarge,
        ),
        icon: Icon(icon),
        label: Text(label),
        onPressed: onTap,
      ),
    );
  }
}

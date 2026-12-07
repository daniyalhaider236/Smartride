import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.g.dart';
import '../../../core/widgets/app_button.dart';
import '../../auth/application/session_controller.dart';

/// How long the opening screen stays before the app moves on (owner request, 2026-12-06: 4 s).
const introDuration = Duration(seconds: 4);

/// The animation plays over most of the intro, then the finished picture holds briefly before the fade.
const _animation = Duration(milliseconds: 3300);

/// Becomes true once the opening animation has had its two seconds; the router waits for it.
final introDoneProvider = StateProvider<bool>((ref) => false);

// Brand colours, all from the FDR-0002 token set: rider teal, a deeper teal for depth, driver mint as accent.
const _teal = Color(0xFF07546A);
const _deep = Color(0xFF032E3B);
const _mint = Color(0xFF34D399);
const _ink = Color(0xFF04130D);

/// Opening screen: SmartRide's idea in two seconds. A route draws from home to work, riders appear along it, a car
/// collects them one by one, and the weekdays light up because the ride repeats every week. Meanwhile the saved
/// session is checked; if the server cannot be reached the screen offers a retry instead of moving on.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const path = '/';

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: _animation)..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(introDuration, () {
      if (mounted) ref.read(introDoneProvider.notifier).state = true;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _a.dispose();
    super.dispose();
  }

  Animation<double> _span(double from, double to, [Curve curve = Curves.easeOutCubic]) =>
      CurvedAnimation(parent: _a, curve: Interval(from, to, curve: curve));

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final s = ref.watch(sessionProvider);
    final introDone = ref.watch(introDoneProvider);
    final word = _span(0.30, 0.65);
    final tag = _span(0.50, 0.85);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      child: Scaffold(
        backgroundColor: _deep,
        // SizedBox.expand: Scaffold gives its body loose constraints, so without it the gradient shrinks to the
        // widest line of text and leaves a light strip at the screen's edge.
        body: SizedBox.expand(
          child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_teal, _deep]),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Tokens.spaceXl),
              child: Column(children: [
                const Spacer(flex: 3),
                Semantics(
                  label: 'SmartRide: a route from home to work, riders picked up along the way, every weekday',
                  child: SizedBox(
                    width: 300,
                    height: 170,
                    child: AnimatedBuilder(
                      animation: _a,
                      builder: (_, _) => CustomPaint(painter: _CommutePainter(_a.value)),
                    ),
                  ),
                ),
                const SizedBox(height: Tokens.spaceLg),
                AnimatedBuilder(animation: _a, builder: (_, _) => _Weekdays(progress: _a.value)),
                const SizedBox(height: Tokens.spaceXxxl),
                FadeTransition(
                  opacity: word,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(word),
                    child: Text.rich(
                      const TextSpan(children: [
                        TextSpan(text: 'Smart'),
                        TextSpan(text: 'Ride', style: TextStyle(color: _mint)),
                      ]),
                      style: t.displayLarge!.copyWith(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: -1),
                    ),
                  ),
                ),
                const SizedBox(height: Tokens.spaceSm),
                FadeTransition(
                  opacity: tag,
                  child: Text('Same route. Shared seats. Every day.',
                      style: t.titleMedium!.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                      textAlign: TextAlign.center),
                ),
                const Spacer(flex: 3),
                if (s is SessionUnreachable)
                  Theme(
                    data: AppTheme.driverNight(),
                    child: Column(children: [
                      Text(s.failure.message, style: t.bodyMedium!.copyWith(color: Colors.white),
                          textAlign: TextAlign.center),
                      const SizedBox(height: Tokens.spaceLg),
                      AppButton(label: 'Try again', onPressed: () => ref.read(sessionProvider.notifier).restore()),
                    ]),
                  )
                else if (introDone && s is SessionLoading)
                  const SizedBox.square(
                      dimension: Tokens.sizeIcon,
                      child: CircularProgressIndicator(strokeWidth: Tokens.borderFocus, color: _mint))
                else
                  const SizedBox(height: Tokens.sizeIcon),
                const SizedBox(height: Tokens.spaceLg),
                Text('Lahore · recurring carpools', style: t.bodySmall!.copyWith(color: Colors.white.withValues(alpha: 0.6))),
              ]),
            ),
          ),
          ),
        ),
      ),
    );
  }
}

/// Monday to Friday light up one after another: the commute is set once and repeats.
class _Weekdays extends StatelessWidget {
  const _Weekdays({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    const days = ['M', 'T', 'W', 'T', 'F'];
    final t = Theme.of(context).textTheme;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < days.length; i++)
        Builder(builder: (_) {
          final on = ((progress - 0.35 - i * 0.07) / 0.08).clamp(0.0, 1.0);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceXs),
            child: Transform.scale(
              scale: 0.85 + 0.15 * Curves.easeOutBack.transform(on),
              child: Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color.lerp(Colors.transparent, _mint, on),
                  border: Border.all(color: Color.lerp(Colors.white38, _mint, on)!, width: 1.5),
                ),
                child: Text(days[i],
                    style: t.labelLarge!.copyWith(
                        color: Color.lerp(Colors.white70, _ink, on), fontWeight: FontWeight.w700)),
              ),
            ),
          );
        }),
    ]);
  }
}

/// The route, the riders waiting on it and the car collecting them, painted for animation progress [p] (0..1).
class _CommutePainter extends CustomPainter {
  _CommutePainter(this.p);
  final double p;

  static const stops = [0.30, 0.55, 0.78]; // where riders wait, as fractions of the route

  double _seg(double from, double to) => ((p - from) / (to - from)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final route = Path()
      ..moveTo(w * 0.06, h * 0.80)
      ..cubicTo(w * 0.30, h * 0.95, w * 0.35, h * 0.20, w * 0.58, h * 0.40)
      ..cubicTo(w * 0.78, h * 0.58, w * 0.80, h * 0.12, w * 0.94, h * 0.18);
    final metric = route.computeMetrics().first;
    final len = metric.length;

    // Faint full route as a guide, then the drawn part.
    canvas.drawPath(route, Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round);
    final drawn = Curves.easeInOutCubic.transform(_seg(0.0, 0.45));
    canvas.drawPath(metric.extractPath(0, len * drawn), Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round);

    // Car position along the route (it starts once the route is mostly drawn).
    final carF = Curves.easeInOutCubic.transform(_seg(0.40, 1.0)) * 0.94;

    // Riders waiting: appear in turn, then shrink into the car as it passes.
    for (var i = 0; i < stops.length; i++) {
      final appear = Curves.easeOutBack.transform(_seg(0.15 + i * 0.08, 0.30 + i * 0.08));
      final picked = ((carF - stops[i]) / 0.05).clamp(0.0, 1.0);
      final r = 7.0 * appear * (1 - picked);
      if (r <= 0.1) continue;
      final at = metric.getTangentForOffset(len * stops[i])!.position;
      canvas.drawCircle(at, r + 4, Paint()..color = _mint.withValues(alpha: 0.25));
      canvas.drawCircle(at, r, Paint()..color = _mint);
    }

    // Home and destination pins.
    final start = metric.getTangentForOffset(0)!.position;
    final end = metric.getTangentForOffset(len)!.position;
    final pinIn = Curves.easeOutBack.transform(_seg(0.0, 0.15));
    canvas.drawCircle(start, 9 * pinIn, Paint()..color = Colors.white);
    canvas.drawCircle(start, 4 * pinIn, Paint()..color = _teal);
    final endIn = Curves.easeOutBack.transform(_seg(0.40, 0.55));
    _flag(canvas, end, endIn);

    // The car: a rounded body pointing along the route, with seat pips that fill as riders board.
    if (p >= 0.40) {
      final tan = metric.getTangentForOffset(len * carF)!;
      final boarded = stops.where((s) => carF >= s + 0.02).length;
      canvas.save();
      canvas.translate(tan.position.dx, tan.position.dy);
      canvas.rotate(-tan.angle);
      final body = RRect.fromRectAndRadius(const Rect.fromLTWH(-17, -10, 34, 20), const Radius.circular(8));
      canvas.drawRRect(body.shift(const Offset(0, 2)), Paint()..color = Colors.black.withValues(alpha: 0.25));
      canvas.drawRRect(body, Paint()..color = Colors.white);
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(Offset(-8.0 + i * 8, 0), 3,
            Paint()..color = i < boarded ? _mint : _teal.withValues(alpha: 0.35));
      }
      canvas.restore();
    }
  }

  void _flag(Canvas canvas, Offset at, double s) {
    if (s <= 0) return;
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(s);
    final pole = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, const Offset(0, -26), pole);
    final flag = Path()
      ..moveTo(0, -26)
      ..lineTo(16, -21)
      ..lineTo(0, -15)
      ..close();
    canvas.drawPath(flag, Paint()..color = _mint);
    canvas.drawCircle(Offset.zero, 4, Paint()..color = Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CommutePainter old) => old.p != p;
}

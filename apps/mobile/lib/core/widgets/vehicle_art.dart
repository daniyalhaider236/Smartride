import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/brand.dart';
import '../theme/tokens.g.dart';

/// Stylised 3D vehicle art, drawn in code so it stays sharp at any size and needs no image assets.

/// Paint colour for a vehicle colour name as drivers type it ("White", "silver", "Dark blue"...).
Color vehicleColour(String? name) {
  final n = (name ?? '').toLowerCase();
  if (n.contains('white')) return const Color(0xFFF2F4F7);
  if (n.contains('black')) return const Color(0xFF2A2F38);
  if (n.contains('silver') || n.contains('grey') || n.contains('gray')) return const Color(0xFFB8C0CC);
  if (n.contains('red') || n.contains('maroon')) return const Color(0xFFD64545);
  if (n.contains('blue')) return const Color(0xFF2F6FDB);
  if (n.contains('green')) return const Color(0xFF2FA36B);
  if (n.contains('yellow') || n.contains('gold')) return const Color(0xFFF2B53A);
  if (n.contains('brown') || n.contains('beige')) return const Color(0xFFA67C52);
  return const Color(0xFFF2F4F7);
}

/// A compact car seen from the side and slightly from the front, with depth, glass, light and wheels.
/// [passengers] (0-3) fills the windows with riders, the carpool idea in one picture.
class Car3D extends StatelessWidget {
  const Car3D({super.key, this.width = 180, this.color = const Color(0xFFF2F4F7), this.passengers = 0});
  final double width;
  final Color color;
  final int passengers;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: width * 0.5,
        child: CustomPaint(painter: Car3DPainter(color: color, passengers: passengers)),
      );
}

class Car3DPainter extends CustomPainter {
  Car3DPainter({required this.color, this.passengers = 0});
  final Color color;
  final int passengers;

  static const _w = 200.0;
  static const _wheels = [Offset(50, 77), Offset(154, 77)];

  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  static Path body() => Path()
    ..moveTo(14, 74)
    ..lineTo(13, 60)
    ..quadraticBezierTo(13, 52, 22, 50)
    ..lineTo(58, 46)
    ..quadraticBezierTo(64, 45, 68, 40)
    ..lineTo(80, 28)
    ..quadraticBezierTo(84, 24, 92, 24)
    ..lineTo(126, 24)
    ..quadraticBezierTo(133, 24, 138, 29)
    ..lineTo(152, 44)
    ..quadraticBezierTo(155, 47, 160, 47)
    ..lineTo(182, 50)
    ..quadraticBezierTo(192, 52, 193, 60)
    ..lineTo(193, 72)
    ..quadraticBezierTo(193, 77, 188, 77)
    ..lineTo(18, 77)
    ..quadraticBezierTo(14, 77, 14, 74)
    ..close();

  static Path _rearGlass() => Path()
    ..moveTo(70, 44)
    ..lineTo(82, 30)
    ..quadraticBezierTo(85, 28, 89, 28)
    ..lineTo(104, 28)
    ..lineTo(104, 44)
    ..close();

  static Path _frontGlass() => Path()
    ..moveTo(109, 44)
    ..lineTo(109, 28)
    ..lineTo(125, 28)
    ..quadraticBezierTo(130, 28, 134, 32)
    ..lineTo(146, 44)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _w);
    final shape = body();
    const bounds = Rect.fromLTWH(0, 20, _w, 60);

    // Ground shadow.
    const shadowRect = Rect.fromLTWH(8, 82, 190, 18);
    canvas.drawOval(shadowRect, Paint()
      ..shader = RadialGradient(colors: [Colors.black.withValues(alpha: 0.38), Colors.black.withValues(alpha: 0)])
          .createShader(shadowRect));

    // Far side: the same silhouette set back up and to the right. What shows of it reads as the lit roof and
    // bonnet and the shaded front, which gives the car its depth.
    canvas.save();
    canvas.translate(7, -6);
    for (final w in _wheels) {
      canvas.drawCircle(w, 13, Paint()..color = const Color(0xFF0E1319));
    }
    canvas.drawPath(shape, Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_mix(color, Colors.white, 0.55), _mix(color, Colors.black, 0.45)],
      ).createShader(bounds));
    canvas.restore();

    // Near side body.
    canvas.drawPath(shape, Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [_mix(color, Colors.white, 0.22), color, _mix(color, Colors.black, 0.32)],
        stops: const [0, 0.45, 1],
      ).createShader(bounds));

    canvas.save();
    canvas.clipPath(shape);
    // Darker skirt and wheel arches.
    canvas.drawRect(const Rect.fromLTWH(0, 66, _w, 14), Paint()..color = Colors.black.withValues(alpha: 0.16));
    for (final w in _wheels) {
      canvas.drawCircle(w, 17.5, Paint()..color = const Color(0xFF0E1319));
    }
    // Shoulder highlight and door seam.
    canvas.drawLine(const Offset(20, 54), const Offset(186, 55), Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 1.6);
    final seam = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..strokeWidth = 1.1;
    canvas.drawLine(const Offset(106.5, 46), const Offset(106.5, 70), seam);
    canvas.drawLine(const Offset(68, 46), const Offset(66, 70), seam);
    final handle = Paint()..color = Colors.black.withValues(alpha: 0.25);
    canvas.drawRRect(RRect.fromLTRBR(92, 57, 100, 59.5, const Radius.circular(1.2)), handle);
    canvas.drawRRect(RRect.fromLTRBR(132, 57, 140, 59.5, const Radius.circular(1.2)), handle);
    canvas.restore();

    // Glass, riders inside, and a reflection.
    final glass = Path.combine(PathOperation.union, _rearGlass(), _frontGlass());
    canvas.drawPath(glass, Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF223040), Color(0xFF51708C)],
      ).createShader(const Rect.fromLTWH(70, 28, 76, 16)));
    canvas.save();
    canvas.clipPath(glass);
    final seats = const [Offset(118, 37), Offset(94, 37), Offset(80, 39)];
    for (var i = 0; i < passengers.clamp(0, 3); i++) {
      final p = seats[i];
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: p + const Offset(0, 9), width: 15, height: 10),
          const Radius.circular(5)), Paint()..color = _mix(Brand.mint, Colors.black, 0.15));
      canvas.drawCircle(p, 4.6, Paint()..color = Brand.mint);
    }
    canvas.drawPath(Path()
      ..moveTo(84, 28)
      ..lineTo(96, 28)
      ..lineTo(84, 44)
      ..lineTo(72, 44)
      ..close(), Paint()..color = Colors.white.withValues(alpha: 0.22));
    canvas.drawPath(Path()
      ..moveTo(120, 28)
      ..lineTo(127, 28)
      ..lineTo(118, 44)
      ..lineTo(111, 44)
      ..close(), Paint()..color = Colors.white.withValues(alpha: 0.16));
    canvas.restore();
    canvas.drawPath(glass, Paint()
      ..color = _mix(color, Colors.black, 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2);

    // Lights.
    final head = RRect.fromLTRBR(184, 53, 193, 59, const Radius.circular(3));
    canvas.drawRRect(head.inflate(3), Paint()
      ..color = const Color(0xFFFFF1B8).withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    canvas.drawRRect(head, Paint()..color = const Color(0xFFFFF6D5));
    canvas.drawRRect(RRect.fromLTRBR(13, 55, 19, 61, const Radius.circular(2)), Paint()..color = const Color(0xFFFF5A4E));

    // Wheels: tyre, rim with spokes, hub.
    for (final w in _wheels) {
      canvas.drawCircle(w, 14, Paint()
        ..shader = const RadialGradient(colors: [Color(0xFF3A434F), Color(0xFF151A21)], stops: [0.55, 1])
            .createShader(Rect.fromCircle(center: w, radius: 14)));
      canvas.drawCircle(w, 8.5, Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF1F4F7), Color(0xFF8793A1)],
        ).createShader(Rect.fromCircle(center: w, radius: 8.5)));
      final spoke = Paint()
        ..color = const Color(0xFF5B6673)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      for (var k = 0; k < 5; k++) {
        final a = -math.pi / 2 + k * 2 * math.pi / 5;
        canvas.drawLine(w + Offset(math.cos(a), math.sin(a)) * 2.8, w + Offset(math.cos(a), math.sin(a)) * 7.5, spoke);
      }
      canvas.drawCircle(w, 2.4, Paint()..color = const Color(0xFF2A313A));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(Car3DPainter old) => old.color != color || old.passengers != passengers;
}

/// A city at dusk: skyline, a road with lane marks, and a pin where the ride ends. Cars sit on top of it.
class _CityPainter extends CustomPainter {
  _CityPainter({required this.road});
  final double road; // top of the road as a fraction of the height

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final roadTop = h * road;
    // Soft sun / glow.
    canvas.drawCircle(Offset(w * 0.82, h * 0.2), h * 0.32, Paint()
      ..shader = RadialGradient(colors: [Brand.mint.withValues(alpha: 0.30), Brand.mint.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: Offset(w * 0.82, h * 0.2), radius: h * 0.32)));
    // Two layers of buildings.
    final rnd = math.Random(7);
    for (final layer in [(0.10, 0.55, 0.05), (0.16, 0.38, 0.09)]) {
      var x = -6.0;
      while (x < w) {
        final bw = w * (0.06 + rnd.nextDouble() * 0.06);
        final bh = roadTop * (layer.$2 * (0.5 + rnd.nextDouble() * 0.7));
        final r = Rect.fromLTWH(x, roadTop - bh, bw, bh);
        canvas.drawRRect(RRect.fromRectAndCorners(r, topLeft: const Radius.circular(3), topRight: const Radius.circular(3)),
            Paint()..color = Colors.white.withValues(alpha: layer.$1));
        // Lit windows.
        for (var wy = r.top + 6; wy < r.bottom - 6; wy += 9) {
          for (var wx = r.left + 4; wx < r.right - 5; wx += 7) {
            if (rnd.nextDouble() < 0.35) {
              canvas.drawRect(Rect.fromLTWH(wx, wy, 2.5, 3.5),
                  Paint()..color = const Color(0xFFFFE9A8).withValues(alpha: layer.$3 * 5));
            }
          }
        }
        x += bw + w * 0.012;
      }
    }
    // Road with kerb and dashed lane line.
    canvas.drawRect(Rect.fromLTWH(0, roadTop, w, h - roadTop), Paint()..color = Colors.black.withValues(alpha: 0.28));
    canvas.drawRect(Rect.fromLTWH(0, roadTop, w, 2), Paint()..color = Colors.white.withValues(alpha: 0.18));
    final laneY = roadTop + (h - roadTop) * 0.62;
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (var x = 8.0; x < w; x += 26) {
      canvas.drawLine(Offset(x, laneY), Offset(x + 12, laneY), dash);
    }
  }

  @override
  bool shouldRepaint(_CityPainter old) => old.road != road;
}

/// Brand banner: greeting text on the left, a city road with a 3D car on the right. Used at the top of each page.
class HeroBanner extends StatelessWidget {
  const HeroBanner({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.carColor = const Color(0xFFF2F4F7),
    this.passengers = 2,
    this.height = 196,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final Color carColor;
  final int passengers;
  final double height;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final carWidth = height * 0.9;
    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: Brand.gradient,
        borderRadius: BorderRadius.circular(Tokens.radiusSheet),
        boxShadow: [
          BoxShadow(color: Brand.deep.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _CityPainter(road: 0.70))),
        Positioned(
          right: Tokens.spaceMd,
          bottom: height * 0.07,
          child: Car3D(width: carWidth, color: carColor, passengers: passengers),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Tokens.spaceXl, Tokens.spaceXl, Tokens.spaceXl, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (eyebrow != null) ...[
              _Pill(text: eyebrow!),
              const SizedBox(height: Tokens.spaceSm),
            ],
            Text(title, style: t.headlineMedium!.copyWith(color: Colors.white), maxLines: 2),
            if (subtitle != null) ...[
              const SizedBox(height: Tokens.spaceXs),
              SizedBox(
                width: 190,
                child: Text(subtitle!, style: t.bodySmall!.copyWith(color: Colors.white.withValues(alpha: 0.82))),
              ),
            ],
            if (trailing != null) ...[const SizedBox(height: Tokens.spaceMd), trailing!],
          ]),
        ),
      ]),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: Tokens.spaceMd, vertical: Tokens.spaceXs),
        decoration: BoxDecoration(
          color: Brand.mint.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(Tokens.radiusPill),
          border: Border.all(color: Brand.mint.withValues(alpha: 0.55)),
        ),
        child: Text(text,
            style: Theme.of(context).textTheme.labelSmall!.copyWith(color: Brand.mint, letterSpacing: 0.6)),
      );
}

/// Large welcome picture: the city, a carpool car with riders, a second car further back.
class CityScene extends StatelessWidget {
  const CityScene({super.key, this.height = 260});
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth;
          return Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: CustomPaint(painter: _CityPainter(road: 0.66))),
            Positioned(
              left: w * 0.04,
              bottom: height * 0.20,
              child: Opacity(opacity: 0.9, child: Car3D(width: w * 0.34, color: const Color(0xFF2F6FDB))),
            ),
            Positioned(
              right: w * 0.02,
              bottom: height * 0.04,
              child: Car3D(width: w * 0.62, color: const Color(0xFFF2F4F7), passengers: 3),
            ),
          ]);
        }),
      );
}

/// Small brand mark for the top bar: the "S" road icon on teal.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 34});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(gradient: Brand.gradient, borderRadius: BorderRadius.circular(size * 0.3)),
        child: CustomPaint(painter: _MarkPainter()),
      );
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 108);
    // Same geometry as the launcher icon (res/drawable/ic_launcher_foreground.xml), scaled up to fill the tile.
    canvas.translate(54, 54);
    canvas.scale(1.45);
    canvas.translate(-54, -54);
    final s = Path()
      ..moveTo(65.3, 38.8)
      ..arcToPoint(const Offset(54, 54), radius: const Radius.circular(11.5), largeArc: true, clockwise: false)
      ..arcToPoint(const Offset(42.7, 69.2), radius: const Radius.circular(11.5), largeArc: true);
    canvas.drawPath(s, Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round);
    canvas.drawPath(s, Paint()
      ..color = Brand.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round);
    canvas.drawCircle(const Offset(65.3, 38.8), 7, Paint()..color = Brand.teal);
    canvas.drawCircle(const Offset(65.3, 38.8), 5, Paint()..color = Brand.mint);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => false;
}

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// How the mark is drawn: in colour, or in one colour for Android's themed
/// (monochrome) icons.
enum MarkStyle { colour, monochrome }

/// Revizo's mark (spec 0003): a gauge, an amber dial of 270° with ticks
/// and a needle, like an odometer watched between two services. The one
/// drawing of the brand: the app, the Android icon, the launch screen and
/// the READMEs' images are all rendered from it.
class RevizoMarkPainter extends CustomPainter {
  const RevizoMarkPainter({
    this.style = MarkStyle.colour,
    this.widthFactor = 0.62,
    this.colour = AppTheme.amber,
    this.dialOnly = false,
  });

  /// Only the dial, without ticks or needle: around a picture.
  final bool dialOnly;

  final MarkStyle style;

  /// The dial's diameter, as a share of the painted square.
  final double widthFactor;

  /// The dial's colour in [MarkStyle.colour].
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final centre = size.center(Offset.zero);
    final radius = side * widthFactor / 2;
    final ink = style == MarkStyle.monochrome
        ? const Color(0xFFFFFFFF)
        : colour;
    final stroke = dialOnly ? radius * 0.07 : radius * 0.2;

    // The dial: from 135° to 405°, open at the bottom.
    const start = math.pi * 0.75;
    const sweep = math.pi * 1.5;
    final dialRadius = radius - stroke / 2;
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: dialRadius),
      start,
      sweep,
      false,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );

    if (dialOnly) return;

    // Three ticks inside the dial, at a quarter, half and three quarters.
    final tick = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * 0.42
      ..strokeCap = StrokeCap.round;
    for (final share in [0.25, 0.5, 0.75]) {
      final angle = start + sweep * share;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        centre + direction * (dialRadius - stroke * 1.25),
        centre + direction * (dialRadius - stroke * 2.05),
        tick,
      );
    }

    // The needle, towards the top right (about 70 % of the dial), and its
    // hub.
    const needleAngle = start + sweep * 0.7;
    final needle = Offset(math.cos(needleAngle), math.sin(needleAngle));
    canvas.drawLine(
      centre - needle * (radius * 0.12),
      centre + needle * (dialRadius - stroke * 1.1),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 0.62
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(centre, stroke * 0.72, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(RevizoMarkPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.widthFactor != widthFactor ||
      oldDelegate.colour != colour ||
      oldDelegate.dialOnly != dialOnly;
}

/// The mark on its deep petrol tile, with rounded corners: the app icon's
/// shape, and the logo.
class RevizoTilePainter extends CustomPainter {
  const RevizoTilePainter();

  /// The dial's diameter on the tile, as a share of the tile.
  static const markWidth = 0.62;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide * 0.24)),
      Paint()..color = AppTheme.petrol,
    );
    const RevizoMarkPainter(widthFactor: markWidth).paint(canvas, size);
  }

  @override
  bool shouldRepaint(RevizoTilePainter oldDelegate) => false;
}

/// The logo as a widget: the tile, [size] wide.
class RevizoLogo extends StatelessWidget {
  const RevizoLogo({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: const RevizoTilePainter(),
    ),
  );
}

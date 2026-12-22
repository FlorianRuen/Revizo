import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

/// The drawings of the operations and the roadworthiness test (spec 0003,
/// R12): the paths of the SVG files of `docs/design/icons`, their source,
/// on a 24 px grid. `drawn_icons_test.dart` checks that they are the same.
extension OperationDrawing on Operation {
  List<String> get drawing => switch (this) {
    Operation.oilChange => const [
      'M3 11h10l4-3 3.5 1-5.5 6H5a2 2 0 0 1-2-2z',
      'M7 11V8.5h3V11',
      'M19.5 15.5c.9 1.3 1.4 2.2 1.4 2.9a1.4 1.4 0 0 1-2.8 0c0-.7.5-1.6 1.4-2.9z',
    ],
    Operation.brakes => const [
      'M3 12a8 8 0 1 0 16 0a8 8 0 1 0 -16 0',
      'M8.5 12a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0 -5 0',
      'M17.5 6.5h2a1.5 1.5 0 0 1 1.5 1.5v8a1.5 1.5 0 0 1-1.5 1.5h-2',
    ],
    Operation.tyres => const [
      'M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0',
      'M7.5 12a4.5 4.5 0 1 0 9 0a4.5 4.5 0 1 0 -9 0',
      'M18.60 12.00L21.00 12.00',
      'M16.67 16.67L18.36 18.36',
      'M12.00 18.60L12.00 21.00',
      'M7.33 16.67L5.64 18.36',
      'M5.40 12.00L3.00 12.00',
      'M7.33 7.33L5.64 5.64',
      'M12.00 5.40L12.00 3.00',
      'M16.67 7.33L18.36 5.64',
    ],
    Operation.timing => const [
      'M3.5 8a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0 -7 0',
      'M11.5 15.5a4.5 4.5 0 1 0 9 0a4.5 4.5 0 1 0 -9 0',
      'M6 8a1 1 0 1 0 2 0a1 1 0 1 0 -2 0',
      'M14.8 15.5a1.2 1.2 0 1 0 2.4 0a1.2 1.2 0 1 0 -2.4 0',
      'M4.54 10.49L12.83 18.70',
      'M9.00 5.13L18.58 11.81',
    ],
    Operation.cooling => const [
      'M12 3v8.5',
      'M12 3h4',
      'M12 7h4',
      'M9.5 14a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0 -5 0',
      'M3 14.5h2.5',
      'M18.5 14.5H21',
      'M3 20c1.5-1.4 3-1.4 4.5 0s3 1.4 4.5 0s3-1.4 4.5 0s3 1.4 4.5 0',
    ],
    Operation.airConditioning => const [
      'M12.00 3.00L12.00 21.00',
      'M4.21 7.50L19.79 16.50',
      'M19.79 7.50L4.21 16.50',
      'M12.00 17.00l2.12 2.12',
      'M12.00 17.00l-2.12 2.12',
      'M12.00 7.00l-2.12 -2.12',
      'M12.00 7.00l2.12 -2.12',
      'M16.33 14.50l2.90 -0.78',
      'M16.33 14.50l0.78 2.90',
      'M7.67 9.50l-2.90 0.78',
      'M7.67 9.50l-0.78 -2.90',
      'M7.67 14.50l-0.78 2.90',
      'M7.67 14.50l-2.90 -0.78',
      'M16.33 9.50l0.78 -2.90',
      'M16.33 9.50l2.90 0.78',
    ],
    Operation.ignition => const [
      'M9.5 2.5h5v5h-5z',
      'M7 7.5h10v4.5H7z',
      'M13 15l-3 3.2h4l-3 3.3',
    ],
    Operation.battery => const [
      'M5 7h14a2 2 0 0 1 2 2v9a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-9a2 2 0 0 1 2 -2z',
      'M6.5 7V4.5h3V7',
      'M14.5 7V4.5h3V7',
      'M6.5 13.5h4',
      'M8.5 11.5v4',
      'M13.5 13.5h4',
    ],
    Operation.lights => const [
      'M11 5.5C6.5 5.5 3.5 8.5 3.5 12s3 6.5 7.5 6.5h1v-13z',
      'M15.5 8l5-1',
      'M15.5 12h5.5',
      'M15.5 16l5 1',
    ],
    Operation.wipers => const [
      'M2.5 8.5c6-4.5 13-4.5 19 0L18 17.5c-3.8-2-8.2-2-12 0z',
      'M12 20.5L8.5 9.5',
    ],
    Operation.suspension => const [
      'M6 3h12',
      'M6 21h12',
      'M8 6l8 2.25-8 2.25 8 2.25-8 2.25 8 2.25-8 2.25',
    ],
    Operation.clutch => const [
      'M3 12a9 9 0 1 0 18 0a9 9 0 1 0 -18 0',
      'M9.5 12a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0 -5 0',
      'M15.54 15.54L16.81 16.81',
      'M8.46 15.54L7.19 16.81',
      'M8.46 8.46L7.19 7.19',
      'M15.54 8.46L16.81 7.19',
    ],
    Operation.drivetrain => const [
      'M6 6v12',
      'M12 6v12',
      'M18 6v6',
      'M6 12h12',
      'M4.5 4.5a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0',
      'M10.5 4.5a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0',
      'M16.5 4.5a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0',
      'M4.5 19.5a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0',
      'M10.5 19.5a1.5 1.5 0 1 0 3 0a1.5 1.5 0 1 0 -3 0',
    ],
    Operation.exhaust => const [
      'M2 15h3',
      'M8.5 11.5h3a3.5 3.5 0 0 1 3.5 3.5v0a3.5 3.5 0 0 1 -3.5 3.5h-3a3.5 3.5 0 0 1 -3.5 -3.5v-0a3.5 3.5 0 0 1 3.5 -3.5z',
      'M15 15h3.5',
      'M19.2 11a1.3 1.3 0 1 0 2.6 0a1.3 1.3 0 1 0 -2.6 0',
      'M15.9 7.5a1.6 1.6 0 1 0 3.2 0a1.6 1.6 0 1 0 -3.2 0',
      'M20 4.5a1 1 0 1 0 2 0a1 1 0 1 0 -2 0',
    ],
    Operation.other => const [
      'M15.5 3.5a5 5 0 0 0-5.2 6.7L3.5 17v3.5H7l6.8-6.8a5 5 0 0 0 6.7-5.2l-3 3-3-.5-.5-3z',
    ],
  };
}

/// The drawing of the roadworthiness test: a car, ticked.
const roadworthinessDrawing = [
  'M3.5 14.5h17V20h-17z',
  'M5.5 14.5l1.8-4.5h9.4l1.8 4.5',
  'M6 20v1.5',
  'M18 20v1.5',
  'M7 17.2h.01',
  'M17 17.2h.01',
  'M9.2 4l2 2L15 2.2',
];

/// The icon of [operation], in the size and colour of an [Icon] in the
/// same place.
class OperationIcon extends StatelessWidget {
  const OperationIcon(this.operation, {super.key, this.size, this.color});

  final Operation operation;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      _DrawnIcon(operation.drawing, size: size, color: color);
}

/// The icon of the roadworthiness test (spec 0014), as [OperationIcon].
class RoadworthinessIcon extends StatelessWidget {
  const RoadworthinessIcon({super.key, this.size, this.color});

  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      _DrawnIcon(roadworthinessDrawing, size: size, color: color);
}

class _DrawnIcon extends StatelessWidget {
  const _DrawnIcon(this.drawing, {this.size, this.color});

  final List<String> drawing;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final ink = color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    final opacity = theme.opacity ?? 1;
    final side = size ?? theme.size ?? 24;
    // Centred, as an [Icon] is: a parent with a fixed size does not
    // stretch the drawing.
    return SizedBox.square(
      dimension: side,
      child: Center(
        child: CustomPaint(
          size: Size.square(side),
          painter: _DrawingPainter(
            drawing,
            opacity == 1 ? ink : ink.withValues(alpha: ink.a * opacity),
          ),
        ),
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  const _DrawingPainter(this.drawing, this.color);

  final List<String> drawing;
  final Color color;

  /// Each drawing is read once.
  static final _paths = <List<String>, ui.Path>{};

  @override
  void paint(Canvas canvas, Size size) {
    final path = _paths.putIfAbsent(drawing, () => readDrawing(drawing));
    canvas
      ..save()
      ..scale(size.width / 24, size.height / 24)
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_DrawingPainter old) =>
      old.drawing != drawing || old.color != color;
}

final _tokens = RegExp(r'[A-Za-z]|-?(?:\d*\.\d+|\d+)');

/// Reads SVG path data into one path: the commands the drawings use, M, L,
/// H, V, C, S, A and Z, in absolute and relative form. Anything else is a
/// [FormatException].
ui.Path readDrawing(List<String> drawing) {
  final path = ui.Path();
  for (final data in drawing) {
    final tokens = [for (final match in _tokens.allMatches(data)) match[0]!];
    var next = 0;
    var command = '';
    var at = Offset.zero;
    var start = Offset.zero;
    // The second control point of the last curve, for S.
    Offset? control;
    double number() => double.parse(tokens[next++]);
    while (next < tokens.length) {
      if (RegExp('[A-Za-z]').hasMatch(tokens[next])) command = tokens[next++];
      final relative = command == command.toLowerCase();
      final origin = relative ? at : Offset.zero;
      Offset point() => origin + Offset(number(), number());
      Offset? curve;
      switch (command.toUpperCase()) {
        case 'M':
          start = at = point();
          path.moveTo(at.dx, at.dy);
          // Further points of a move are lines.
          command = relative ? 'l' : 'L';
        case 'L':
          at = point();
          path.lineTo(at.dx, at.dy);
        case 'H':
          at = Offset(origin.dx + number(), at.dy);
          path.lineTo(at.dx, at.dy);
        case 'V':
          at = Offset(at.dx, origin.dy + number());
          path.lineTo(at.dx, at.dy);
        case 'C' || 'S':
          final first = command.toUpperCase() == 'C'
              ? point()
              : at * 2 - (control ?? at);
          final second = point();
          at = point();
          path.cubicTo(first.dx, first.dy, second.dx, second.dy, at.dx, at.dy);
          curve = second;
        case 'A':
          final radius = ui.Radius.elliptical(number(), number());
          final rotation = number();
          final large = number() == 1;
          final clockwise = number() == 1;
          at = point();
          path.arcToPoint(
            at,
            radius: radius,
            rotation: rotation,
            largeArc: large,
            clockwise: clockwise,
          );
        case 'Z':
          path.close();
          at = start;
        default:
          throw FormatException('Unknown command "$command"', data);
      }
      control = curve;
    }
  }
  return path;
}

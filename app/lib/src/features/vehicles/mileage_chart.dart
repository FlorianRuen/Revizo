import 'package:material_ui/material_ui.dart';
import 'package:revizo_core/revizo_core.dart';

import '../../../l10n/app_localizations.dart';
import '../../formatting/formats.dart';
import '../../theme/tokens.dart';

/// The car's mileage at each maintenance, as a line (spec 0012, R4).
/// Drawn with a [CustomPaint], as Envelo draws its charts: no charting
/// package.
class MileageChart extends StatefulWidget {
  const MileageChart({super.key, required this.points});

  /// Oldest first, at least two.
  final List<MileagePoint> points;

  @override
  State<MileageChart> createState() => _MileageChartState();
}

class _MileageChartState extends State<MileageChart> {
  int? _selected;

  static const _height = 180.0;
  static const _axisWidth = 72.0;
  static const _axisHeight = 24.0;

  @override
  void didUpdateWidget(MileageChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.points != widget.points) _selected = null;
  }

  void _select(Offset position, Size size) {
    final positions = _positions(widget.points, _plot(size));
    var nearest = 0;
    for (var i = 1; i < positions.length; i++) {
      if ((positions[i].dx - position.dx).abs() <
          (positions[nearest].dx - position.dx).abs()) {
        nearest = i;
      }
    }
    setState(() => _selected = nearest);
  }

  static Rect _plot(Size size) => Rect.fromLTRB(
    _axisWidth,
    Space.s,
    size.width - Space.s,
    size.height - _axisHeight,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final points = widget.points;
    final first = points.first;
    final last = points.last;
    final selected = _selected == null ? null : points[_selected!];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: Space.xl,
          child: selected == null
              ? null
              : Text(
                  '${formatDate(context, selected.date)} · '
                  '${formatMileage(context, selected.mileage)}',
                  key: const Key('chartSelection'),
                  style: theme.textTheme.labelLarge,
                ),
        ),
        Semantics(
          label: l10n.mileageChartDescription(
            formatMileage(context, first.mileage),
            formatDate(context, first.date),
            formatMileage(context, last.mileage),
            formatDate(context, last.date),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, _height);
              return GestureDetector(
                onTapDown: (details) => _select(details.localPosition, size),
                onHorizontalDragUpdate: (details) =>
                    _select(details.localPosition, size),
                child: CustomPaint(
                  key: const Key('mileageChart'),
                  size: size,
                  painter: _ChartPainter(
                    points: points,
                    selected: _selected,
                    line: theme.colorScheme.primary,
                    grid: theme.colorScheme.outlineVariant,
                    surface: theme.colorScheme.surfaceContainerLow,
                    labelStyle: theme.textTheme.labelSmall!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    minLabel: formatMileage(context, _minOf(points)),
                    maxLabel: formatMileage(context, _maxOf(points)),
                    firstLabel: formatShortMonthYear(context, first.date),
                    lastLabel: formatShortMonthYear(context, last.date),
                    textDirection: Directionality.of(context),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

int _minOf(List<MileagePoint> points) =>
    points.map((p) => p.mileage).reduce((a, b) => a < b ? a : b);
int _maxOf(List<MileagePoint> points) =>
    points.map((p) => p.mileage).reduce((a, b) => a > b ? a : b);

/// Where each point is drawn in [plot]: dates along x, mileage along y.
List<Offset> _positions(List<MileagePoint> points, Rect plot) {
  final start = points.first.date;
  final days = start.daysUntil(points.last.date);
  final low = _minOf(points);
  final high = _maxOf(points);
  return [
    for (final (index, point) in points.indexed)
      Offset(
        days == 0
            ? plot.left + plot.width * index / (points.length - 1)
            : plot.left + plot.width * start.daysUntil(point.date) / days,
        high == low
            ? plot.center.dy
            : plot.bottom - plot.height * (point.mileage - low) / (high - low),
      ),
  ];
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.selected,
    required this.line,
    required this.grid,
    required this.surface,
    required this.labelStyle,
    required this.minLabel,
    required this.maxLabel,
    required this.firstLabel,
    required this.lastLabel,
    required this.textDirection,
  });

  final List<MileagePoint> points;
  final int? selected;
  final Color line;
  final Color grid;
  final Color surface;
  final TextStyle labelStyle;
  final String minLabel;
  final String maxLabel;
  final String firstLabel;
  final String lastLabel;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = _MileageChartState._plot(size);
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    canvas
      ..drawLine(plot.topLeft, plot.topRight, gridPaint)
      ..drawLine(plot.bottomLeft, plot.bottomRight, gridPaint);

    void label(String text, Offset anchor, {required Alignment align}) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: labelStyle),
        textDirection: textDirection,
        maxLines: 1,
      )..layout();
      final offset = Offset(
        anchor.dx - painter.width * (align.x + 1) / 2,
        anchor.dy - painter.height * (align.y + 1) / 2,
      );
      painter.paint(canvas, offset);
    }

    label(
      maxLabel,
      Offset(plot.left - Space.s, plot.top),
      align: Alignment.centerRight,
    );
    label(
      minLabel,
      Offset(plot.left - Space.s, plot.bottom),
      align: Alignment.centerRight,
    );
    label(
      firstLabel,
      Offset(plot.left, plot.bottom + Space.xs),
      align: Alignment.topLeft,
    );
    label(
      lastLabel,
      Offset(plot.right, plot.bottom + Space.xs),
      align: Alignment.topRight,
    );

    final positions = _positions(points, plot);
    final path = Path()..moveTo(positions.first.dx, positions.first.dy);
    for (final position in positions.skip(1)) {
      path.lineTo(position.dx, position.dy);
    }
    final area = Path.from(path)
      ..lineTo(positions.last.dx, plot.bottom)
      ..lineTo(positions.first.dx, plot.bottom)
      ..close();
    canvas
      ..drawPath(area, Paint()..color = line.withValues(alpha: 0.12))
      ..drawPath(
        path,
        Paint()
          ..color = line
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    for (final (index, position) in positions.indexed) {
      final isSelected = index == selected;
      canvas
        ..drawCircle(position, isSelected ? 7 : 4.5, Paint()..color = line)
        ..drawCircle(position, isSelected ? 3.5 : 2, Paint()..color = surface);
    }
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.points != points ||
      old.selected != selected ||
      old.line != line ||
      old.labelStyle != labelStyle;
}

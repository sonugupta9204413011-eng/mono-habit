import 'package:material_ui/material_ui.dart';
import '../theme/mono_theme.dart';

class MonoBarDatum {
  const MonoBarDatum({required this.label, required this.value});
  final String label;
  final double value; // 0.0 - 1.0
}

/// Minimal monochrome vertical bar chart with rounded caps and subtle baseline.
class MonoBarChart extends StatelessWidget {
  const MonoBarChart({
    super.key,
    required this.data,
    this.height = 156,
  });

  final List<MonoBarDatum> data;
  final double height;

  @override
  Widget build(BuildContext context) {
    final trackColor = context.monoSurfaceMuted;
    final fillColor = context.monoInk;
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < data.length; i++)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: data.length > 10 ? 2 : 5,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final maxBarHeight = constraints.maxHeight;
                          final targetH =
                              (data[i].value.clamp(0.0, 1.0) * maxBarHeight)
                                  .clamp(0.0, maxBarHeight);
                          return Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Container(
                                width: double.infinity,
                                height: maxBarHeight,
                                decoration: BoxDecoration(
                                  color: trackColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 420),
                                curve: Curves.easeOutCubic,
                                width: double.infinity,
                                height: targetH,
                                decoration: BoxDecoration(
                                  color: fillColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data[i].label,
                      style: labelStyle,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Crisp monochrome trend line chart with subtle shaded area below.
class MonoTrendChart extends StatelessWidget {
  const MonoTrendChart({
    super.key,
    required this.values,
    this.height = 128,
  });

  final List<double> values; // 0.0 - 1.0
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TrendPainter(
          values: values,
          lineColor: context.monoInk,
          gridColor: context.monoBorder,
          fillColor: context.monoInk.withValues(alpha: 0.08),
          pointInnerColor: context.monoSurfaceElevated,
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
    required this.fillColor,
    required this.pointInnerColor,
  });

  final List<double> values;
  final Color lineColor;
  final Color gridColor;
  final Color fillColor;
  final Color pointInnerColor;

  @override
  void paint(Canvas canvas, Size size) {
    const padTop = 10.0;
    const padBottom = 10.0;
    final drawH = size.height - padTop - padBottom;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (final frac in [0.0, 0.5, 1.0]) {
      final y = padTop + drawH * (1 - frac);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.length < 2) return;

    final stepX = size.width / (values.length - 1);
    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = stepX * i;
      final y = padTop + drawH * (1 - values[i].clamp(0.0, 1.0));
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final midX = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }

    final areaPath = Path.from(linePath)
      ..lineTo(points.last.dx, padTop + drawH)
      ..lineTo(points.first.dx, padTop + drawH)
      ..close();

    canvas.drawPath(areaPath, Paint()..color = fillColor);

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Highlight last point cleanly.
    final last = points.last;
    canvas.drawCircle(last, 4.5, Paint()..color = lineColor);
    canvas.drawCircle(last, 2.2, Paint()..color = pointInnerColor);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.lineColor != lineColor;
}

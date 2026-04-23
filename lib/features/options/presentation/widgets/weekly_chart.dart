import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class WeeklyChart extends StatefulWidget {
  final List<double> data; // 7 values for Sun–Sat
  final Color lineColor;
  final double maxY;

  const WeeklyChart({
    super.key,
    required this.data,
    required this.lineColor,
    this.maxY = 4,
  });

  @override
  State<WeeklyChart> createState() => _WeeklyChartState();
}

class _WeeklyChartState extends State<WeeklyChart> {
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 140,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final chartWidth = constraints.maxWidth;
              final chartHeight = 120.0;
              final stepX = chartWidth / 6;

              return GestureDetector(
                onTapDown: (details) => _handleTouch(details.localPosition, stepX),
                onPanUpdate: (details) => _handleTouch(details.localPosition, stepX),
                onPanEnd: (_) => setState(() => _touchedIndex = null),
                onTapUp: (_) => Future.delayed(
                  const Duration(seconds: 2),
                  () { if (mounted) setState(() => _touchedIndex = null); },
                ),
                child: CustomPaint(
                  size: Size(chartWidth, chartHeight),
                  painter: _ChartPainter(
                    data: widget.data,
                    lineColor: widget.lineColor,
                    maxY: widget.maxY,
                    touchedIndex: _touchedIndex,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text('Sun', style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
            Text('Mon', style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
            Text('Tue', style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
            Text('Wed', style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
            Text('Thu', style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
            Text('Fri', style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
            Text('Sat', style: TextStyle(color: AppColors.textTertiary, fontSize: 11)),
          ],
        ),
      ],
    );
  }

  void _handleTouch(Offset pos, double stepX) {
    final index = (pos.dx / stepX).round().clamp(0, 6);
    setState(() => _touchedIndex = index);
  }
}

class _ChartPainter extends CustomPainter {
  final List<double> data;
  final Color lineColor;
  final double maxY;
  final int? touchedIndex;

  _ChartPainter({
    required this.data,
    required this.lineColor,
    required this.maxY,
    this.touchedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stepX = size.width / 6;
    final chartHeight = size.height - 20; // leave top space for tooltip

    // Grid lines + Y labels
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..strokeWidth = 1;

    for (int i = 0; i <= maxY.toInt(); i++) {
      final y = chartHeight - (i / maxY * chartHeight);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);

      final textPainter = TextPainter(
        text: TextSpan(
          text: '$i',
          style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(-2, y - 14));
    }

    if (data.length < 7) return;

    // Line path
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    final points = <Offset>[];

    for (int i = 0; i < 7; i++) {
      final x = i * stepX;
      final y = chartHeight - (data[i].clamp(0, maxY) / maxY * chartHeight);
      points.add(Offset(x, y));
    }

    path.moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, linePaint);

    // Data points
    for (int i = 0; i < points.length; i++) {
      final isActive = touchedIndex == i;
      final dotRadius = isActive ? 7.0 : 4.0;

      // Outer glow for active
      if (isActive) {
        canvas.drawCircle(
          points[i],
          12,
          Paint()..color = lineColor.withOpacity(0.15),
        );
      }

      // White outline
      canvas.drawCircle(
        points[i],
        dotRadius + 1.5,
        Paint()..color = Colors.white.withOpacity(isActive ? 0.9 : 0.3),
      );

      // Dot fill
      canvas.drawCircle(
        points[i],
        dotRadius,
        Paint()..color = isActive ? lineColor : const Color(0xFF16162E),
      );

      // Tooltip
      if (isActive) {
        _drawTooltip(canvas, points[i], data[i], i);
      }
    }
  }

  void _drawTooltip(Canvas canvas, Offset point, double value, int dayIndex) {
    final days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final label = '${days[dayIndex]}\nvalue : ${value.toInt()}';

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(color: Colors.white, fontSize: 11, height: 1.4),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();

    final bgWidth = textPainter.width + 20;
    final bgHeight = textPainter.height + 12;
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(point.dx, point.dy - 35),
        width: bgWidth,
        height: bgHeight,
      ),
      const Radius.circular(8),
    );

    canvas.drawRRect(bgRect, Paint()..color = const Color(0xFF2A2A4A));
    canvas.drawRRect(
      bgRect,
      Paint()
        ..color = Colors.white.withOpacity(0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    textPainter.paint(
      canvas,
      Offset(
        point.dx - textPainter.width / 2,
        point.dy - 35 - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) =>
      oldDelegate.touchedIndex != touchedIndex ||
      oldDelegate.data != data;
}

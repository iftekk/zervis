import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import 'dart:math' as math;

class CircularTimer extends StatelessWidget {
  final double progress; // 0.0 to 1.0

  const CircularTimer({
    super.key,
    this.progress = 0.7, // Dummy progress for design view
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.accentPurple.withOpacity(0.1),
            blurRadius: 40,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Ring
          SizedBox(
            width: 260,
            height: 260,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 8,
              color: Colors.white.withOpacity(0.05),
            ),
          ),
          // Active Neon Ring
          SizedBox(
            width: 260,
            height: 260,
            child: CustomPaint(
              painter: GlowPainter(progress: progress),
            ),
          ),
          // Timer Text
          Text(
            "00:00",
            style: GoogleFonts.michroma(
              color: Colors.white,
              fontSize: 64,
              fontWeight: FontWeight.bold,
              letterSpacing: -2,
            ),
          ),
        ],
      ),
    );
  }
}

class GlowPainter extends CustomPainter {
  final double progress;

  GlowPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = AppColors.accentPurple
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Rect rect = Rect.fromLTWH(0, 0, size.width, size.height);
    
    // Draw the main arc
    canvas.drawArc(
      rect,
      -math.pi / 2, // Start from top
      2 * math.pi * progress,
      false,
      paint,
    );
    
    // Draw glows
    final Paint glowPaint = Paint()
      ..color = AppColors.accentPurple.withOpacity(0.3)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, glowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

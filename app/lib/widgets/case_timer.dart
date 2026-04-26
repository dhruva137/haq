import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:haq/app/theme.dart';

class CaseTimer extends StatelessWidget {
  final DateTime deadline;
  final int totalDays;
  final bool compact;
  const CaseTimer({super.key, required this.deadline, this.totalDays = 14, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final remaining = deadline.difference(now).inDays.clamp(0, totalDays);
    final progress = remaining / totalDays;
    final isUrgent = remaining < 3;
    final color = isUrgent ? HaqTheme.danger : HaqTheme.accentPrimary;

    final size = compact ? 80.0 : 120.0;
    final fontSize = compact ? 32.0 : 44.0;
    final labelSize = compact ? 9.0 : 11.0;

    return SizedBox(
      height: size,
      width: size,
      child: CustomPaint(
        painter: _TimerArcPainter(
          progress: progress,
          activeColor: color,
          isUrgent: isUrgent,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$remaining',
                style: GoogleFonts.bebasNeue(fontSize: fontSize, color: color, height: 1.0),
              ),
              Text(
                remaining == 1 ? 'DAY' : 'DAYS',
                style: GoogleFonts.jetBrainsMono(fontSize: labelSize, color: color, letterSpacing: 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerArcPainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final bool isUrgent;

  _TimerArcPainter({
    required this.progress,
    required this.activeColor,
    required this.isUrgent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;

    // Background track
    final bgPaint = Paint()
      ..color = const Color(0xFF1E2D20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    canvas.drawCircle(center, radius, bgPaint);

    // Tick marks (14 ticks for 14 days)
    final tickPaint = Paint()
      ..color = const Color(0xFF2A3D2C)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 14; i++) {
      final angle = -pi / 2 + (2 * pi * i / 14);
      final outerPoint = Offset(
        center.dx + (radius + 2) * cos(angle),
        center.dy + (radius + 2) * sin(angle),
      );
      final innerPoint = Offset(
        center.dx + (radius - 4) * cos(angle),
        center.dy + (radius - 4) * sin(angle),
      );
      canvas.drawLine(innerPoint, outerPoint, tickPaint);
    }

    // Active arc
    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      activePaint,
    );

    // Glow dot at the end of the arc
    if (progress > 0) {
      final dotAngle = -pi / 2 + 2 * pi * progress;
      final dotPoint = Offset(
        center.dx + radius * cos(dotAngle),
        center.dy + radius * sin(dotAngle),
      );

      // Glow
      canvas.drawCircle(
        dotPoint, 6,
        Paint()..color = activeColor.withOpacity(0.3),
      );
      // Dot
      canvas.drawCircle(
        dotPoint, 3,
        Paint()..color = activeColor,
      );
    }
  }

  @override
  bool shouldRepaint(_TimerArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.activeColor != activeColor;
}

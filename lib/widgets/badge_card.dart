import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../engine/retention.dart';
import '../theme.dart';

/// A collectible badge card, drawn entirely with Canvas — no image
/// assets. Gold for milestone badges, silver and bronze for the
/// streak tiers, grey when locked.
class BadgeCard extends StatelessWidget {
  final BadgeDef badge;
  final bool earned;

  const BadgeCard({super.key, required this.badge, required this.earned});

  Color get _medalColor {
    if (!earned) return const Color(0xFF3A4566);
    return switch (badge.id) {
      'streak_3' => const Color(0xFFB0793F),
      'streak_7' => const Color(0xFFC0C8D8),
      'streak_30' => AppTheme.gold,
      _ => AppTheme.gold,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(
          color: earned ? AppTheme.gold : AppTheme.border,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(
            size: const Size(72, 84),
            painter: _BadgePainter(
              medalColor: _medalColor,
              earned: earned,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            badge.title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            badge.description,
            style: const TextStyle(color: AppTheme.secondary, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  final Color medalColor;
  final bool earned;

  _BadgePainter({required this.medalColor, required this.earned});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, 34);
    // Ribbon.
    final ribbonPaint = Paint()
      ..color = earned ? const Color(0xFF8A6D2F) : const Color(0xFF2A3352)
      ..style = PaintingStyle.fill;
    final leftRibbon = Path()
      ..moveTo(center.dx - 16, center.dy - 6)
      ..lineTo(center.dx - 26, size.height - 6)
      ..lineTo(center.dx - 14, size.height)
      ..lineTo(center.dx - 6, size.height - 10)
      ..close();
    final rightRibbon = Path()
      ..moveTo(center.dx + 16, center.dy - 6)
      ..lineTo(center.dx + 26, size.height - 6)
      ..lineTo(center.dx + 14, size.height)
      ..lineTo(center.dx + 6, size.height - 10)
      ..close();
    canvas.drawPath(leftRibbon, ribbonPaint);
    canvas.drawPath(rightRibbon, ribbonPaint);
    // Medal.
    final medalPaint = Paint()
      ..color = medalColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 26, medalPaint);
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, 22, ringPaint);
    if (earned) {
      _drawStar(canvas, center, 13, AppTheme.onGold);
    } else {
      _drawLock(canvas, center);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawLock(Canvas canvas, Offset center) {
    final paint = Paint()
      ..color = const Color(0xFF93A0BE)
      ..style = PaintingStyle.fill;
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center + const Offset(0, 6), width: 22, height: 18),
      const Radius.circular(4),
    );
    canvas.drawRRect(body, paint);
    final shackle = Paint()
      ..color = const Color(0xFF93A0BE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawArc(
      Rect.fromCenter(center: center + const Offset(0, -2), width: 16, height: 16),
      math.pi,
      math.pi,
      false,
      shackle,
    );
  }

  @override
  bool shouldRepaint(_BadgePainter oldDelegate) =>
      oldDelegate.medalColor != medalColor || oldDelegate.earned != earned;
}

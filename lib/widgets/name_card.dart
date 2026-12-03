import 'package:flutter/material.dart';

import '../data/hanja_meaning_gloss.dart';
import '../engine/english_reason.dart';
import '../engine/romanization.dart';
import '../models.dart';
import '../theme.dart';

/// Shareable name-card designs. All visuals are drawn with widgets
/// and Canvas — no image assets, no bundled fonts.
enum NameCardDesign { classic, calligraphy, dojang }

/// Card aspect ratios for sharing: square, story (9:16), card (4:5).
enum NameCardRatio { square, story, card }

extension NameCardRatioX on NameCardRatio {
  double get aspect => switch (this) {
        NameCardRatio.square => 1.0,
        NameCardRatio.story => 9 / 16,
        NameCardRatio.card => 4 / 5,
      };
}

/// Background colors offered for the classic and seal designs.
const List<Color> nameCardBackgrounds = [
  AppTheme.bg,
  Color(0xFF2A1A3E),
  Color(0xFF0E2A28),
  Color(0xFF1C1C22),
];

/// The shareable name card, rendered to PNG via a RepaintBoundary on
/// the detail screen.
class NameCard extends StatelessWidget {
  final NameAnalysis analysis;
  final NameCardDesign design;
  final NameCardRatio ratio;
  final Color backgroundColor;

  const NameCard({
    super.key,
    required this.analysis,
    this.design = NameCardDesign.classic,
    this.ratio = NameCardRatio.square,
    this.backgroundColor = AppTheme.bg,
  });

  @override
  Widget build(BuildContext context) {
    final a = analysis;
    final romanized = romanizeFullName(a.surname, a.givenName);
    final reason = englishReason(a);
    final isCalligraphy = design == NameCardDesign.calligraphy;
    final textColor = isCalligraphy ? const Color(0xFF2B2620) : AppTheme.text;
    final mutedColor =
        isCalligraphy ? const Color(0xFF7A6F5C) : AppTheme.secondary;
    final accentColor =
        isCalligraphy ? const Color(0xFF9A7B2E) : AppTheme.gold;
    final borderColor =
        isCalligraphy ? const Color(0xFF9A7B2E) : AppTheme.gold;
    final bg = isCalligraphy ? const Color(0xFFF7F2E7) : backgroundColor;

    final content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 8),
        Icon(Icons.auto_awesome, color: accentColor, size: 28),
        const SizedBox(height: 8),
        Text(
          'YOUR KOREAN NAME',
          style: TextStyle(
            color: mutedColor,
            fontSize: 11,
            letterSpacing: 2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          a.fullName,
          style: TextStyle(
            color: textColor,
            fontSize: 40,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          a.hanjaName,
          style: TextStyle(color: accentColor, fontSize: 20),
        ),
        const SizedBox(height: 4),
        Text(
          romanized,
          style: TextStyle(color: mutedColor, fontSize: 16),
        ),
        if (design == NameCardDesign.dojang) ...[
          const SizedBox(height: 16),
          CustomPaint(
            size: const Size(110, 110),
            painter: DojangSealPainter(
              text: a.hanjaName.isEmpty ? a.fullName : a.hanjaName,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Divider(color: isCalligraphy ? const Color(0xFFD8CDB4) : AppTheme.border),
        const SizedBox(height: 12),
        for (final pick in a.picks)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${pick.syllable} · ${pick.char} — ${englishMeaning(pick)}',
              style: TextStyle(color: textColor, fontSize: 14),
            ),
          ),
        if (reason.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            reason,
            style: TextStyle(
              color: accentColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 16),
        Text(
          'Make Korean Name · Saju-balanced',
          style: TextStyle(color: mutedColor, fontSize: 11),
        ),
        const SizedBox(height: 8),
      ],
    );

    // The card keeps its exact aspect ratio for sharing, so the
    // content scales down to fit instead of overflowing the box.
    final fitted = FittedBox(
      fit: BoxFit.scaleDown,
      child: content,
    );

    return SizedBox(
      width: 320,
      child: AspectRatio(
        aspectRatio: ratio.aspect,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: isCalligraphy
                ? null
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [const Color(0xFF1D2A52), backgroundColor],
                  ),
            color: isCalligraphy ? bg : null,
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
            border: Border.all(color: borderColor),
          ),
          child: design == NameCardDesign.calligraphy
              ? Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius:
                        BorderRadius.circular(AppTheme.cardRadius - 8),
                    border: Border.all(
                      color: const Color(0xFF9A7B2E),
                      width: 1,
                    ),
                  ),
                  child: fitted,
                )
              : fitted,
        ),
      ),
    );
  }
}

/// A vermilion dojang (Korean seal) with the name's hanja stacked
/// vertically in white, drawn with Canvas.
class DojangSealPainter extends CustomPainter {
  final String text;
  const DojangSealPainter({required this.text});

  @override
  void paint(Canvas canvas, Size size) {
    const sealRed = Color(0xFFC73E2E);
    final outer = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(14),
    );
    canvas.drawRRect(
      outer,
      Paint()
        ..color = sealRed
        ..style = PaintingStyle.fill,
    );
    final inner = RRect.fromRectAndRadius(
      const Offset(6, 6) & Size(size.width - 12, size.height - 12),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      inner,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final chars = text.split('');
    final count = chars.length;
    if (count == 0) return;
    final cellHeight = (size.height - 24) / count;
    for (var i = 0; i < count; i++) {
      final painter = TextPainter(
        text: TextSpan(
          text: chars[i],
          style: const TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: size.width - 24);
      final y = 12 + i * cellHeight + (cellHeight - painter.height) / 2;
      painter.paint(
        canvas,
        Offset((size.width - painter.width) / 2, y),
      );
    }
  }

  @override
  bool shouldRepaint(DojangSealPainter oldDelegate) =>
      oldDelegate.text != text;
}

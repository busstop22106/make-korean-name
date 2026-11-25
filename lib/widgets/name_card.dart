import 'package:flutter/material.dart';

import '../data/hanja_meaning_gloss.dart';
import '../engine/english_reason.dart';
import '../engine/romanization.dart';
import '../models.dart';
import '../theme.dart';

/// The shareable name card: gold on navy, rendered to PNG via a
/// RepaintBoundary on the detail screen.
class NameCard extends StatelessWidget {
  final NameAnalysis analysis;

  const NameCard({super.key, required this.analysis});

  @override
  Widget build(BuildContext context) {
    final a = analysis;
    final romanized =
        romanizeFullName(a.surname, a.givenName);
    final reason = englishReason(a);
    return Container(
      width: 320,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1D2A52), AppTheme.bg],
        ),
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: AppTheme.gold),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.auto_awesome, color: AppTheme.gold, size: 28),
          const SizedBox(height: 8),
          const Text(
            'YOUR KOREAN NAME',
            style: TextStyle(
              color: AppTheme.secondary,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            a.fullName,
            style: const TextStyle(
              color: AppTheme.text,
              fontSize: 40,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            a.hanjaName,
            style: const TextStyle(color: AppTheme.gold, fontSize: 20),
          ),
          const SizedBox(height: 4),
          Text(
            romanized,
            style: const TextStyle(color: AppTheme.secondary, fontSize: 16),
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.border),
          const SizedBox(height: 12),
          for (final pick in a.picks)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${pick.syllable} · ${pick.char} — ${englishMeaning(pick)}',
                style: const TextStyle(color: AppTheme.text, fontSize: 14),
              ),
            ),
          if (reason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              reason,
              style: const TextStyle(
                color: AppTheme.gold,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Make Korean Name · Saju-balanced',
            style: TextStyle(color: AppTheme.secondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

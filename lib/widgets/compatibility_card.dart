import 'package:flutter/material.dart';

import '../theme.dart';

/// The shareable compatibility result card: two names, the
/// percentage, the verdict, and the element-balance score. The
/// parent screen wraps it in a RepaintBoundary to share it as an
/// image. Image-only — no links.
class CompatibilityCard extends StatelessWidget {
  final String nameA;
  final String nameB;
  final int percent;
  final String verdict;
  final int? elementScore;
  final String? elementBand;

  const CompatibilityCard({
    super.key,
    required this.nameA,
    required this.nameB,
    required this.percent,
    required this.verdict,
    this.elementScore,
    this.elementBand,
  });

  @override
  Widget build(BuildContext context) {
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
        children: [
          const Icon(Icons.favorite, color: AppTheme.gold, size: 28),
          const SizedBox(height: 8),
          const Text(
            'COMPATIBILITY',
            style: TextStyle(
              color: AppTheme.secondary,
              fontSize: 11,
              letterSpacing: 2,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$nameA  ♥  $nameB',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              color: AppTheme.gold,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '$percent%',
              style: const TextStyle(
                color: AppTheme.onGold,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            verdict,
            style: const TextStyle(fontSize: 14, height: 1.5),
            textAlign: TextAlign.center,
          ),
          if (elementScore != null) ...[
            const SizedBox(height: 12),
            Text(
              'Element balance: $elementScore / 100'
              '${elementBand != null ? ' · $elementBand' : ''}',
              style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Make Korean Name · For fun',
            style: TextStyle(color: AppTheme.secondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

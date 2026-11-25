import 'package:flutter/material.dart';

import '../data/hanja_meaning_gloss.dart';
import '../engine/english_reason.dart';
import '../engine/romanization.dart';
import '../engine/scored_name.dart';
import '../models.dart';
import '../services/ad_service.dart';
import '../theme.dart';
import 'detail_screen.dart';

class ResultsScreen extends StatelessWidget {
  final String englishName;
  final List<ScoredName> results;

  const ResultsScreen({
    super.key,
    required this.englishName,
    required this.results,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Korean names')),
      body: Column(
        children: [
          Expanded(
            child: results.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No names could be generated. Please try a different spelling.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final scored = results[index];
                      return _ResultCard(
                        rank: index + 1,
                        analysis: scored.analysis,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  DetailScreen(scored: scored),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
          const BannerAdWidget(),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final int rank;
  final NameAnalysis analysis;
  final VoidCallback onTap;

  const _ResultCard({
    required this.rank,
    required this.analysis,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final a = analysis;
    final reason = englishReason(a);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: AppTheme.gold,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$rank',
                      style: const TextStyle(
                        color: AppTheme.onGold,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${a.fullName}  ${a.hanjaName}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          romanizeFullName(a.surname, a.givenName),
                          style: const TextStyle(
                            color: AppTheme.secondary,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${a.total.round()}',
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        'score',
                        style: TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                a.picks
                    .map((p) =>
                        '${p.syllable} · ${p.char} — ${englishMeaning(p)}')
                    .join('  |  '),
                style: const TextStyle(fontSize: 14, height: 1.5),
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
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

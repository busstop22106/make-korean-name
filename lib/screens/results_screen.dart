import 'package:flutter/material.dart';

import '../data/hanja_meaning_gloss.dart';
import '../engine/english_reason.dart';
import '../engine/romanization.dart';
import '../engine/scored_name.dart';
import '../l10n/strings.dart';
import '../models.dart';
import '../services/ad_service.dart';
import '../theme.dart';
import '../widgets/listen_button.dart';
import 'detail_screen.dart';

class ResultsScreen extends StatelessWidget {
  final String englishName;
  final List<ScoredName> results;
  final bool deterministic;

  const ResultsScreen({
    super.key,
    required this.englishName,
    required this.results,
    this.deterministic = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(Strings.resultsTitle)),
      body: Column(
        children: [
          if (deterministic)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: 10,
                horizontal: 16,
              ),
              color: AppTheme.card,
              child: Text(
                Strings.resultsDeterministic,
                style: const TextStyle(color: AppTheme.gold, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ),
          Expanded(
            child: results.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        Strings.resultsEmpty,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: AppTheme.pagePadding(context, 16),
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
                      Text(
                        Strings.scoreLabel,
                        style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  ListenIconButton(
                    text: a.fullName,
                    onUnavailable: () =>
                        ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(Strings.ttsUnavailable)),
                    ),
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

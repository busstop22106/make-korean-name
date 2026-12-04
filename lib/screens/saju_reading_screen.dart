import 'package:flutter/material.dart';

import '../engine/english_reason.dart';
import '../engine/fortune.dart';
import '../engine/saju.dart';
import '../models.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/section_label.dart';
import 'daily_fortune_screen.dart';

/// The full saju reading: pillars, day master, ten gods, element
/// balance, luck pillars, and a plain-English interpretation.
/// Simplified and framed as a cultural guide, not a prediction.
class SajuReadingScreen extends StatelessWidget {
  final BabyInfo baby;

  const SajuReadingScreen({super.key, required this.baby});

  @override
  Widget build(BuildContext context) {
    final saju = computeSaju(baby);
    final tenGods = tenGodsOf(saju);
    final pillars = luckPillars(saju, baby.gender, baby.birth);
    final interpretation = sajuInterpretation(saju);
    final maxCount = saju.elementCounts.values
        .reduce((a, b) => a > b ? a : b);
    return Scaffold(
      appBar: AppBar(title: Text(Strings.sajuReadingTitle)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _pillarCard(Strings.pillarYear, saju.year),
                const SizedBox(width: 8),
                _pillarCard(Strings.pillarMonth, saju.month),
                const SizedBox(width: 8),
                _pillarCard(Strings.pillarDay, saju.day),
                const SizedBox(width: 8),
                _pillarCard(Strings.pillarHour, saju.hour),
              ],
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.dayMasterLabel),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${saju.dayMaster} (${elementNamesEn[saju.dayElement] ?? saju.dayElement})',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      saju.strongBody
                          ? Strings.sajuStrongBody
                          : Strings.sajuWeakBody,
                      style: const TextStyle(color: AppTheme.secondary),
                    ),
                    const SizedBox(height: 8),
                    Text(sajuSummaryEn(saju)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.tenGodsLabel),
            Card(
              child: Column(
                children: [
                  for (final entry in tenGods)
                    ListTile(
                      title: Text(
                        '${entry.pillar}: ${entry.stem} (${entry.element})',
                      ),
                      subtitle: Text(
                        '${entry.tenGod} — ${tenGodGlossEn[entry.tenGod] ?? ''}',
                        style: const TextStyle(color: AppTheme.secondary),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.balanceLabel),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    for (final element in ['목', '화', '토', '금', '수'])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 64,
                              child: Text(elementLabelEn(element)),
                            ),
                            Expanded(
                              child: LinearProgressIndicator(
                                value: maxCount == 0
                                    ? 0
                                    : (saju.elementCounts[element] ?? 0) /
                                        maxCount,
                                backgroundColor: AppTheme.border,
                                color: AppTheme.gold,
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('${saju.elementCounts[element] ?? 0}'),
                          ],
                        ),
                      ),
                    if (saju.yongsin != null)
                      Text(
                        'Balancing energy: ${elementLabelEn(saju.yongsin!)}'
                        '${saju.huishin != null ? ', support: ${elementLabelEn(saju.huishin!)}' : ''}',
                        style: const TextStyle(color: AppTheme.gold),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.luckPillarsLabel),
            Text(
              Strings.luckPillarsNote,
              style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final pillar in pillars)
                    ListTile(
                      title: Text(
                        '${Strings.luckAgeRange(
                          pillar.startAge,
                          pillar.startAge + 9,
                        )}: ${pillar.pillar.label}',
                      ),
                      subtitle: Text(
                        elementLabelEn(pillar.element),
                        style: const TextStyle(color: AppTheme.secondary),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.readingLabel),
            for (final paragraph in interpretation)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  paragraph,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
              ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => DailyFortuneScreen(baby: baby),
                  ),
                );
              },
              child: Text(Strings.exploreDaily),
            ),
            const SizedBox(height: 16),
            Text(
              Strings.detailFooter,
              style: const TextStyle(color: AppTheme.secondary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillarCard(String label, SajuPillar? pillar) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(color: AppTheme.secondary, fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              pillar?.label ?? '—',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

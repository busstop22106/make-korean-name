import 'package:flutter/material.dart';

import '../data/hanja_meaning_gloss.dart';
import '../data/namesakes.dart';
import '../data/rankings.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/section_label.dart';

/// Browse bundled reference data: celebrity names with per-syllable
/// hanja meanings, the most popular names of the latest ranking year,
/// and the stories of the common surnames. Static data only — no
/// live trending.
class NamesakesScreen extends StatefulWidget {
  const NamesakesScreen({super.key});

  @override
  State<NamesakesScreen> createState() => _NamesakesScreenState();
}

class _NamesakesScreenState extends State<NamesakesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final celebrities = celebrityNames.where((c) {
      if (query.isEmpty) return true;
      return c.englishName.toLowerCase().contains(query) ||
          c.hangul.contains(_query.trim()) ||
          c.field.toLowerCase().contains(query);
    }).toList();
    final year = latestRankingYear;
    final ranking = rankingsByYear[year]!;
    final surnames = surnameStories.where((s) {
      if (query.isEmpty) return true;
      return s.surname.contains(_query.trim()) ||
          s.meaning.toLowerCase().contains(query);
    }).toList();
    return Scaffold(
      appBar: AppBar(title: Text(Strings.namesakesTitle)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: Strings.namesakesSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.namesakesCelebrities),
            for (final celebrity in celebrities)
              _celebrityCard(celebrity),
            const SizedBox(height: 20),
            SectionLabel(Strings.namesakesPopular(year)),
            Text(
              Strings.namesakesSource,
              style: const TextStyle(color: AppTheme.secondary, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _rankingList(Strings.genderBoy, ranking.boy)),
                const SizedBox(width: 12),
                Expanded(child: _rankingList(Strings.genderGirl, ranking.girl)),
              ],
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.namesakesSurnames),
            for (final story in surnames)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text('${story.surname} (${story.hanja})'),
                  subtitle: Text(
                    '${story.meaning} — ${story.origin}',
                    style: const TextStyle(color: AppTheme.secondary),
                  ),
                ),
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

  Widget _celebrityCard(CelebrityName celebrity) {
    final picks = namesakeMeanings(celebrity);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${celebrity.englishName} · ${celebrity.hangul}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  celebrity.field,
                  style: const TextStyle(
                    color: AppTheme.secondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (celebrity.hanja.isNotEmpty) ...[
              Text(
                celebrity.hanja,
                style: const TextStyle(color: AppTheme.gold, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text(
                picks
                    .where((p) => p.char.isNotEmpty)
                    .map((p) =>
                        '${p.syllable} · ${p.char} — ${englishMeaning(p)}')
                    .join('  |  '),
                style: const TextStyle(fontSize: 13, height: 1.5),
              ),
            ] else
              Text(
                Strings.namesakesNoHanja,
                style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
              ),
            if (celebrity.note.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                celebrity.note,
                style: const TextStyle(
                  color: AppTheme.secondary,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _rankingList(String label, List<RankEntry> entries) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        for (final entry in entries.take(10))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${entry.rank}. ${entry.name} (${entry.count})',
              style: const TextStyle(fontSize: 13),
            ),
          ),
      ],
    );
  }
}

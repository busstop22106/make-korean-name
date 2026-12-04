import 'package:flutter/material.dart';

import '../data/hanja_meaning_gloss.dart';
import '../engine/english_reason.dart';
import '../engine/romanization.dart';
import '../models.dart';
import '../services/favorites.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/section_label.dart';

/// Side-by-side comparison of saved names: totals, each dimension,
/// and the hanja meanings. The best value in each row is gold.
class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late Future<List<SavedName>> _future;
  final _selected = <int>{};

  @override
  void initState() {
    super.initState();
    _future = FavoritesService.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(Strings.compareTitle)),
      body: FutureBuilder<List<SavedName>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final names = snapshot.data ?? [];
          if (names.length < 2) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  Strings.compareEmpty,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final analyses = names.map((n) => n.toAnalysis()).toList();
          final picked = _selected
              .where((i) => i < analyses.length)
              .map((i) => analyses[i])
              .toList();
          return SingleChildScrollView(
            padding: AppTheme.pagePadding(context, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel(Strings.comparePick),
                for (var i = 0; i < analyses.length; i++)
                  CheckboxListTile(
                    value: _selected.contains(i),
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          if (_selected.length < 4) _selected.add(i);
                        } else {
                          _selected.remove(i);
                        }
                      });
                    },
                    title: Text(
                      '${analyses[i].fullName}  ${analyses[i].hanjaName}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      romanizeFullName(
                        analyses[i].surname,
                        analyses[i].givenName,
                      ),
                    ),
                    activeColor: AppTheme.gold,
                    checkColor: AppTheme.onGold,
                    contentPadding: EdgeInsets.zero,
                  ),
                const SizedBox(height: 8),
                if (picked.length >= 2) _comparisonTable(picked),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _comparisonTable(List<NameAnalysis> picked) {
    Widget cell(String text, {bool isBest = false}) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        child: Text(
          text,
          style: TextStyle(
            color: isBest ? AppTheme.gold : AppTheme.text,
            fontWeight: isBest ? FontWeight.w800 : FontWeight.w400,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final rows = <(String, List<String>, List<bool>)>[];
    double maxOf(List<double> values) =>
        values.reduce((a, b) => a > b ? a : b);
    void addRow(String label, List<double> values, {bool higherIsBetter = true}) {
      final best = higherIsBetter ? maxOf(values) : values.reduce((a, b) => a < b ? a : b);
      rows.add((
        label,
        values.map((v) => v.round().toString()).toList(),
        values.map((v) => v == best).toList(),
      ));
    }

    addRow(Strings.scoreLabel, picked.map((a) => a.total).toList());
    for (final key in ['suri', 'resource', 'sound', 'yinyang', 'usability']) {
      final dims = picked
          .map((a) => a.dimensions.firstWhere((d) => d.key == key))
          .toList();
      addRow(
        dimensionTitlesEn[key] ?? key,
        dims.map((d) => d.score).toList(),
      );
    }
    rows.add((
      Strings.hanjaMeanings,
      picked
          .map((a) => a.picks
              .map((p) => '${p.char} ${englishMeaning(p)}')
              .join(' · '))
          .toList(),
      List.filled(picked.length, false),
    ));
    final reasons = picked.map(englishReason).toList();
    rows.add((
      Strings.compareStrengths,
      reasons,
      List.filled(picked.length, false),
    ));

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder.all(color: AppTheme.border),
        children: [
          TableRow(
            children: [
              cell(''),
              for (final a in picked)
                cell('${a.fullName}\n${a.hanjaName}'),
            ],
          ),
          for (final (label, values, bests) in rows)
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 6,
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppTheme.secondary,
                      fontSize: 13,
                    ),
                  ),
                ),
                for (var i = 0; i < values.length; i++)
                  cell(values[i], isBest: bests[i]),
              ],
            ),
        ],
      ),
    );
  }
}

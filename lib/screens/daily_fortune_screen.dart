import 'package:flutter/material.dart';

import '../engine/english_reason.dart';
import '../engine/fortune.dart';
import '../engine/saju.dart';
import '../models.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/section_label.dart';

/// A free daily fortune, computed locally from the birth chart:
/// a 7-day strip, the day pillar, the day's relation to the day
/// master, a lucky color and a lucky number. For fun.
class DailyFortuneScreen extends StatefulWidget {
  final BabyInfo baby;
  const DailyFortuneScreen({super.key, required this.baby});

  @override
  State<DailyFortuneScreen> createState() => _DailyFortuneScreenState();
}

class _DailyFortuneScreenState extends State<DailyFortuneScreen> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selected = DateTime(now.year, now.month, now.day);
  }

  String _weekdayLabel(DateTime date) => Strings.weekdayShort(date.weekday);

  @override
  Widget build(BuildContext context) {
    final saju = computeSaju(widget.baby);
    final fortune = dailyFortune(_selected, saju);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = List.generate(7, (i) => today.add(Duration(days: i)));
    return Scaffold(
      appBar: AppBar(title: Text(Strings.dailyTitle)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Strings.dailyForFun,
              style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final day in days)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ChoiceChip(
                        label: Text(
                          '${_weekdayLabel(day)}\n${day.day}',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _selected == day
                                ? AppTheme.onGold
                                : AppTheme.text,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: _selected == day,
                        selectedColor: AppTheme.gold,
                        backgroundColor: AppTheme.card,
                        checkmarkColor: AppTheme.onGold,
                        showCheckmark: false,
                        side: BorderSide(
                          color: _selected == day
                              ? AppTheme.gold
                              : AppTheme.border,
                          width: _selected == day ? 1.5 : 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.chipRadius),
                        ),
                        onSelected: (_) => setState(() => _selected = day),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fortune.relation.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      fortune.energyBody,
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SectionLabel(Strings.dayPillar),
            Card(
              child: ListTile(
                title: Text(fortune.dayPillar.label),
                subtitle: Text(
                  elementLabelEn(fortune.dayElement),
                  style: const TextStyle(color: AppTheme.secondary),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            Strings.luckyColor,
                            style: const TextStyle(
                              color: AppTheme.secondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Color(fortune.luckyColorHex),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppTheme.border),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            fortune.luckyColorName,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            Strings.luckyNumber,
                            style: const TextStyle(
                              color: AppTheme.secondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${fortune.luckyNumber}',
                            style: const TextStyle(
                              color: AppTheme.gold,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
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
}

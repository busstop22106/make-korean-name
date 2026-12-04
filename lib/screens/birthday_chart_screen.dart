import 'package:flutter/material.dart';

import '../engine/birthday_chart.dart';
import '../engine/pronunciation.dart';
import '../engine/romanization.dart';
import '../services/streak_service.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/listen_button.dart';
import '../widgets/section_label.dart';
import '../widgets/share_image.dart';

/// The birthday-chart fun mode: the birth month picks a surname and
/// the birth day picks a syllable. Explicitly labeled "for fun" and
/// visually separated from the saju scoring — never presented as a
/// real naming method.
class BirthdayChartScreen extends StatefulWidget {
  const BirthdayChartScreen({super.key});

  @override
  State<BirthdayChartScreen> createState() => _BirthdayChartScreenState();
}

class _BirthdayChartScreenState extends State<BirthdayChartScreen> {
  DateTime _birthDate = DateTime(
    DateTime.now().year - 25,
    DateTime.now().month,
    DateTime.now().day,
  );
  final _cardKey = GlobalKey();
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    StreakService.recordBirthdayChartPlayed();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: Strings.pickBirthDate,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final ok = await shareWidgetAsImage(
        boundaryKey: _cardKey,
        fileName: 'make-korean-name-birthday-chart.png',
        text: 'My birthday-chart name',
      );
      if (ok) await StreakService.recordShared();
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(Strings.shareFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final chart = birthdayChartName(_birthDate);
    final fullName = '${chart.surname}${chart.givenName}';
    final guide = pronunciationGuide(chart.givenName);
    return Scaffold(
      appBar: AppBar(title: Text(Strings.birthdayChartTitle)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.card,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                border: Border.all(color: AppTheme.gold, width: 1.5),
              ),
              child: Text(
                Strings.birthdayForFun,
                style: const TextStyle(
                  color: AppTheme.gold,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.labelBirthDate),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(AppTheme.inputRadius),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(AppTheme.inputRadius),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${Strings.monthName(_birthDate.month)} ${_birthDate.day}, ${_birthDate.year}',
                      ),
                    ),
                    const Icon(Icons.calendar_today,
                        color: AppTheme.secondary, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: RepaintBoundary(
                key: _cardKey,
                child: Container(
                  width: 320,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    children: [
                      Text(
                        Strings.birthdayChartResult,
                        style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 12,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        romanizeFullName(chart.surname, chart.givenName),
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${Strings.monthName(_birthDate.month)} → ${chart.surname}  ·  ${_birthDate.day} → ${chart.givenName}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ListenButtons(
              text: fullName,
              onUnavailable: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(Strings.ttsUnavailable)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              guide.map((e) => '${e.$1} ${e.$2}').join(' · '),
              style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _sharing ? null : _share,
              icon: const Icon(Icons.share),
              label: Text(Strings.birthdayChartShare),
            ),
            const SizedBox(height: 28),
            SectionLabel(Strings.birthdayChartTable),
            _chartGrid<String>(
              chartSurnames,
              (surname, index) =>
                  '${Strings.monthName(index + 1)} → $surname',
            ),
            const SizedBox(height: 16),
            _chartGrid<String>(
              chartSyllables,
              (syllable, index) => '${index + 1} → $syllable',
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

  Widget _chartGrid<T>(List<T> options, String Function(T, int) label) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 2.2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: options.length,
      itemBuilder: (context, index) {
        return Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.border),
          ),
          child: Text(
            label(options[index], index),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        );
      },
    );
  }
}

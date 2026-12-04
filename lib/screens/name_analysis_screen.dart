import 'package:flutter/material.dart';

import '../data/hanja_meaning_gloss.dart';
import '../engine/fortune.dart';
import '../engine/name_filters.dart';
import '../engine/saju.dart';
import '../engine/scored_name.dart';
import '../engine/surname_recommend.dart';
import '../models.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/section_label.dart';
import 'detail_screen.dart';

/// Analyze a Hangul name the user already has: type the surname and
/// the two syllables, pick the hanja for each (or "no hanja" for a
/// pure Korean name), and see the same scoring the generator uses.
class NameAnalysisScreen extends StatefulWidget {
  const NameAnalysisScreen({super.key});

  @override
  State<NameAnalysisScreen> createState() => _NameAnalysisScreenState();
}

class _NameAnalysisScreenState extends State<NameAnalysisScreen> {
  SurnameOption? _surname;
  final _firstController = TextEditingController();
  final _secondController = TextEditingController();
  String _first = '';
  String _second = '';
  String? _charFirst;
  String? _charSecond;
  bool _noHanja = false;
  DateTime _birthDate = DateTime(
    DateTime.now().year - 25,
    DateTime.now().month,
    DateTime.now().day,
  );
  bool _timeUnknown = true;
  TimeOfDay? _birthTime;

  @override
  void dispose() {
    _firstController.dispose();
    _secondController.dispose();
    super.dispose();
  }

  SurnameOption get _currentSurname {
    final chosen = _surname;
    if (chosen != null) return chosen;
    final baby = BabyInfo(
      surname: '김',
      surnameStrokes: 8,
      gender: Gender.boy,
      birth: _birthDate,
    );
    return recommendSurname(computeSaju(baby));
  }

  List<HanjaPick> _optionsFor(String syllable) =>
      hanjaAlternatives(syllable, limit: 12);

  Widget _hanjaPicker(
    String syllable,
    String? selected,
    ValueChanged<String?> onChanged,
  ) {
    if (syllable.isEmpty) return const SizedBox.shrink();
    final options = _optionsFor(syllable);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: Text(
            Strings.analyzeNoHanja,
            style: TextStyle(
              color: selected == '' ? AppTheme.onGold : AppTheme.text,
              fontWeight: FontWeight.w600,
            ),
          ),
          selected: selected == '',
          selectedColor: AppTheme.gold,
          backgroundColor: AppTheme.card,
          checkmarkColor: AppTheme.onGold,
          showCheckmark: false,
          side: BorderSide(
            color: selected == '' ? AppTheme.gold : AppTheme.border,
            width: selected == '' ? 1.5 : 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.chipRadius),
          ),
          onSelected: (_) => onChanged(''),
        ),
        for (final option in options)
          ChoiceChip(
            label: Text(
              '${option.char} ${englishMeaning(option)}',
              style: TextStyle(
                color: selected == option.char
                    ? AppTheme.onGold
                    : AppTheme.text,
                fontWeight: FontWeight.w600,
              ),
            ),
            selected: selected == option.char,
            selectedColor: AppTheme.gold,
            backgroundColor: AppTheme.card,
            checkmarkColor: AppTheme.onGold,
            showCheckmark: false,
            side: BorderSide(
              color: selected == option.char ? AppTheme.gold : AppTheme.border,
              width: selected == option.char ? 1.5 : 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.chipRadius),
            ),
            onSelected: (_) => onChanged(option.char),
          ),
      ],
    );
  }

  void _analyze() {
    final surname = _currentSurname;
    final baby = BabyInfo(
      surname: surname.name,
      surnameHanja: surname.hanja,
      surnameStrokes: surname.strokes,
      gender: Gender.boy,
      birth: _birthDate,
      birthHour: _timeUnknown ? null : _birthTime?.hour,
      birthMinute: _timeUnknown ? null : _birthTime?.minute,
    );
    final saju = computeSaju(baby);
    final analysis = analyzeExistingName(
      surname: surname.name,
      surnameStrokes: surname.strokes,
      syllable1: _first,
      syllable2: _second,
      char1: _noHanja ? '' : (_charFirst ?? ''),
      char2: _noHanja ? '' : (_charSecond ?? ''),
      saju: saju,
      gender: Gender.boy,
    );
    if (analysis == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Strings.analyzeInvalid)),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DetailScreen(
          scored: ScoredName(analysis: analysis, baby: baby),
        ),
      ),
    );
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

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _birthTime ?? const TimeOfDay(hour: 12, minute: 0),
      helpText: Strings.pickBirthTime,
    );
    if (picked != null) setState(() => _birthTime = picked);
  }

  bool get _valid =>
      _first.length == 1 &&
      _second.length == 1 &&
      (_noHanja || (_charFirst != null && _charSecond != null));

  @override
  Widget build(BuildContext context) {
    final surname = _currentSurname;
    return Scaffold(
      appBar: AppBar(title: Text(Strings.analyzeTitle)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionLabel(Strings.analyzeSurname),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in surnameOptions())
                  ChoiceChip(
                    label: Text(
                      '${option.spelling} (${option.name})',
                      style: TextStyle(
                        color: surname.name == option.name
                            ? AppTheme.onGold
                            : AppTheme.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: surname.name == option.name,
                    selectedColor: AppTheme.gold,
                    backgroundColor: AppTheme.card,
                    checkmarkColor: AppTheme.onGold,
                    showCheckmark: false,
                    side: BorderSide(
                      color: surname.name == option.name
                          ? AppTheme.gold
                          : AppTheme.border,
                      width: surname.name == option.name ? 1.5 : 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTheme.chipRadius),
                    ),
                    onSelected: (_) => setState(() => _surname = option),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.analyzeGiven),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _firstController,
                    maxLength: 1,
                    decoration: const InputDecoration(counterText: ''),
                    onChanged: (value) => setState(() {
                      _first = value.trim();
                      _charFirst = null;
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _secondController,
                    maxLength: 1,
                    decoration: const InputDecoration(counterText: ''),
                    onChanged: (value) => setState(() {
                      _second = value.trim();
                      _charSecond = null;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: Text(Strings.analyzePureKorean)),
                Switch(
                  value: _noHanja,
                  onChanged: (value) => setState(() => _noHanja = value),
                ),
              ],
            ),
            if (!_noHanja) ...[
              const SizedBox(height: 12),
              SectionLabel(Strings.analyzeHanja),
              _hanjaPicker(
                _first,
                _charFirst,
                (v) => setState(() => _charFirst = v),
              ),
              const SizedBox(height: 12),
              _hanjaPicker(
                _second,
                _charSecond,
                (v) => setState(() => _charSecond = v),
              ),
            ],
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
            SectionLabel(Strings.labelBirthTime),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _timeUnknown ? null : _pickTime,
                    borderRadius: BorderRadius.circular(AppTheme.inputRadius),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.card,
                        borderRadius:
                            BorderRadius.circular(AppTheme.inputRadius),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Text(
                        _timeUnknown
                            ? Strings.timeUnknown
                            : (_birthTime?.format(context) ??
                                Strings.selectTime),
                        style: TextStyle(
                          color: _timeUnknown
                              ? AppTheme.secondary
                              : AppTheme.text,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(Strings.dontKnow),
                Switch(
                  value: _timeUnknown,
                  onChanged: (value) => setState(() => _timeUnknown = value),
                ),
              ],
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _valid ? _analyze : null,
              child: Text(Strings.analyzeButton),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/hanja_meaning_gloss.dart';
import '../engine/best_hanja.dart';
import '../engine/english_reason.dart';
import '../engine/name_filters.dart';
import '../engine/romanization.dart';
import '../engine/saju.dart';
import '../engine/scored_name.dart';
import '../engine/surname_recommend.dart';
import '../models.dart';
import '../services/favorites.dart';
import '../services/streak_service.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/section_label.dart';
import 'detail_screen.dart';

/// Build a name by hand: pick the surname, the two syllables, and
/// optionally the exact hanja for each. The score updates live, and
/// the finished name can be saved or opened in the detail screen.
class BuildYourOwnScreen extends StatefulWidget {
  const BuildYourOwnScreen({super.key});

  @override
  State<BuildYourOwnScreen> createState() => _BuildYourOwnScreenState();
}

class _BuildYourOwnScreenState extends State<BuildYourOwnScreen> {
  DateTime _birthDate = DateTime(
    DateTime.now().year - 25,
    DateTime.now().month,
    DateTime.now().day,
  );
  Gender _gender = Gender.boy;
  SurnameOption? _surname;
  String _first = '서';
  String _second = '연';
  HanjaPick? _hanjaFirst;
  HanjaPick? _hanjaSecond;
  final _customFirst = TextEditingController();
  final _customSecond = TextEditingController();

  @override
  void dispose() {
    _customFirst.dispose();
    _customSecond.dispose();
    super.dispose();
  }

  SurnameOption get _currentSurname {
    final chosen = _surname;
    if (chosen != null) return chosen;
    return recommendSurname(computeSaju(_babyInfo()));
  }

  BabyInfo _babyInfo() {
    final surname = _currentSurname;
    return BabyInfo(
      surname: surname.name,
      surnameHanja: surname.hanja,
      surnameStrokes: surname.strokes,
      gender: _gender,
      birth: _birthDate,
      birthHour: null,
      birthMinute: null,
    );
  }

  NameAnalysis? get _preview {
    final baby = _babyInfo();
    final saju = computeSaju(baby);
    // No manual hanja: the best-scoring combo. A manual pick on one
    // side keeps the auto choice on the other side.
    if (_hanjaFirst == null && _hanjaSecond == null) {
      return assembleName(
        surname: baby.surname,
        surnameStrokes: baby.surnameStrokes,
        syllables: [_first, _second],
        saju: saju,
        gender: _gender,
      );
    }
    final combo = bestHanjaCombo(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      syllables: [_first, _second],
      saju: saju,
      gender: _gender,
    );
    if (combo == null) return null;
    return reanalyzeWithPicks(
      surname: baby.surname,
      surnameStrokes: baby.surnameStrokes,
      picks: [_hanjaFirst ?? combo.picks[0], _hanjaSecond ?? combo.picks[1]],
      saju: saju,
      gender: _gender,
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

  String _formatDate(DateTime date) {
    return '${Strings.monthName(date.month)} ${date.day}, ${date.year}';
  }

  void _setSyllable(bool first, String syllable) {
    setState(() {
      if (first) {
        _first = syllable;
        _hanjaFirst = null;
      } else {
        _second = syllable;
        _hanjaSecond = null;
      }
    });
  }

  Widget _syllablePicker(bool first) {
    final selected = first ? _first : _second;
    final syllables = buildableSyllables();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final syllable in syllables)
          ChoiceChip(
            label: Text(
              syllable,
              style: TextStyle(
                color: selected == syllable
                    ? AppTheme.onGold
                    : AppTheme.text,
                fontWeight: FontWeight.w600,
              ),
            ),
            selected: selected == syllable,
            selectedColor: AppTheme.gold,
            backgroundColor: AppTheme.card,
            checkmarkColor: AppTheme.onGold,
            showCheckmark: false,
            side: BorderSide(
              color: selected == syllable ? AppTheme.gold : AppTheme.border,
              width: selected == syllable ? 1.5 : 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.chipRadius),
            ),
            onSelected: (_) => _setSyllable(first, syllable),
          ),
      ],
    );
  }

  Widget _hanjaPicker(bool first) {
    final syllable = first ? _first : _second;
    final selected = first ? _hanjaFirst : _hanjaSecond;
    final options = hanjaAlternatives(syllable);
    if (options.isEmpty) {
      return Text(
        Strings.buildNoHanja,
        style: const TextStyle(color: AppTheme.secondary),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(
              '${option.char} ${englishMeaning(option)}',
              style: TextStyle(
                color: selected?.char == option.char
                    ? AppTheme.onGold
                    : AppTheme.text,
                fontWeight: FontWeight.w600,
              ),
            ),
            selected: selected?.char == option.char,
            selectedColor: AppTheme.gold,
            backgroundColor: AppTheme.card,
            checkmarkColor: AppTheme.onGold,
            showCheckmark: false,
            side: BorderSide(
              color: selected?.char == option.char
                  ? AppTheme.gold
                  : AppTheme.border,
              width: selected?.char == option.char ? 1.5 : 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.chipRadius),
            ),
            onSelected: (_) {
              setState(() {
                if (first) {
                  _hanjaFirst =
                      selected?.char == option.char ? null : option;
                } else {
                  _hanjaSecond =
                      selected?.char == option.char ? null : option;
                }
              });
            },
          ),
      ],
    );
  }

  Widget _customSyllableField(bool first) {
    final controller = first ? _customFirst : _customSecond;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: Strings.buildCustomSyllable,
            ),
            onSubmitted: (value) {
              final syllable = value.trim();
              if (syllable.length == 1 &&
                  syllable.codeUnitAt(0) >= 0xAC00 &&
                  syllable.codeUnitAt(0) <= 0xD7A3) {
                _setSyllable(first, syllable);
              }
            },
          ),
        ),
      ],
    );
  }

  Future<void> _save(NameAnalysis analysis) async {
    final baby = _babyInfo();
    final ok = await FavoritesService.add(
      SavedName(baby: baby, picks: analysis.picks),
    );
    if (!mounted) return;
    if (ok) {
      final saved = await FavoritesService.load();
      await StreakService.recordSavedCount(saved.length);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Strings.savedSnack)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Strings.saveFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    final surname = _currentSurname;
    return Scaffold(
      appBar: AppBar(title: Text(Strings.buildTitle)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                    Expanded(child: Text(_formatDate(_birthDate))),
                    const Icon(Icons.calendar_today,
                        color: AppTheme.secondary, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.labelSurname),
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
                    onSelected: (_) =>
                        setState(() => _surname = option),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.labelGender),
            Wrap(
              spacing: 8,
              children: [
                _genderChip(Gender.boy, Strings.genderBoy),
                _genderChip(Gender.girl, Strings.genderGirl),
              ],
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.buildSyllableFirst),
            _syllablePicker(true),
            const SizedBox(height: 8),
            _customSyllableField(true),
            const SizedBox(height: 12),
            SectionLabel(Strings.buildHanjaFor(_first)),
            _hanjaPicker(true),
            const SizedBox(height: 20),
            SectionLabel(Strings.buildSyllableSecond),
            _syllablePicker(false),
            const SizedBox(height: 8),
            _customSyllableField(false),
            const SizedBox(height: 12),
            SectionLabel(Strings.buildHanjaFor(_second)),
            _hanjaPicker(false),
            const SizedBox(height: 24),
            SectionLabel(Strings.buildPreview),
            if (preview == null)
              Text(
                Strings.buildNoHanja,
                style: const TextStyle(color: AppTheme.secondary),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${preview.fullName}  ${preview.hanjaName}',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        romanizeFullName(preview.surname, preview.givenName),
                        style: const TextStyle(color: AppTheme.secondary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${Strings.scoreLabel} ${preview.total.round()}',
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (englishReason(preview).isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          englishReason(preview),
                          style: const TextStyle(
                            color: AppTheme.gold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            if (preview != null) ...[
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => DetailScreen(
                        scored: ScoredName(
                          analysis: preview,
                          baby: _babyInfo(),
                        ),
                      ),
                    ),
                  );
                },
                child: Text(Strings.buildViewDetail),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () => _save(preview),
                icon: const Icon(Icons.bookmark_outline),
                label: Text(Strings.saveButton),
              ),
            ],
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

  Widget _genderChip(Gender gender, String label) {
    final selected = _gender == gender;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: selected ? AppTheme.onGold : AppTheme.text,
          fontWeight: FontWeight.w600,
        ),
      ),
      selected: selected,
      selectedColor: AppTheme.gold,
      backgroundColor: AppTheme.card,
      checkmarkColor: AppTheme.onGold,
      showCheckmark: false,
      side: BorderSide(
        color: selected ? AppTheme.gold : AppTheme.border,
        width: selected ? 1.5 : 1,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.chipRadius),
      ),
      onSelected: (_) => setState(() => _gender = gender),
    );
  }
}

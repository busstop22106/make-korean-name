import 'dart:async';

import 'package:flutter/material.dart';

import '../engine/birthday_chart.dart';
import '../engine/name_filters.dart';
import '../engine/retention.dart';
import '../engine/saju.dart';
import '../engine/scored_name.dart';
import '../engine/sound_candidates.dart';
import '../engine/surname_recommend.dart';
import '../engine/transliteration.dart';
import '../l10n/strings.dart';
import '../models.dart';
import '../services/streak_service.dart';
import '../theme.dart';
import 'badges_screen.dart';
import 'birthday_chart_screen.dart';
import 'build_your_own_screen.dart';
import 'compatibility_screen.dart';
import 'daily_fortune_screen.dart';
import 'learn_screen.dart';
import 'name_analysis_screen.dart';
import 'namesakes_screen.dart';
import 'own_name_screen.dart';
import 'results_screen.dart';
import 'saju_reading_screen.dart';
import 'saved_screen.dart';

/// Gender choice on the input form. Null means "prefer not to say",
/// which generates from both pools and merges.
enum GenderChoice { boy, girl, skip }

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen>
    with WidgetsBindingObserver {
  final _nameController = TextEditingController();
  final _soundController = TextEditingController();
  final _nameFocusNode = FocusNode();
  final _soundFocusNode = FocusNode();
  bool _soundEdited = false;
  AppLifecycleState _lifecycleState = AppLifecycleState.resumed;
  FocusNode? _editingNode;
  DateTime _birthDate = DateTime(
    DateTime.now().year - 25,
    DateTime.now().month,
    DateTime.now().day,
  );
  TimeOfDay? _birthTime;
  bool _timeUnknown = true;
  GenderChoice _genderChoice = GenderChoice.skip;
  SurnameOption? _chosenSurname;
  bool _generating = false;
  Set<MeaningCategory> _meanings = {};
  NameStyle _style = NameStyle.any;
  NameEra _era = NameEra.any;
  bool _pureKorean = false;
  bool _deterministic = false;
  int _streak = 0;
  DailyPhrase? _phrase;
  bool _birthdayNear = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _nameFocusNode.addListener(() => _onFocusChanged(_nameFocusNode));
    _soundFocusNode.addListener(() => _onFocusChanged(_soundFocusNode));
    _loadRetention();
  }

  Future<void> _loadRetention() async {
    final state = await StreakService.load();
    final birth = await StreakService.loadBirthDate();
    if (!mounted) return;
    final today = DateTime.now();
    setState(() {
      _streak = currentStreak(state.openDays, today);
      _phrase = phraseOfTheDay(today);
      _birthdayNear = birth != null && birthdayIsNear(birth, today);
    });
  }

  /// Tracks which field was being edited. Focus lost while the app is in
  /// the foreground (user tapped elsewhere, opened a picker, navigated
  /// away) clears it; focus lost while backgrounding must not, so the
  /// keyboard can be brought back on return.
  void _onFocusChanged(FocusNode node) {
    if (node.hasFocus) {
      _editingNode = node;
    } else if (_lifecycleState == AppLifecycleState.resumed &&
        _editingNode == node) {
      _editingNode = null;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycleState = state;
    if (state == AppLifecycleState.inactive) {
      // First signal that the app is leaving the foreground: snapshot
      // the field being edited before anything can clear it.
      final primary = FocusManager.instance.primaryFocus;
      if (primary == _nameFocusNode || primary == _soundFocusNode) {
        _editingNode = primary;
      }
      return;
    }
    if (state != AppLifecycleState.resumed) return;
    final node = _editingNode;
    if (node == null || !mounted) return;
    // The OS hides the keyboard while the app is in the background, and
    // nothing re-shows it on return: the framework keeps the field
    // focused with an attached input connection, so no new "show" is
    // sent. Cycling focus forces the connection to reopen, which
    // brings the keyboard back. The refocus waits one frame so the
    // unfocus is processed first; otherwise the two collapse into a
    // no-op.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      node.unfocus();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) node.requestFocus();
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameFocusNode.dispose();
    _soundFocusNode.dispose();
    _nameController.dispose();
    _soundController.dispose();
    super.dispose();
  }

  SurnameOption get _currentSurname {
    final chosen = _chosenSurname;
    if (chosen != null) return chosen;
    return recommendSurname(computeSaju(_babyInfo(Gender.boy)));
  }

  BabyInfo _babyInfo(Gender gender) {
    final surname = _chosenSurname;
    final strokes = surname?.strokes ?? 0;
    return BabyInfo(
      surname: surname?.name ?? '김',
      surnameHanja: surname?.hanja ?? '',
      surnameStrokes: strokes,
      gender: gender,
      birth: _birthDate,
      birthHour: _timeUnknown ? null : _birthTime?.hour,
      birthMinute: _timeUnknown ? null : _birthTime?.minute,
    );
  }

  /// The surname shown in the UI: the chosen one, or the live
  /// recommendation for the current birth data.
  SurnameOption get _displaySurname {
    final chosen = _chosenSurname;
    if (chosen != null) return chosen;
    final saju = computeSaju(_babyInfo(Gender.boy));
    return recommendSurname(saju);
  }

  /// The baby record used by the reading screens: the user's
  /// chosen gender when set, otherwise the boy default used by the
  /// generator's recommendation path.
  BabyInfo _readingBaby() => _babyInfo(
        _genderChoice == GenderChoice.girl ? Gender.girl : Gender.boy,
      );

  void _onNameChanged(String value) {
    if (_soundEdited) return;
    final sound = transliterate(value);
    _soundController.text = sound;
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

  String _formatDate(DateTime date) =>
      '${Strings.monthName(date.month)} ${date.day}, ${date.year}';

  Future<void> _pickSurname() async {
    final options = surnameOptions();
    final selected = await showModalBottomSheet<SurnameOption>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (context, index) {
              final option = options[index];
              final isSelected = option.name == _displaySurname.name;
              return ListTile(
                title: Text(
                  '${option.spelling} (${option.name} ${option.hanja})',
                  style: const TextStyle(color: AppTheme.text),
                ),
                subtitle: Text(
                  Strings.strokesCount(option.strokes),
                  style: const TextStyle(color: AppTheme.secondary),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check, color: AppTheme.gold)
                    : null,
                onTap: () => Navigator.of(context).pop(option),
              );
            },
          ),
        );
      },
    );
    if (selected != null) {
      setState(() => _chosenSurname = selected);
    }
  }

  NameFilter _activeFilter() => NameFilter(
        meanings: _meanings,
        style: _style,
        era: _era,
        pureKoreanOnly: _pureKorean,
      );

  /// Generate for one gender. With no filter and no deterministic
  /// mode this is exactly the v1 path (3 sound candidates); filters
  /// draw from a wider pool and keep the order, deterministic mode
  /// uses the seeded list. If a filter matches nothing, the
  /// unfiltered list is kept so the screen is never empty.
  List<ScoredName> _generateFor(
    BabyInfo baby,
    SajuResult saju,
    String englishName,
    String sound,
  ) {
    if (_deterministic) {
      return deterministicCandidates(
        baby: baby,
        saju: saju,
        englishName: englishName,
        limit: 3,
      ).map((a) => ScoredName(analysis: a, baby: baby)).toList();
    }
    final filter = _activeFilter();
    final limit = filter.isActive ? 12 : 3;
    final analyses = generateSoundCandidates(
      baby: baby,
      saju: saju,
      sound: sound,
      limit: limit,
    );
    final filtered = applyNameFilter(analyses, filter);
    final chosen = filtered.isEmpty ? analyses : filtered;
    return chosen
        .take(3)
        .map((a) => ScoredName(analysis: a, baby: baby))
        .toList();
  }

  void _generate() {
    final englishName = _nameController.text.trim();
    if (englishName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Strings.errorEnterName)),
      );
      return;
    }
    final sound = _soundController.text.trim();
    if (transliteratedSyllables(englishName).isEmpty && sound.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(Strings.errorEnglishLetters),
        ),
      );
      return;
    }
    setState(() => _generating = true);
    try {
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
      final effectiveSound =
          sound.isEmpty ? transliterate(englishName) : sound;
      List<ScoredName> results;
      if (_genderChoice == GenderChoice.skip) {
        final boyResults =
            _generateFor(baby, saju, englishName, effectiveSound);
        final girlBaby = BabyInfo(
          surname: baby.surname,
          surnameHanja: baby.surnameHanja,
          surnameStrokes: baby.surnameStrokes,
          gender: Gender.girl,
          birth: baby.birth,
          birthHour: baby.birthHour,
          birthMinute: baby.birthMinute,
        );
        final girlResults =
            _generateFor(girlBaby, saju, englishName, effectiveSound);
        results = mergeScoredNames(boyResults, girlResults, 3);
      } else {
        final gender =
            _genderChoice == GenderChoice.boy ? Gender.boy : Gender.girl;
        final genderedBaby = BabyInfo(
          surname: baby.surname,
          surnameHanja: baby.surnameHanja,
          surnameStrokes: baby.surnameStrokes,
          gender: gender,
          birth: baby.birth,
          birthHour: baby.birthHour,
          birthMinute: baby.birthMinute,
        );
        results =
            _generateFor(genderedBaby, saju, englishName, effectiveSound);
      }
      unawaited(StreakService.recordGenerated());
      unawaited(StreakService.recordBirthDate(_birthDate));
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ResultsScreen(
            englishName: englishName,
            results: results,
            deterministic: _deterministic,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppTheme.secondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _genderChip(GenderChoice choice, String label) {
    final selected = _genderChoice == choice;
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
      onSelected: (_) => setState(() => _genderChoice = choice),
    );
  }

  @override
  Widget build(BuildContext context) {
    final surname = _displaySurname;
    return Scaffold(
      appBar: AppBar(
        title: Text(Strings.appTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            tooltip: Strings.savedNames,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SavedScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.auto_awesome, color: AppTheme.gold, size: 32),
            const SizedBox(height: 12),
            Text(
              Strings.inputHeadline,
              style: const TextStyle(
                  fontSize: 30, fontWeight: FontWeight.w800, height: 1.25),
            ),
            const SizedBox(height: 8),
            Text(
              Strings.inputSubtitle,
              style: const TextStyle(color: AppTheme.secondary, fontSize: 15),
            ),
            if (_birthdayNear) ...[
              const SizedBox(height: 16),
              _birthdayBanner(),
            ],
            if (_phrase != null) ...[
              const SizedBox(height: 16),
              _streakBanner(),
            ],
            const SizedBox(height: 28),
            _sectionLabel(Strings.labelYourName),
            TextField(
              controller: _nameController,
              focusNode: _nameFocusNode,
              onChanged: _onNameChanged,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: Strings.hintEnglishName,
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel(Strings.labelKoreanSound),
            TextField(
              controller: _soundController,
              focusNode: _soundFocusNode,
              onChanged: (_) => _soundEdited = true,
              decoration: InputDecoration(
                hintText: Strings.hintKoreanSound,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                Strings.soundHint,
                style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel(Strings.labelBirthDate),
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
                        _formatDate(_birthDate),
                        style: const TextStyle(
                          color: AppTheme.text,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const Icon(Icons.calendar_today,
                        color: AppTheme.secondary, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel(Strings.labelBirthTime),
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
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(Strings.dontKnow, style: const TextStyle(fontSize: 14)),
                Switch(
                  value: _timeUnknown,
                  onChanged: (value) => setState(() => _timeUnknown = value),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                Strings.timeNote,
                style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel(Strings.labelGender),
            Wrap(
              spacing: 8,
              children: [
                _genderChip(GenderChoice.boy, Strings.genderBoy),
                _genderChip(GenderChoice.girl, Strings.genderGirl),
                _genderChip(GenderChoice.skip, Strings.genderSkip),
              ],
            ),
            const SizedBox(height: 20),
            _sectionLabel(Strings.labelSurname),
            InkWell(
              onTap: _pickSurname,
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
                        '${surname.spelling} (${surname.name} ${surname.hanja})',
                        style: const TextStyle(
                          color: AppTheme.text,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      Strings.surnameRecommended,
                      style: const TextStyle(color: AppTheme.gold, fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right,
                        color: AppTheme.secondary, size: 20),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                Strings.surnameHint,
                style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel(Strings.refineTitle),
            _sectionLabel(Strings.refineMeanings),
            _meaningChips(),
            const SizedBox(height: 12),
            _sectionLabel(Strings.refineStyle),
            _styleChips(),
            const SizedBox(height: 12),
            _sectionLabel(Strings.refineEra),
            _eraChips(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: Text(Strings.refinePure)),
                Switch(
                  value: _pureKorean,
                  onChanged: (value) => setState(() => _pureKorean = value),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Strings.refineDeterministic),
                      Text(
                        Strings.refineDeterministicHint,
                        style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _deterministic,
                  onChanged: (value) => setState(() => _deterministic = value),
                ),
              ],
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _generating ? null : _generate,
              child: _generating
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(Strings.revealButton),
            ),
            const SizedBox(height: 16),
            Text(
              Strings.inputFooter,
              style: const TextStyle(color: AppTheme.secondary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            _sectionLabel(Strings.sectionExplore),
            _exploreGrid(),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  Strings.languageLabel,
                  style: const TextStyle(color: AppTheme.secondary),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(Strings.languageCurrent),
                  backgroundColor: AppTheme.card,
                  side: const BorderSide(color: AppTheme.border),
                  labelStyle: const TextStyle(color: AppTheme.text),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    Strings.languageNote,
                    style: const TextStyle(
                      color: AppTheme.secondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _birthdayBanner() {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const BirthdayChartScreen(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(color: AppTheme.gold, width: 1.5),
        ),
        child: Row(
          children: [
            const Icon(Icons.cake, color: AppTheme.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                Strings.birthdayBanner,
                style: const TextStyle(height: 1.4),
              ),
            ),
            Text(
              Strings.birthdayBannerButton,
              style: const TextStyle(
                color: AppTheme.gold,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _streakBanner() {
    final phrase = _phrase;
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const BadgesScreen(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Strings.streakLabel(_streak),
                  style: const TextStyle(
                    color: AppTheme.gold,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  Strings.phraseTitle,
                  style: const TextStyle(
                    color: AppTheme.secondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    phrase?.korean ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.end,
                  ),
                  Text(
                    phrase?.english ?? '',
                    style: const TextStyle(
                      color: AppTheme.secondary,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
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
      onSelected: (_) => onTap(),
    );
  }

  Widget _meaningChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final category in MeaningCategory.values)
          _filterChip(
            label: category.label,
            selected: _meanings.contains(category),
            onTap: () {
              setState(() {
                final next = Set<MeaningCategory>.of(_meanings);
                if (next.contains(category)) {
                  next.remove(category);
                } else if (next.length < 3) {
                  next.add(category);
                }
                _meanings = next;
              });
            },
          ),
      ],
    );
  }

  Widget _styleChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final style in NameStyle.values)
          _filterChip(
            label: style.label,
            selected: _style == style,
            onTap: () => setState(() => _style = style),
          ),
      ],
    );
  }

  Widget _eraChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final era in NameEra.values)
          _filterChip(
            label: era.label,
            selected: _era == era,
            onTap: () => setState(() => _era = era),
          ),
      ],
    );
  }

  Widget _exploreGrid() {
    final tiles = <({IconData icon, String title, String sub, Widget screen})>[
      (
        icon: Icons.person_outline,
        title: Strings.exploreOwnName,
        sub: Strings.exploreOwnNameSub,
        screen: const OwnNameScreen(),
      ),
      (
        icon: Icons.edit_note,
        title: Strings.exploreBuild,
        sub: Strings.exploreBuildSub,
        screen: const BuildYourOwnScreen(),
      ),
      (
        icon: Icons.analytics_outlined,
        title: Strings.exploreAnalyze,
        sub: Strings.exploreAnalyzeSub,
        screen: const NameAnalysisScreen(),
      ),
      (
        icon: Icons.nights_stay_outlined,
        title: Strings.exploreSaju,
        sub: Strings.exploreSajuSub,
        screen: SajuReadingScreen(baby: _readingBaby()),
      ),
      (
        icon: Icons.wb_sunny_outlined,
        title: Strings.exploreDaily,
        sub: Strings.exploreDailySub,
        screen: DailyFortuneScreen(baby: _readingBaby()),
      ),
      (
        icon: Icons.favorite_outline,
        title: Strings.exploreCompat,
        sub: Strings.exploreCompatSub,
        screen: CompatibilityScreen(
          initialSurname: _displaySurname.name,
          initialBirth: _birthDate,
        ),
      ),
      (
        icon: Icons.star_outline,
        title: Strings.exploreNamesakes,
        sub: Strings.exploreNamesakesSub,
        screen: const NamesakesScreen(),
      ),
      (
        icon: Icons.school_outlined,
        title: Strings.exploreLearn,
        sub: Strings.exploreLearnSub,
        screen: const LearnScreen(),
      ),
      (
        icon: Icons.cake_outlined,
        title: Strings.exploreBirthday,
        sub: Strings.exploreBirthdaySub,
        screen: const BirthdayChartScreen(),
      ),
      (
        icon: Icons.emoji_events_outlined,
        title: Strings.exploreBadges,
        sub: Strings.exploreBadgesSub,
        screen: const BadgesScreen(),
      ),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.5,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: tiles.length,
      itemBuilder: (context, index) {
        final tile = tiles[index];
        return InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => tile.screen),
            );
          },
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.card,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(tile.icon, color: AppTheme.gold, size: 22),
                const SizedBox(height: 6),
                Text(
                  tile.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  tile.sub,
                  style: const TextStyle(
                    color: AppTheme.secondary,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

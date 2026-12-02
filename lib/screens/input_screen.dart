import 'package:flutter/material.dart';

import '../engine/saju.dart';
import '../engine/scored_name.dart';
import '../engine/sound_candidates.dart';
import '../engine/surname_recommend.dart';
import '../engine/transliteration.dart';
import '../models.dart';
import '../theme.dart';
import 'results_screen.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _nameFocusNode.addListener(() => _onFocusChanged(_nameFocusNode));
    _soundFocusNode.addListener(() => _onFocusChanged(_soundFocusNode));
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
      helpText: 'Select your birth date',
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _birthTime ?? const TimeOfDay(hour: 12, minute: 0),
      helpText: 'Select your birth time',
    );
    if (picked != null) setState(() => _birthTime = picked);
  }

  String _formatDate(DateTime date) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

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
                  '${option.strokes} strokes',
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

  void _generate() {
    final englishName = _nameController.text.trim();
    if (englishName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name.')),
      );
      return;
    }
    final sound = _soundController.text.trim();
    if (transliteratedSyllables(englishName).isEmpty && sound.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your name in English letters.'),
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
        final boyResults = generateSoundCandidates(
          baby: baby,
          saju: saju,
          sound: effectiveSound,
          limit: 3,
        ).map((a) => ScoredName(analysis: a, baby: baby)).toList();
        final girlBaby = BabyInfo(
          surname: baby.surname,
          surnameHanja: baby.surnameHanja,
          surnameStrokes: baby.surnameStrokes,
          gender: Gender.girl,
          birth: baby.birth,
          birthHour: baby.birthHour,
          birthMinute: baby.birthMinute,
        );
        final girlResults = generateSoundCandidates(
          baby: girlBaby,
          saju: saju,
          sound: effectiveSound,
          limit: 3,
        ).map((a) => ScoredName(analysis: a, baby: girlBaby)).toList();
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
        results = generateSoundCandidates(
          baby: genderedBaby,
          saju: saju,
          sound: effectiveSound,
          limit: 3,
        ).map((a) => ScoredName(analysis: a, baby: genderedBaby)).toList();
      }
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ResultsScreen(
            englishName: englishName,
            results: results,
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
        title: const Text('Make Korean Name'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            tooltip: 'Saved names',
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
            const Text(
              "What's your\nKorean name?",
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, height: 1.25),
            ),
            const SizedBox(height: 8),
            const Text(
              'Saju-balanced names, made from the sound of your name.',
              style: TextStyle(color: AppTheme.secondary, fontSize: 15),
            ),
            const SizedBox(height: 28),
            _sectionLabel('YOUR NAME'),
            TextField(
              controller: _nameController,
              focusNode: _nameFocusNode,
              onChanged: _onNameChanged,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'e.g. Charlie Brown',
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel('KOREAN SOUND'),
            TextField(
              controller: _soundController,
              focusNode: _soundFocusNode,
              onChanged: (_) => _soundEdited = true,
              decoration: const InputDecoration(
                hintText: 'e.g. 찰리',
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Converted from your name. Edit it if the pronunciation differs.',
                style: TextStyle(color: AppTheme.secondary, fontSize: 13),
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel('BIRTH DATE'),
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
            _sectionLabel('BIRTH TIME (OPTIONAL)'),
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
                            ? 'Unknown'
                            : (_birthTime?.format(context) ?? 'Select time'),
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
                const Text("I don't know", style: TextStyle(fontSize: 14)),
                Switch(
                  value: _timeUnknown,
                  onChanged: (value) => setState(() => _timeUnknown = value),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Without a birth time, the reading uses 6 characters instead of 8. The time you enter is used as the local clock time where you were born — no conversion is applied.',
                style: TextStyle(color: AppTheme.secondary, fontSize: 13),
              ),
            ),
            const SizedBox(height: 20),
            _sectionLabel('GENDER (OPTIONAL)'),
            Wrap(
              spacing: 8,
              children: [
                _genderChip(GenderChoice.boy, 'Boy'),
                _genderChip(GenderChoice.girl, 'Girl'),
                _genderChip(GenderChoice.skip, 'Prefer not to say'),
              ],
            ),
            const SizedBox(height: 20),
            _sectionLabel('SURNAME'),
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
                    const Text(
                      'Recommended',
                      style: TextStyle(color: AppTheme.gold, fontSize: 13),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.chevron_right,
                        color: AppTheme.secondary, size: 20),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Tap to change. The surname is scored together with the given name.',
                style: TextStyle(color: AppTheme.secondary, fontSize: 13),
              ),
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
                  : const Text('Reveal my name'),
            ),
            const SizedBox(height: 16),
            const Text(
              'A fun name guide based on simplified saju. Not a legal name. Your birth data stays on this device.',
              style: TextStyle(color: AppTheme.secondary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

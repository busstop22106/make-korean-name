import 'package:flutter/material.dart';

import '../data/idols.dart';
import '../engine/compatibility.dart';
import '../engine/generator.dart';
import '../engine/romanization.dart';
import '../engine/saju.dart';
import '../models.dart';
import '../services/streak_service.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/compatibility_card.dart';
import '../widgets/section_label.dart';
import '../widgets/share_image.dart';

/// Compatibility play: the stroke-count name game, the element
/// reading, idol chemistry from public birth dates, and matching
/// couple names. Image-only sharing, framed as "for fun".
class CompatibilityScreen extends StatefulWidget {
  final String initialGivenName;
  final String initialSurname;
  final DateTime? initialBirth;

  const CompatibilityScreen({
    super.key,
    this.initialGivenName = '',
    this.initialSurname = '김',
    this.initialBirth,
  });

  @override
  State<CompatibilityScreen> createState() => _CompatibilityScreenState();
}

class _CompatibilityScreenState extends State<CompatibilityScreen> {
  late final TextEditingController _givenA;
  late final TextEditingController _givenB;
  String _surnameA = '김';
  String _surnameB = '이';
  DateTime _birthA = DateTime.now();
  DateTime _birthB = DateTime.now();
  bool _useBirth = true;
  IdolInfo? _idol;
  ({int percent, String verdict, int? elementScore, String? elementBand})?
      _result;
  ({int percent, int elementScore, String verdict})? _idolResult;
  List<({NameAnalysis first, NameAnalysis second, String reason})> _pairs =
      [];
  final _cardKey = GlobalKey();
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _givenA = TextEditingController(text: widget.initialGivenName);
    _givenB = TextEditingController();
    _surnameA = widget.initialSurname;
    final fallback = DateTime(
      DateTime.now().year - 25,
      DateTime.now().month,
      DateTime.now().day,
    );
    _birthA = widget.initialBirth ?? fallback;
    _birthB = fallback;
  }

  @override
  void dispose() {
    _givenA.dispose();
    _givenB.dispose();
    super.dispose();
  }

  bool _isHangul(String s) =>
      s.isNotEmpty &&
      s.split('').every((c) {
        final code = c.codeUnitAt(0);
        return code >= 0xAC00 && code <= 0xD7A3;
      });

  void _calculate() {
    final a = _givenA.text.trim();
    final b = _givenB.text.trim();
    if (!_isHangul(a) || !_isHangul(b)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Strings.compatEnterNames)),
      );
      return;
    }
    final game = strokeGamePercent(
      typedNameStrokes(_surnameA, a),
      typedNameStrokes(_surnameB, b),
    );
    int? elementScore;
    String? elementBand;
    if (_useBirth) {
      final sajuA = computeSaju(BabyInfo(
        surname: _surnameA,
        surnameStrokes: 8,
        gender: Gender.boy,
        birth: _birthA,
      ));
      final sajuB = computeSaju(BabyInfo(
        surname: _surnameB,
        surnameStrokes: 8,
        gender: Gender.boy,
        birth: _birthB,
      ));
      final element = elementCompatibility(sajuA, sajuB);
      elementScore = element.score;
      elementBand = element.band;
    }
    setState(() {
      _result = (
        percent: game,
        verdict: compatibilityVerdict(game),
        elementScore: elementScore,
        elementBand: elementBand,
      );
    });
  }

  void _calculateIdol() {
    final idol = _idol;
    final name = _givenA.text.trim();
    if (idol == null || !_isHangul(name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Strings.compatEnterNames)),
      );
      return;
    }
    setState(() {
      _idolResult = idolChemistry(
        userSurname: _surnameA,
        userGivenName: name,
        userBirth: _birthA,
        idol: idol,
      );
    });
  }

  void _findPairs() {
    final baby = BabyInfo(
      surname: _surnameA,
      surnameStrokes: 8,
      gender: Gender.boy,
      birth: _birthA,
    );
    final saju = computeSaju(baby);
    final boy = generateNames(baby, saju, limit: 20);
    final girlBaby = BabyInfo(
      surname: baby.surname,
      surnameHanja: baby.surnameHanja,
      surnameStrokes: baby.surnameStrokes,
      gender: Gender.girl,
      birth: baby.birth,
      birthHour: baby.birthHour,
      birthMinute: baby.birthMinute,
    );
    final girl = generateNames(girlBaby, saju, limit: 20);
    setState(() {
      _pairs = couplePairs([...boy, ...girl]);
    });
  }

  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final ok = await shareWidgetAsImage(
        boundaryKey: _cardKey,
        fileName: 'make-korean-name-compatibility.png',
        text: 'Compatibility: ${_givenA.text} & ${_givenB.text}',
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

  Future<void> _pickBirth(bool first) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: first ? _birthA : _birthB,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: Strings.pickBirthDate,
    );
    if (picked != null) {
      setState(() {
        if (first) {
          _birthA = picked;
        } else {
          _birthB = picked;
        }
      });
    }
  }

  Widget _dateRow(DateTime date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.inputRadius),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(AppTheme.inputRadius),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${Strings.monthName(date.month)} ${date.day}, ${date.year}',
              ),
            ),
            const Icon(Icons.calendar_today,
                color: AppTheme.secondary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _surnameChips(String selected, ValueChanged<String> onSelected) {
    const surnames = ['김', '이', '박', '최', '정', '강', '조', '윤'];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final surname in surnames)
          ChoiceChip(
            label: Text(
              surname,
              style: TextStyle(
                color: selected == surname ? AppTheme.onGold : AppTheme.text,
                fontWeight: FontWeight.w600,
              ),
            ),
            selected: selected == surname,
            selectedColor: AppTheme.gold,
            backgroundColor: AppTheme.card,
            checkmarkColor: AppTheme.onGold,
            showCheckmark: false,
            side: BorderSide(
              color: selected == surname ? AppTheme.gold : AppTheme.border,
              width: selected == surname ? 1.5 : 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.chipRadius),
            ),
            onSelected: (_) => onSelected(surname),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    final idolResult = _idolResult;
    final idol = _idol;
    return Scaffold(
      appBar: AppBar(title: Text(Strings.compatTitle)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Strings.compatForFun,
              style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            SectionLabel(Strings.compatYourName),
            _surnameChips(_surnameA, (v) => setState(() => _surnameA = v)),
            const SizedBox(height: 8),
            TextField(
              controller: _givenA,
              decoration: const InputDecoration(hintText: '차운'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            _dateRow(_birthA, () => _pickBirth(true)),
            const SizedBox(height: 20),
            SectionLabel(Strings.compatOtherName),
            _surnameChips(_surnameB, (v) => setState(() => _surnameB = v)),
            const SizedBox(height: 8),
            TextField(
              controller: _givenB,
              decoration: const InputDecoration(hintText: '서연'),
            ),
            const SizedBox(height: 8),
            _dateRow(_birthB, () => _pickBirth(false)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: Text(Strings.compatBirthOptional)),
                Switch(
                  value: _useBirth,
                  onChanged: (v) => setState(() => _useBirth = v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _calculate,
              child: Text(Strings.compatCalculate),
            ),
            if (result != null) ...[
              const SizedBox(height: 20),
              SectionLabel(Strings.compatResult),
              Center(
                child: RepaintBoundary(
                  key: _cardKey,
                  child: CompatibilityCard(
                    nameA: '$_surnameA${_givenA.text.trim()}',
                    nameB: '$_surnameB${_givenB.text.trim()}',
                    percent: result.percent,
                    verdict: result.verdict,
                    elementScore: result.elementScore,
                    elementBand: result.elementBand,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _sharing ? null : _share,
                icon: const Icon(Icons.share),
                label: Text(Strings.compatShare),
              ),
            ],
            const SizedBox(height: 28),
            SectionLabel(Strings.compatIdol),
            Text(
              Strings.compatIdolNote,
              style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final idol in idols)
                  ChoiceChip(
                    label: Text(
                      '${idol.englishName} (${idol.group})',
                      style: TextStyle(
                        color: _idol == idol ? AppTheme.onGold : AppTheme.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: _idol == idol,
                    selectedColor: AppTheme.gold,
                    backgroundColor: AppTheme.card,
                    checkmarkColor: AppTheme.onGold,
                    showCheckmark: false,
                    side: BorderSide(
                      color: _idol == idol ? AppTheme.gold : AppTheme.border,
                      width: _idol == idol ? 1.5 : 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTheme.chipRadius),
                    ),
                    onSelected: (_) => setState(() => _idol = idol),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _calculateIdol,
              child: Text(Strings.compatIdolPick),
            ),
            if (idolResult != null && idol != null) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_givenA.text.trim()} ♥ ${idol.englishName} (${idol.hangulName})',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${idolResult.percent}%',
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(idolResult.verdict),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 28),
            SectionLabel(Strings.compatCouple),
            ElevatedButton(
              onPressed: _findPairs,
              child: Text(Strings.compatCoupleButton),
            ),
            const SizedBox(height: 12),
            if (_pairs.isEmpty)
              Text(
                Strings.compatCoupleEmpty,
                style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
              )
            else
              for (final pair in _pairs)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      '${pair.first.fullName} · ${pair.second.fullName}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${romanizeFullName(pair.first.surname, pair.first.givenName)} · '
                      '${romanizeFullName(pair.second.surname, pair.second.givenName)}',
                      style: const TextStyle(color: AppTheme.secondary),
                    ),
                    trailing: Text(
                      pair.reason,
                      style: const TextStyle(color: AppTheme.gold, fontSize: 13),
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
}

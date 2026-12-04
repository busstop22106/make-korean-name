import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/hanja_meaning_gloss.dart';
import '../data/namesakes.dart';
import '../engine/english_reason.dart';
import '../engine/name_filters.dart';
import '../engine/name_spelling.dart';
import '../engine/pronunciation.dart';
import '../engine/romanization.dart';
import '../engine/scored_name.dart';
import '../engine/share_link.dart';
import '../l10n/strings.dart';
import '../models.dart';
import '../services/favorites.dart';
import '../services/streak_service.dart';
import '../theme.dart';
import '../widgets/listen_button.dart';
import '../widgets/name_card.dart';
import '../widgets/section_label.dart';
import '../widgets/share_image.dart';
import 'saju_reading_screen.dart';

class DetailScreen extends StatefulWidget {
  final ScoredName scored;

  const DetailScreen({super.key, required this.scored});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _cardKey = GlobalKey();
  bool _saved = false;
  bool _sharing = false;
  late NameAnalysis _analysis;
  NameCardDesign _design = NameCardDesign.classic;
  NameCardRatio _ratio = NameCardRatio.square;
  Color _background = AppTheme.bg;

  @override
  void initState() {
    super.initState();
    _analysis = widget.scored.analysis;
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final saved = await FavoritesService.isSaved(_savedName());
    if (mounted) setState(() => _saved = saved);
  }

  SavedName _savedName() => SavedName(
        baby: widget.scored.baby,
        picks: _analysis.picks,
      );

  Future<void> _toggleSave() async {
    final candidate = _savedName();
    final ok = _saved
        ? await FavoritesService.remove(candidate)
        : await FavoritesService.add(candidate);
    if (!mounted) return;
    if (ok) {
      setState(() => _saved = !_saved);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_saved ? Strings.savedSnack : Strings.removedSnack),
        ),
      );
      if (_saved) {
        await StreakService.recordSavedCount(
          (await FavoritesService.load()).length,
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(Strings.saveFailed)),
      );
    }
  }

  Future<void> _shareCard() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final a = _analysis;
      final ok = await shareWidgetAsImage(
        boundaryKey: _cardKey,
        fileName: 'make-korean-name-card.png',
        text: 'My Korean name: ${a.fullName} '
            '(${romanizeFullName(a.surname, a.givenName)})',
      );
      if (ok) {
        await StreakService.recordShared();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(Strings.shareFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  /// Shares a link to the static share page. The link carries only
  /// the finished result — never birth data or other inputs.
  Future<void> _shareLink() async {
    final a = _analysis;
    final gloss = a.isPureKorean
        ? 'a native Korean word'
        : a.picks.map(englishMeaning).join(' · ');
    final shared = SharedName(
      surname: a.surname,
      givenName: a.givenName,
      surnameHanja: widget.scored.baby.surnameHanja,
      hanja: a.hanjaName,
      romanization: romanizeFullName(a.surname, a.givenName),
      score: a.total.round(),
      meaning: gloss,
    );
    try {
      await SharePlus.instance.share(
        ShareParams(text: ShareLinkCodec.buildLink(shared)),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(Strings.shareFailed)),
        );
      }
    }
  }

  void _swapHanja(int index, HanjaPick pick) {
    final picks = List<HanjaPick>.of(_analysis.picks);
    if (picks[index].char == pick.char) return;
    picks[index] = pick;
    final baby = widget.scored.baby;
    setState(() {
      _analysis = reanalyzeWithPicks(
        surname: baby.surname,
        surnameStrokes: baby.surnameStrokes,
        picks: picks,
        saju: _analysis.saju,
        gender: baby.gender,
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(Strings.hanjaSwapDone)),
    );
  }

  Widget _pillar(String label, SajuPillar? pillar) {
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
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a = _analysis;
    final saju = a.saju;
    final guide = pronunciationGuide(a.givenName);
    final variants = romanizationVariants(a.surname, a.givenName);
    final famous = famousMatch(a.fullName);
    final backgrounds = <({Color color, String label})>[
      (color: AppTheme.bg, label: Strings.cardBgNavy),
      (color: const Color(0xFF1D2A52), label: Strings.cardBgMidnight),
      (color: const Color(0xFF2A1D3A), label: Strings.cardBgPlum),
      (color: const Color(0xFF14332A), label: Strings.cardBgForest),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(Strings.detailTitle)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      '${a.fullName}  ${a.hanjaName}',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      romanizeFullName(a.surname, a.givenName),
                      style: const TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      Strings.scoreOf(a.total.round()),
                      style: const TextStyle(
                        color: AppTheme.gold,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListenButtons(
                      text: a.fullName,
                      onUnavailable: () => ScaffoldMessenger.of(context)
                          .showSnackBar(
                        SnackBar(content: Text(Strings.ttsUnavailable)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      guide.map((e) => '${e.$1} ${e.$2}').join(' · '),
                      style: const TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            if (famous != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Text(
                  Strings.famousNote(famous.englishName, famous.field),
                  style: const TextStyle(fontSize: 13, height: 1.5),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SectionLabel(Strings.spellingOptions),
            Card(
              child: Column(
                children: [
                  for (final variant in variants)
                    ListTile(
                      title: Text(variant.spelling),
                      subtitle: Text(
                        variant.label,
                        style: const TextStyle(color: AppTheme.secondary),
                      ),
                      trailing: variant.recommended
                          ? Text(
                              Strings.spellingRecommended,
                              style: const TextStyle(
                                color: AppTheme.gold,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            )
                          : null,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionLabel(Strings.sajuLabel),
            const SizedBox(height: 8),
            Row(
              children: [
                _pillar(Strings.pillarYear, saju.year),
                const SizedBox(width: 8),
                _pillar(Strings.pillarMonth, saju.month),
                const SizedBox(width: 8),
                _pillar(Strings.pillarDay, saju.day),
                const SizedBox(width: 8),
                _pillar(Strings.pillarHour, saju.hour),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              sajuSummaryEn(saju),
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        SajuReadingScreen(baby: widget.scored.baby),
                  ),
                );
              },
              child: Text(Strings.fullReadingButton),
            ),
            const SizedBox(height: 16),
            SectionLabel(Strings.hanjaMeanings),
            const SizedBox(height: 8),
            for (final pick in a.picks)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text('${pick.syllable} · ${pick.char}'),
                  subtitle: Text(
                    '${elementLabelEn(pick.element)} — ${englishMeaning(pick)}',
                    style: const TextStyle(color: AppTheme.secondary),
                  ),
                ),
              ),
            if (!a.isPureKorean) ...[
              const SizedBox(height: 16),
              SectionLabel(Strings.hanjaSwap),
              Text(
                Strings.hanjaSwapHint,
                style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < a.picks.length; i++) ...[
                Text(
                  a.picks[i].syllable,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final option
                        in hanjaAlternatives(a.picks[i].syllable, limit: 8))
                      ChoiceChip(
                        label: Text(
                          '${option.char} ${englishMeaning(option)}',
                          style: TextStyle(
                            color: a.picks[i].char == option.char
                                ? AppTheme.onGold
                                : AppTheme.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: a.picks[i].char == option.char,
                        selectedColor: AppTheme.gold,
                        backgroundColor: AppTheme.card,
                        checkmarkColor: AppTheme.onGold,
                        showCheckmark: false,
                        side: BorderSide(
                          color: a.picks[i].char == option.char
                              ? AppTheme.gold
                              : AppTheme.border,
                          width: a.picks[i].char == option.char ? 1.5 : 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.chipRadius),
                        ),
                        onSelected: (_) => _swapHanja(i, option),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ],
            const SizedBox(height: 16),
            SectionLabel(Strings.scoresLabel),
            const SizedBox(height: 8),
            for (final dimension in a.dimensions)
              Card(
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
                              dimensionTitlesEn[dimension.key] ??
                                  dimension.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(
                            '${dimension.score.round()}',
                            style: const TextStyle(
                              color: AppTheme.gold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            gradeLabelEn(dimension),
                            style: const TextStyle(
                              color: AppTheme.secondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: dimension.score / 100,
                        backgroundColor: AppTheme.border,
                        color: AppTheme.gold,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        dimensionSummariesEn[dimension.key] ?? '',
                        style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (a.warnings.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                Strings.weakeningNote,
                style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
              ),
            ],
            const SizedBox(height: 24),
            SectionLabel(Strings.nameCardLabel),
            const SizedBox(height: 8),
            Center(
              child: RepaintBoundary(
                key: _cardKey,
                child: NameCard(
                  analysis: a,
                  design: _design,
                  ratio: _ratio,
                  backgroundColor: _background,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SectionLabel(Strings.cardDesign),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final design in NameCardDesign.values)
                  ChoiceChip(
                    label: Text(
                      switch (design) {
                        NameCardDesign.classic => Strings.designClassic,
                        NameCardDesign.calligraphy =>
                          Strings.designCalligraphy,
                        NameCardDesign.dojang => Strings.designDojang,
                      },
                      style: TextStyle(
                        color: _design == design
                            ? AppTheme.onGold
                            : AppTheme.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: _design == design,
                    selectedColor: AppTheme.gold,
                    backgroundColor: AppTheme.card,
                    checkmarkColor: AppTheme.onGold,
                    showCheckmark: false,
                    side: BorderSide(
                      color: _design == design ? AppTheme.gold : AppTheme.border,
                      width: _design == design ? 1.5 : 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTheme.chipRadius),
                    ),
                    onSelected: (_) => setState(() => _design = design),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SectionLabel(Strings.cardRatio),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final ratio in NameCardRatio.values)
                  ChoiceChip(
                    label: Text(
                      switch (ratio) {
                        NameCardRatio.square => Strings.ratioSquare,
                        NameCardRatio.story => Strings.ratioStory,
                        NameCardRatio.card => Strings.ratioCard,
                      },
                      style: TextStyle(
                        color: _ratio == ratio
                            ? AppTheme.onGold
                            : AppTheme.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: _ratio == ratio,
                    selectedColor: AppTheme.gold,
                    backgroundColor: AppTheme.card,
                    checkmarkColor: AppTheme.onGold,
                    showCheckmark: false,
                    side: BorderSide(
                      color: _ratio == ratio ? AppTheme.gold : AppTheme.border,
                      width: _ratio == ratio ? 1.5 : 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTheme.chipRadius),
                    ),
                    onSelected: (_) => setState(() => _ratio = ratio),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SectionLabel(Strings.cardBg),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final background in backgrounds)
                  ChoiceChip(
                    label: Text(
                      background.label,
                      style: TextStyle(
                        color: _background == background.color
                            ? AppTheme.onGold
                            : AppTheme.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    selected: _background == background.color,
                    selectedColor: AppTheme.gold,
                    backgroundColor: AppTheme.card,
                    checkmarkColor: AppTheme.onGold,
                    showCheckmark: false,
                    side: BorderSide(
                      color: _background == background.color
                          ? AppTheme.gold
                          : AppTheme.border,
                      width: _background == background.color ? 1.5 : 1,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppTheme.chipRadius),
                    ),
                    onSelected: (_) =>
                        setState(() => _background = background.color),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _sharing ? null : _shareCard,
              icon: const Icon(Icons.share),
              label: Text(Strings.shareCard),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _shareLink,
              icon: const Icon(Icons.link),
              label: Text(Strings.shareLink),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _toggleSave,
              icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_outline),
              label: Text(_saved ? Strings.savedButton : Strings.saveButton),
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

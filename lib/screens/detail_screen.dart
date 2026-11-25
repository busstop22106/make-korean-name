import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/hanja_meaning_gloss.dart';
import '../engine/english_reason.dart';
import '../engine/romanization.dart';
import '../engine/scored_name.dart';
import '../models.dart';
import '../services/favorites.dart';
import '../theme.dart';
import '../widgets/name_card.dart';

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

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final saved = await FavoritesService.isSaved(_savedName());
    if (mounted) setState(() => _saved = saved);
  }

  SavedName _savedName() => SavedName(
        baby: widget.scored.baby,
        picks: widget.scored.analysis.picks,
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
          content: Text(_saved ? 'Saved.' : 'Removed from saved names.'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Please try again.')),
      );
    }
  }

  Future<void> _shareCard() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final boundary = _cardKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) return;
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/make-korean-name-card.png');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      final a = widget.scored.analysis;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'My Korean name: ${a.fullName} '
              '(${romanizeFullName(a.surname, a.givenName)})',
        ),
      );
    } catch (e) {
      debugPrint('DetailScreen: share failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not share. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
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
    final a = widget.scored.analysis;
    final saju = a.saju;
    return Scaffold(
      appBar: AppBar(title: const Text('Name detail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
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
                      'Score ${a.total.round()} / 100',
                      style: const TextStyle(
                        color: AppTheme.gold,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'SAJU',
              style: TextStyle(
                color: AppTheme.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _pillar('Year', saju.year),
                const SizedBox(width: 8),
                _pillar('Month', saju.month),
                const SizedBox(width: 8),
                _pillar('Day', saju.day),
                const SizedBox(width: 8),
                _pillar('Hour', saju.hour),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              sajuSummaryEn(saju),
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'HANJA MEANINGS',
              style: TextStyle(
                color: AppTheme.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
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
            const SizedBox(height: 16),
            const Text(
              'SCORES',
              style: TextStyle(
                color: AppTheme.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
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
              const Text(
                'Note: one of the characters weakens your saju balance — consider another candidate.',
                style: TextStyle(color: AppTheme.secondary, fontSize: 13),
              ),
            ],
            const SizedBox(height: 24),
            const Text(
              'YOUR NAME CARD',
              style: TextStyle(
                color: AppTheme.secondary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: RepaintBoundary(
                key: _cardKey,
                child: NameCard(analysis: a),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _sharing ? null : _shareCard,
              icon: const Icon(Icons.share),
              label: const Text('Share name card'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _toggleSave,
              icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_outline),
              label: Text(_saved ? 'Saved' : 'Save'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Simplified saju reading for fun. Not a legal name.',
              style: TextStyle(color: AppTheme.secondary, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

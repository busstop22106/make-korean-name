import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../engine/name_spelling.dart';
import '../engine/pronunciation.dart';
import '../engine/transliteration.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/listen_button.dart';
import '../widgets/section_label.dart';

/// Your own name written in Hangul: the common rule-based spelling,
/// the established official spelling, and the syllable-by-syllable
/// pronunciation guide — with audio and copy buttons.
class OwnNameScreen extends StatefulWidget {
  final String initialName;
  const OwnNameScreen({super.key, this.initialName = ''});

  @override
  State<OwnNameScreen> createState() => _OwnNameScreenState();
}

class _OwnNameScreenState extends State<OwnNameScreen> {
  late final TextEditingController _controller;
  String _name = '';

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
    _name = widget.initialName.trim();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) _showSnack(Strings.copiedSnack);
  }

  @override
  Widget build(BuildContext context) {
    final spellings =
        _name.isEmpty ? null : ownNameSpellings(_name);
    final common = spellings?.common ?? '';
    final official = spellings?.official ?? '';
    final showOfficial = spellings != null &&
        (spellings.officialIsKnown || official != common);
    final breakdown =
        common.isEmpty ? <(String, String)>[] : pronunciationGuide(common);
    return Scaffold(
      appBar: AppBar(title: Text(Strings.ownNameTitle)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionLabel(Strings.labelYourName),
            TextField(
              controller: _controller,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                hintText: Strings.hintEnglishName,
              ),
              onChanged: (value) => setState(() => _name = value.trim()),
            ),
            const SizedBox(height: 20),
            if (spellings == null || common.isEmpty) ...[
              Text(
                Strings.errorEnglishLetters,
                style: const TextStyle(color: AppTheme.secondary),
              ),
            ] else ...[
              SectionLabel(Strings.ownNameCommon),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              common,
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.copy),
                            tooltip: Strings.ownNameCopy,
                            onPressed: () => _copy(common),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Strings.ownNameCommonNote,
                        style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ListenButtons(
                        text: common,
                        onUnavailable: () =>
                            _showSnack(Strings.ttsUnavailable),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (showOfficial) ...[
                SectionLabel(Strings.ownNameOfficial),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                official,
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.copy),
                              tooltip: Strings.ownNameCopy,
                              onPressed: () => _copy(official),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          spellings.officialIsKnown
                              ? Strings.ownNameOfficialNote
                              : Strings.ownNameUnknownNote,
                          style: const TextStyle(
                            color: AppTheme.secondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListenButtons(
                          text: official,
                          onUnavailable: () =>
                              _showSnack(Strings.ttsUnavailable),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SectionLabel(Strings.ownNameBreakdown),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      for (final (syllable, hint) in breakdown)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 48,
                                child: Text(
                                  syllable,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                '${Strings.soundsLikeLabel}: $hint',
                                style: const TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        transliteratedSyllables(_name).isEmpty
                            ? ''
                            : '${Strings.callFormLabel}: '
                                '${callForm(transliterate(_name).split(' ').first)}',
                        style: const TextStyle(
                          color: AppTheme.secondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../engine/share_link.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/listen_button.dart';
import '../widgets/section_label.dart';
import 'input_screen.dart';

/// Display-only view for a name opened from a share link (web page or
/// Android App Link). No ads, no save, no reveal gating — the shared
/// name is shown directly, with a call-to-action to make your own.
class SharedNameScreen extends StatelessWidget {
  final SharedName shared;

  const SharedNameScreen({super.key, required this.shared});

  @override
  Widget build(BuildContext context) {
    final syllables = shared.givenName.split('');
    final hanjaChars = shared.hanja.split('');
    final meanings = shared.meanings;
    final showRows = !shared.isPureKorean &&
        hanjaChars.length == syllables.length &&
        meanings.length == syllables.length;
    return Scaffold(
      appBar: AppBar(title: Text(Strings.sharedTitle)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Strings.sharedNote,
              style: const TextStyle(color: AppTheme.secondary, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      shared.isPureKorean
                          ? shared.fullName
                          : '${shared.fullName}  ${shared.hanjaName}',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      shared.romanization,
                      style: const TextStyle(
                        color: AppTheme.secondary,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      Strings.scoreOf(shared.score),
                      style: const TextStyle(
                        color: AppTheme.gold,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListenButtons(
                      text: shared.fullName,
                      onUnavailable: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(Strings.ttsUnavailable)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SectionLabel(Strings.sharedMeaning),
            const SizedBox(height: 8),
            if (shared.isPureKorean) ...[
              Text(
                Strings.sharedPureKorean,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
              if (shared.meaning.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  shared.meaning,
                  style: const TextStyle(
                    color: AppTheme.secondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ] else if (showRows) ...[
              for (var i = 0; i < syllables.length; i++)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text('${syllables[i]} · ${hanjaChars[i]}'),
                    subtitle: Text(
                      meanings[i],
                      style: const TextStyle(color: AppTheme.secondary),
                    ),
                  ),
                ),
            ] else ...[
              Text(
                shared.meaning,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const InputScreen(),
                  ),
                  (route) => false,
                );
              },
              child: Text(Strings.sharedCta),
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

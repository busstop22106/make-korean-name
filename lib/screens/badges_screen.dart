import 'package:flutter/material.dart';

import '../engine/retention.dart';
import '../services/streak_service.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/badge_card.dart';
import '../widgets/listen_button.dart';
import '../widgets/section_label.dart';

/// Streak, phrase of the day, and the collectible badge cards —
/// all local, no accounts, no notifications.
class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final phrase = phraseOfTheDay(today);
    return Scaffold(
      appBar: AppBar(title: Text(Strings.badgesTitle)),
      body: FutureBuilder<RetentionState>(
        future: StreakService.load(),
        builder: (context, snapshot) {
          final state = snapshot.data ?? const RetentionState();
          final streak = currentStreak(state.openDays, today);
          final earned = earnedBadges(state, today);
          return SingleChildScrollView(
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
                          Strings.streakLabel(streak),
                          style: const TextStyle(
                            color: AppTheme.gold,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Strings.streakHint,
                          style: const TextStyle(
                            color: AppTheme.secondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SectionLabel(Strings.phraseTitle),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          phrase.korean,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          phrase.romanized,
                          style: const TextStyle(
                            color: AppTheme.gold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          phrase.english,
                          style: const TextStyle(
                            color: AppTheme.secondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ListenButtons(
                          text: phrase.korean,
                          onUnavailable: () =>
                              ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(Strings.ttsUnavailable),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SectionLabel(Strings.badgesTitle),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: badgeDefs.length,
                  itemBuilder: (context, index) {
                    final badge = badgeDefs[index];
                    return BadgeCard(
                      badge: badge,
                      earned: earned.contains(badge.id),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

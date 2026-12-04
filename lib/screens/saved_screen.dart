import 'package:flutter/material.dart';

import '../engine/romanization.dart';
import '../engine/scored_name.dart';
import '../l10n/strings.dart';
import '../services/favorites.dart';
import '../theme.dart';
import 'compare_screen.dart';
import 'detail_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  late Future<List<SavedName>> _future;

  @override
  void initState() {
    super.initState();
    _future = FavoritesService.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(Strings.savedNames)),
      body: FutureBuilder<List<SavedName>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final names = snapshot.data ?? [];
          if (names.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  Strings.savedEmpty,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return Column(
            children: [
              if (names.length >= 2)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => CompareScreen(),
                          ),
                        );
                      },
                      child: Text(Strings.exploreCompare),
                    ),
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  padding: AppTheme.pagePadding(context, 16),
                  itemCount: names.length,
                  itemBuilder: (context, index) {
                    final saved = names[index];
                    final analysis = saved.toAnalysis();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        title: Text(
                          '${analysis.fullName}  ${analysis.hanjaName}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          romanizeFullName(
                            analysis.surname,
                            analysis.givenName,
                          ),
                          style: const TextStyle(color: AppTheme.secondary),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: Strings.removeTooltip,
                          onPressed: () async {
                            await FavoritesService.remove(saved);
                            if (mounted) {
                              setState(() {
                                _future = FavoritesService.load();
                              });
                            }
                          },
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => DetailScreen(
                                scored: ScoredName(
                                  analysis: analysis,
                                  baby: saved.baby,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

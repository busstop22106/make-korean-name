import 'dart:async';

import 'package:flutter/material.dart';

import '../data/learn_content.dart';
import '../engine/deterministic.dart';
import '../engine/pronunciation.dart';
import '../engine/quiz.dart';
import '../engine/retention.dart';
import '../services/streak_service.dart';
import '../l10n/strings.dart';
import '../theme.dart';
import '../widgets/listen_button.dart';
import '../widgets/section_label.dart';

/// Name-focused learning: short bundled guides, the Hangul chart
/// with audio, and a 30-second name-reading quiz.
class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(Strings.learnTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: Strings.learnGuides),
              Tab(text: Strings.learnChart),
              Tab(text: Strings.learnQuiz),
            ],
            labelColor: AppTheme.gold,
            unselectedLabelColor: AppTheme.secondary,
            indicatorColor: AppTheme.gold,
          ),
        ),
        body: const TabBarView(
          children: [
            _GuidesTab(),
            _ChartTab(),
            _QuizTab(),
          ],
        ),
      ),
    );
  }
}

class _GuidesTab extends StatelessWidget {
  const _GuidesTab();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: AppTheme.pagePadding(context, 16),
      itemCount: guideArticles.length,
      itemBuilder: (context, index) {
        final article = guideArticles[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            title: Text(article.title),
            subtitle: Text(
              article.summary,
              style: const TextStyle(color: AppTheme.secondary),
            ),
            trailing: const Icon(Icons.chevron_right,
                color: AppTheme.secondary),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => _GuideDetailScreen(article: article),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _GuideDetailScreen extends StatelessWidget {
  final GuideArticle article;
  const _GuideDetailScreen({required this.article});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(article.title)),
      body: SingleChildScrollView(
        padding: AppTheme.pagePadding(context, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              article.summary,
              style: const TextStyle(
                color: AppTheme.secondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            for (final paragraph in article.paragraphs)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  paragraph,
                  style: const TextStyle(fontSize: 14, height: 1.6),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChartTab extends StatelessWidget {
  const _ChartTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppTheme.pagePadding(context, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(Strings.chartConsonants),
          _jamoGrid(chartChoseong),
          const SizedBox(height: 20),
          SectionLabel(Strings.chartVowels),
          _jamoGrid(chartJungseong),
          const SizedBox(height: 16),
          Text(
            Strings.chartNote,
            style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _jamoGrid(List<String> jamos) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.85,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: jamos.length,
      itemBuilder: (context, index) {
        final jamo = jamos[index];
        final example = exampleSyllableForJamo(jamo);
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                jamo,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                soundsLike(jamo),
                style: const TextStyle(
                  color: AppTheme.secondary,
                  fontSize: 11,
                ),
              ),
              ListenIconButton(
                text: example,
                onUnavailable: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(Strings.ttsUnavailable)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuizTab extends StatefulWidget {
  const _QuizTab();

  @override
  State<_QuizTab> createState() => _QuizTabState();
}

class _QuizTabState extends State<_QuizTab> {
  int _round = 0;
  late List<QuizQuestion> _questions;
  int _index = 0;
  int _score = 0;
  int _remaining = 30;
  Timer? _timer;
  bool _started = false;
  bool _finished = false;
  String? _feedback;
  int _best = 0;

  @override
  void initState() {
    super.initState();
    _questions = _makeQuestions();
    StreakService.load().then((state) {
      if (mounted) setState(() => _best = state.quizBest);
    });
  }

  List<QuizQuestion> _makeQuestions() {
    final seed = stableHash(dayKey(DateTime.now())) + _round;
    return generateQuizQuestions(seed: seed);
  }

  void _start() {
    setState(() {
      _started = true;
      _finished = false;
      _index = 0;
      _score = 0;
      _remaining = 30;
      _feedback = null;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) {
        timer.cancel();
        _finish();
      } else {
        setState(() => _remaining -= 1);
      }
    });
  }

  void _answer(String answer) {
    if (!_started || _finished) return;
    final question = _questions[_index];
    final correct = answer == question.correctAnswer;
    if (correct) _score += 1;
    setState(() {
      _feedback = correct
          ? Strings.quizCorrect
          : Strings.quizWrong(question.correctAnswer);
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted || _finished) return;
      if (_index + 1 >= _questions.length) {
        _finish();
      } else {
        setState(() {
          _index += 1;
          _feedback = null;
        });
      }
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    await StreakService.recordQuizBest(_score);
    if (!mounted) return;
    setState(() {
      _finished = true;
      _started = false;
      if (_score > _best) _best = _score;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_started && !_finished) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Strings.quizIntro,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 12),
            Text(
              Strings.quizBest(_best),
              style: const TextStyle(color: AppTheme.gold),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _start,
              child: Text(Strings.quizStart),
            ),
          ],
        ),
      );
    }
    if (_finished) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              Strings.quizScore(_score, _questions.length),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              Strings.quizBest(_best),
              style: const TextStyle(color: AppTheme.gold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _round += 1;
                  _questions = _makeQuestions();
                });
                _start();
              },
              child: Text(Strings.quizAgain),
            ),
          ],
        ),
      );
    }
    final question = _questions[_index];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: _remaining / 30,
                  backgroundColor: AppTheme.border,
                  color: AppTheme.gold,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '$_remaining s',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            Strings.quizProgress(_index + 1, _questions.length),
            style: const TextStyle(color: AppTheme.secondary, fontSize: 13),
          ),
          const SizedBox(height: 24),
          Text(
            Strings.quizQuestion,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              question.hangulName,
              style: const TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w800,
                color: AppTheme.gold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: ListenButtons(
              text: question.hangulName,
              onUnavailable: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(Strings.ttsUnavailable)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          for (final option in question.choices)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: _feedback == null ? () => _answer(option) : null,
                child: Text(option),
              ),
            ),
          if (_feedback != null) ...[
            const SizedBox(height: 8),
            Text(
              _feedback!,
              style: const TextStyle(
                color: AppTheme.gold,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

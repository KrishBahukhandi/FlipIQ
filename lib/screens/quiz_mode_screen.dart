import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/card_model.dart';
import '../models/deck_model.dart';
import '../models/session_model.dart';
import '../providers/settings_provider.dart';
import '../providers/stats_provider.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';
import '../widgets/quiz_option_widget.dart';
import 'results_screen.dart';

class _Question {
  final CardModel card;
  final List<String> options;
  final int correctIndex;
  _Question(this.card, this.options, this.correctIndex);
}

class QuizModeScreen extends StatefulWidget {
  final DeckModel deck;
  const QuizModeScreen({super.key, required this.deck});

  @override
  State<QuizModeScreen> createState() => _QuizModeScreenState();
}

class _QuizModeScreenState extends State<QuizModeScreen>
    with SingleTickerProviderStateMixin {
  final _db = DatabaseService.instance;

  late final List<_Question> _questions;
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _answered = false;
  final List<CardModel> _wrong = [];

  Timer? _advanceTimer;
  AnimationController? _timerController;
  late bool _timerEnabled;
  late int _timerDuration;

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();
    _timerEnabled = settings.quizTimerEnabled;
    _timerDuration = settings.timerDuration;

    _questions = _generate(_db.getCardsForDeck(widget.deck.id));

    if (_timerEnabled) {
      _timerController = AnimationController(
        vsync: this,
        duration: Duration(seconds: _timerDuration),
      )..addStatusListener((s) {
          if (s == AnimationStatus.dismissed && !_answered) _onTimeout();
        });
      _startTimer();
    }
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
    _timerController?.dispose();
    super.dispose();
  }

  List<_Question> _generate(List<CardModel> cards) {
    final pool = List.of(cards)..shuffle();
    final count = min(cards.length, AppConstants.maxQuizQuestions);
    final selected = pool.take(count).toList();

    return selected.map((card) {
      final wrongs = cards
          .where((c) => c.id != card.id && c.back != card.back)
          .map((c) => c.back)
          .toSet()
          .toList()
        ..shuffle();
      final options = <String>[card.back, ...wrongs.take(3)]..shuffle();
      return _Question(card, options, options.indexOf(card.back));
    }).toList();
  }

  void _startTimer() => _timerController?.reverse(from: 1);

  void _onTimeout() {
    if (_answered) return;
    setState(() {
      _answered = true;
      _selected = null;
      _wrong.add(_questions[_index].card);
    });
    _scheduleAdvance();
  }

  void _selectOption(int i) {
    if (_answered) return;
    _timerController?.stop();
    final q = _questions[_index];
    setState(() {
      _selected = i;
      _answered = true;
      if (i == q.correctIndex) {
        _score++;
      } else {
        _wrong.add(q.card);
      }
    });
    _scheduleAdvance();
  }

  void _scheduleAdvance() {
    _advanceTimer?.cancel();
    _advanceTimer = Timer(AppConstants.quizFeedbackDelay, _next);
  }

  void _next() {
    _advanceTimer?.cancel();
    if (_index >= _questions.length - 1) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _answered = false;
    });
    if (_timerEnabled) _startTimer();
  }

  Future<void> _finish() async {
    await _db.saveSession(StudySessionModel(
      id: const Uuid().v4(),
      deckId: widget.deck.id,
      totalCards: _questions.length,
      knownCards: _score,
      mode: AppConstants.modeQuiz,
      completedAt: DateTime.now(),
    ));
    await _db.markDeckStudied(widget.deck.id);
    if (!mounted) return;
    await context.read<StatsProvider>().registerStudyToday();
    if (!mounted) return;
    AppRoutes.replace(
      context,
      ResultsScreen(
        mode: AppConstants.modeQuiz,
        deck: widget.deck,
        correct: _score,
        total: _questions.length,
        wrongCards: _wrong,
      ),
    );
  }

  Future<void> _confirmExit() async {
    final exit = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Exit quiz?'),
        content: const Text('Your quiz progress will be lost.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Keep going')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Exit')),
        ],
      ),
    );
    if (exit == true && mounted) Navigator.pop(context);
  }

  QuizOptionState _stateFor(int i, _Question q) {
    if (!_answered) return QuizOptionState.idle;
    if (i == q.correctIndex) return QuizOptionState.correct;
    if (i == _selected) return QuizOptionState.wrong;
    return QuizOptionState.dimmed;
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final q = _questions[_index];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quiz Mode'),
          actions: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppConstants.chipRadius),
                ),
                child: Text('Q ${_index + 1}/${_questions.length}',
                    style: AppTextStyles.button(color: primary)),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            if (_timerEnabled) _timerBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _questionCard(q),
                    const SizedBox(height: 20),
                    ...List.generate(q.options.length, (i) {
                      return QuizOptionWidget(
                        letter: String.fromCharCode(65 + i),
                        text: q.options[i],
                        state: _stateFor(i, q),
                        primaryColor: primary,
                        onTap: _answered ? null : () => _selectOption(i),
                      );
                    }),
                  ],
                ),
              ),
            ),
            if (_answered)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 28, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                AppConstants.buttonRadius)),
                      ),
                      child: Text(
                          _index >= _questions.length - 1
                              ? 'Finish →'
                              : 'Next →',
                          style: AppTextStyles.button(color: Colors.white)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _timerBar() {
    final controller = _timerController!;
    return AnimatedBuilder(
      animation: controller,
      builder: (_, _) {
        final value = controller.value;
        final isLow = value * _timerDuration < 5;
        return Container(
          height: 6,
          color: AppColors.textSecondary.withValues(alpha: 0.15),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value.clamp(0.0, 1.0),
              child: Container(
                color: isLow ? AppColors.error : Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _questionCard(_Question q) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 160),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Question ${_index + 1} of ${_questions.length}',
              style: AppTextStyles.caption(color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          Text(
            q.card.front,
            textAlign: TextAlign.center,
            style: AppTextStyles.h2(
                    color: Theme.of(context).textTheme.bodyLarge?.color)
                .copyWith(fontSize: 20, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';

import '../models/card_model.dart';
import '../models/deck_model.dart';
import '../services/ad_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/score_ring_widget.dart';
import '../widgets/stat_card_widget.dart';
import 'deck_detail_screen.dart';
import 'quiz_mode_screen.dart';
import 'study_mode_screen.dart';

class ResultsScreen extends StatefulWidget {
  final String mode; // study | quiz
  final DeckModel deck;
  final int correct;
  final int total;
  final List<CardModel> wrongCards;

  const ResultsScreen({
    super.key,
    required this.mode,
    required this.deck,
    required this.correct,
    required this.total,
    this.wrongCards = const [],
  });

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  Timer? _adTimer;

  @override
  void initState() {
    super.initState();
    // Trigger interstitial (respecting the frequency cap) after a 1s delay.
    _adTimer = Timer(const Duration(seconds: 1), () {
      AdService.instance.showInterstitialIfDue();
    });
  }

  @override
  void dispose() {
    _adTimer?.cancel();
    super.dispose();
  }

  int get _percent =>
      widget.total == 0 ? 0 : ((widget.correct / widget.total) * 100).round();

  ({String emoji, String title}) get _verdict {
    final p = _percent;
    if (p == 100) return (emoji: '🏆', title: 'Perfect Score!');
    if (p >= 80) return (emoji: '⭐', title: 'Excellent!');
    if (p >= 60) return (emoji: '👍', title: 'Good Job!');
    if (p >= 40) return (emoji: '📚', title: 'Keep Studying!');
    return (emoji: '💪', title: "Don't Give Up!");
  }

  void _tryAgain() {
    final next = widget.mode == AppConstants.modeQuiz
        ? QuizModeScreen(deck: widget.deck)
        : StudyModeScreen(deck: widget.deck);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => next),
    );
  }

  void _backToDeck() {
    final nav = Navigator.of(context);
    nav.popUntil((r) => r.isFirst);
    nav.push(MaterialPageRoute(
      builder: (_) => DeckDetailScreen(deck: widget.deck),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final verdict = _verdict;
    final wrong = widget.total - widget.correct;
    final isQuiz = widget.mode == AppConstants.modeQuiz;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    Text(verdict.emoji, style: const TextStyle(fontSize: 64)),
                    const SizedBox(height: 8),
                    Text(verdict.title,
                        style: AppTextStyles.h1(
                            color:
                                Theme.of(context).textTheme.bodyLarge?.color)),
                    const SizedBox(height: 28),
                    ScoreRingWidget(
                      correct: widget.correct,
                      total: widget.total,
                      color: AppColors.success,
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        Expanded(
                          child: StatCardWidget(
                            emoji: '✅',
                            value: '${widget.correct}',
                            label: 'Correct',
                            accent: AppColors.success,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCardWidget(
                            emoji: '❌',
                            value: '$wrong',
                            label: 'Wrong',
                            accent: AppColors.error,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatCardWidget(
                            emoji: '🎯',
                            value: '$_percent%',
                            label: 'Accuracy',
                            accent: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    if (isQuiz && widget.wrongCards.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      _reviewSection(),
                    ],
                    const SizedBox(height: 28),
                    _actions(),
                  ],
                ),
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  Widget _reviewSection() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border:
            Border.all(color: AppColors.textSecondary.withValues(alpha: 0.15)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text('Review Wrong Answers (${widget.wrongCards.length})',
              style: AppTextStyles.body(
                      color: Theme.of(context).textTheme.bodyLarge?.color)
                  .copyWith(fontWeight: FontWeight.w800)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          children: widget.wrongCards.map((c) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.front,
                      style: AppTextStyles.body(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.color)
                          .copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text('Answer: ${c.back}',
                      style:
                          AppTextStyles.caption(color: AppColors.success)),
                  const Divider(height: 16),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _actions() {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _tryAgain,
            style: OutlinedButton.styleFrom(
              foregroundColor: primary,
              side: BorderSide(color: primary, width: 1.5),
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.buttonRadius)),
            ),
            child: const Text('Try Again'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _backToDeck,
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.buttonRadius)),
            ),
            child: const Text('Back to Deck'),
          ),
        ),
      ],
    );
  }
}

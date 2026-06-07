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
import '../widgets/flip_card_widget.dart';
import 'results_screen.dart';

class StudyModeScreen extends StatefulWidget {
  final DeckModel deck;
  const StudyModeScreen({super.key, required this.deck});

  @override
  State<StudyModeScreen> createState() => _StudyModeScreenState();
}

class _StudyModeScreenState extends State<StudyModeScreen>
    with SingleTickerProviderStateMixin {
  final _db = DatabaseService.instance;

  late List<CardModel> _queue;
  late int _total;
  final Set<String> _struggled = {};

  bool _hasFlipped = false;
  bool _shuffle = true;
  Key _flipKey = UniqueKey();

  late final AnimationController _swipe;
  Offset _target = Offset.zero;
  bool _gotItPending = false;

  @override
  void initState() {
    super.initState();
    _shuffle = context.read<SettingsProvider>().shuffleDefault;
    final cards = _db.getCardsForDeck(widget.deck.id);
    _total = cards.length;
    _queue = List.of(cards);
    if (_shuffle) _queue.shuffle();

    _swipe = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _applyPendingAndAdvance();
        }
      });
  }

  @override
  void dispose() {
    _swipe.dispose();
    super.dispose();
  }

  Animation<Offset> get _slide => Tween<Offset>(
        begin: Offset.zero,
        end: _target,
      ).animate(CurvedAnimation(parent: _swipe, curve: Curves.easeIn));

  void _onGotIt() {
    if (_swipe.isAnimating) return;
    _gotItPending = true;
    _target = const Offset(1.6, 0);
    _swipe.forward(from: 0);
  }

  void _onDontKnow() {
    if (_swipe.isAnimating) return;
    _gotItPending = false;
    _target = const Offset(-1.6, 0);
    _swipe.forward(from: 0);
  }

  Future<void> _applyPendingAndAdvance() async {
    final current = _queue.first;
    if (_gotItPending) {
      await _db.setCardKnown(current.id, true);
      _queue.removeAt(0);
    } else {
      _struggled.add(current.id);
      _queue.removeAt(0);
      _queue.add(current);
    }

    _swipe.reset();
    if (_queue.isEmpty) {
      await _finish();
      return;
    }
    setState(() {
      _hasFlipped = false;
      _flipKey = UniqueKey();
    });
  }

  Future<void> _finish() async {
    final known = _total - _struggled.length;
    await _db.saveSession(StudySessionModel(
      id: const Uuid().v4(),
      deckId: widget.deck.id,
      totalCards: _total,
      knownCards: known,
      mode: AppConstants.modeStudy,
      completedAt: DateTime.now(),
    ));
    await _db.markDeckStudied(widget.deck.id);
    if (!mounted) return;
    await context.read<StatsProvider>().registerStudyToday();
    if (!mounted) return;
    AppRoutes.replace(
      context,
      ResultsScreen(
        mode: AppConstants.modeStudy,
        deck: widget.deck,
        correct: known,
        total: _total,
      ),
    );
  }

  void _restart() {
    setState(() {
      _struggled.clear();
      _queue = _db.getCardsForDeck(widget.deck.id);
      if (_shuffle) _queue.shuffle();
      _hasFlipped = false;
      _flipKey = UniqueKey();
    });
  }

  void _toggleShuffle() {
    setState(() {
      _shuffle = !_shuffle;
      if (_shuffle) _queue.shuffle();
      _flipKey = UniqueKey();
      _hasFlipped = false;
    });
  }

  Future<void> _confirmExit() async {
    final exit = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Exit study session?'),
        content: const Text("Your progress this session won't be saved."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Keep studying')),
          TextButton(
              onPressed: () => Navigator.pop(c, true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Exit')),
        ],
      ),
    );
    if (exit == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final completed = _total - _queue.length;
    final current = _queue.isNotEmpty ? _queue.first : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              _topBar(completed, primary),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: _total == 0 ? 0 : completed / _total,
                minHeight: 6,
                backgroundColor: primary.withValues(alpha: 0.15),
                valueColor: AlwaysStoppedAnimation<Color>(primary),
              ),
              Expanded(
                child: current == null
                    ? const SizedBox.shrink()
                    : Column(
                        children: [
                          const Spacer(),
                          SlideTransition(
                            position: _slide,
                            child: SizedBox(
                              width: 340,
                              height: 240,
                              child: FlipCardWidget(
                                key: _flipKey,
                                front: current.front,
                                back: current.back,
                                primaryColor: primary,
                                onFlipDone: (_) {
                                  if (!_hasFlipped) {
                                    setState(() => _hasFlipped = true);
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          if (_hasFlipped)
                            _actionRow()
                          else
                            const TapToFlipHint(),
                          const Spacer(),
                          _shuffleChip(),
                          const SizedBox(height: 16),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(int completed, Color primary) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: _confirmExit,
          ),
          Text('$completed / $_total',
              style: AppTextStyles.body(
                      color: Theme.of(context).textTheme.bodyLarge?.color)
                  .copyWith(fontWeight: FontWeight.w800)),
          IconButton(
            tooltip: 'Restart',
            icon: const Icon(Icons.refresh),
            onPressed: _restart,
          ),
        ],
      ),
    );
  }

  Widget _actionRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _onDontKnow,
              icon: const Icon(Icons.close),
              label: const Text("Don't Know"),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error, width: 1.6),
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppConstants.buttonRadius)),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _onGotIt,
              icon: const Icon(Icons.check),
              label: const Text('Got It'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppConstants.buttonRadius)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shuffleChip() {
    return GestureDetector(
      onTap: _toggleShuffle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.textSecondary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppConstants.chipRadius),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shuffle,
                size: 16,
                color: _shuffle ? Theme.of(context).colorScheme.primary : AppColors.textSecondary),
            const SizedBox(width: 6),
            Text('Shuffle: ${_shuffle ? 'ON' : 'OFF'}',
                style: AppTextStyles.caption(
                        color: _shuffle
                            ? Theme.of(context).colorScheme.primary
                            : AppColors.textSecondary)
                    .copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

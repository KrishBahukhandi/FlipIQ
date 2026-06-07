import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/card_model.dart';
import '../models/deck_model.dart';
import '../providers/card_provider.dart';
import '../providers/deck_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';
import 'card_editor_screen.dart';
import 'create_deck_screen.dart';
import 'quiz_mode_screen.dart';
import 'study_mode_screen.dart';

class DeckDetailScreen extends StatefulWidget {
  final DeckModel deck;
  const DeckDetailScreen({super.key, required this.deck});

  @override
  State<DeckDetailScreen> createState() => _DeckDetailScreenState();
}

class _DeckDetailScreenState extends State<DeckDetailScreen> {
  DeckModel get deck => widget.deck;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CardProvider>().loadCards(deck.id);
    });
  }

  void _reload() => context.read<CardProvider>().loadCards(deck.id);

  Future<void> _study(List<CardModel> cards) async {
    if (cards.length < 2) return;
    await AppRoutes.push(context, StudyModeScreen(deck: deck));
    if (mounted) {
      _reload();
      setState(() {});
    }
  }

  Future<void> _quiz(List<CardModel> cards) async {
    if (cards.length < 2) return;
    await AppRoutes.push(context, QuizModeScreen(deck: deck));
    if (mounted) {
      _reload();
      setState(() {});
    }
  }

  Future<void> _editDeck() async {
    await AppRoutes.push(context, CreateDeckScreen(deck: deck));
    if (mounted) {
      _reload();
      setState(() {});
    }
  }

  void _deleteDeck() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete deck?'),
        content: Text(
            '"${deck.title}" and all its cards will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () {
              context.read<DeckProvider>().deleteDeck(deck.id);
              Navigator.pop(dialogContext); // close dialog
              Navigator.pop(context); // close detail screen
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _addCard() {
    showCardEditor(
      context,
      deckId: deck.id,
      onSave: (card) => context.read<CardProvider>().addCard(card),
    );
  }

  void _editCard(CardModel card) {
    showCardEditor(
      context,
      deckId: deck.id,
      existing: card,
      onSave: (c) => context.read<CardProvider>().updateCard(c),
    );
  }

  void _deleteCard(CardModel card) {
    final provider = context.read<CardProvider>();
    provider.deleteCard(card);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Card deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => provider.restoreCard(card),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.deckColor(deck.colorIndex);
    final primary = Theme.of(context).colorScheme.primary;
    final cards = context.watch<CardProvider>().cards;
    final mastered = cards.where((c) => c.isKnown).length;
    final canPlay = cards.length >= 2;

    return Scaffold(
      appBar: AppBar(
        title: Text(deck.title, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => v == 'edit' ? _editDeck() : _deleteDeck(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit Deck')),
              PopupMenuItem(value: 'delete', child: Text('Delete Deck')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCard,
        backgroundColor: primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _hero(color, cards.length),
          const SizedBox(height: 20),
          _actionButtons(canPlay, cards, primary),
          const SizedBox(height: 20),
          _progress(mastered, cards.length),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('All Cards',
                  style: AppTextStyles.body(
                          color: Theme.of(context).textTheme.bodyLarge?.color)
                      .copyWith(fontWeight: FontWeight.w800, fontSize: 16)),
              Text('${cards.length}',
                  style: AppTextStyles.body(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          if (cards.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text('No cards yet. Tap + to add one.',
                    style:
                        AppTextStyles.body(color: AppColors.textSecondary)),
              ),
            )
          else
            ...cards.map(_cardTile),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _hero(Color color, int cardCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.2)!],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(deck.title,
              style: AppTextStyles.h1(color: Colors.white)
                  .copyWith(fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text('$cardCount ${cardCount == 1 ? 'card' : 'cards'} · ${deck.category}',
              style: AppTextStyles.body(
                  color: Colors.white.withValues(alpha: 0.9))),
          const SizedBox(height: 4),
          Text(formatLastStudied(deck.lastStudied),
              style: AppTextStyles.caption(
                  color: Colors.white.withValues(alpha: 0.8))),
        ],
      ),
    );
  }

  Widget _actionButtons(bool canPlay, List<CardModel> cards, Color primary) {
    return Tooltip(
      message: canPlay ? '' : 'Add at least 2 cards',
      triggerMode:
          canPlay ? TooltipTriggerMode.manual : TooltipTriggerMode.tap,
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: canPlay ? () => _study(cards) : null,
              icon: const Icon(Icons.style),
              label: const Text('Study'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppConstants.buttonRadius)),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: canPlay ? () => _quiz(cards) : null,
              icon: const Icon(Icons.psychology),
              label: const Text('Quiz'),
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: BorderSide(color: primary, width: 1.5),
                minimumSize: const Size.fromHeight(52),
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

  Widget _progress(int mastered, int total) {
    final value = total == 0 ? 0.0 : mastered / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$mastered of $total cards mastered',
            style: AppTextStyles.body(color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 10,
            backgroundColor: AppColors.success.withValues(alpha: 0.15),
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppColors.success),
          ),
        ),
      ],
    );
  }

  Widget _cardTile(CardModel card) {
    return Dismissible(
      key: ValueKey(card.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteCard(card),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          border:
              Border.all(color: AppColors.textSecondary.withValues(alpha: 0.15)),
        ),
        child: ListTile(
          title: Text(card.front,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body(
                      color: Theme.of(context).textTheme.bodyLarge?.color)
                  .copyWith(fontWeight: FontWeight.w700)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(card.back,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption(color: AppColors.textSecondary)),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: () => _editCard(card),
          ),
          onTap: () => _editCard(card),
        ),
      ),
    );
  }
}

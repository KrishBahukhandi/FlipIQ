import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/card_model.dart';
import '../models/deck_model.dart';
import '../providers/deck_provider.dart';
import '../services/database_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';
import 'card_editor_screen.dart';

/// Create a new deck or edit an existing one (pass [deck]).
class CreateDeckScreen extends StatefulWidget {
  final DeckModel? deck;
  const CreateDeckScreen({super.key, this.deck});

  @override
  State<CreateDeckScreen> createState() => _CreateDeckScreenState();
}

class _CreateDeckScreenState extends State<CreateDeckScreen> {
  static const _uuid = Uuid();
  final _titleController = TextEditingController();

  String _category = AppConstants.categories.first;
  int _colorIndex = 0;
  final List<CardModel> _cards = [];
  final Set<String> _originalCardIds = {};

  bool get _isEditing => widget.deck != null;

  @override
  void initState() {
    super.initState();
    final deck = widget.deck;
    if (deck != null) {
      _titleController.text = deck.title;
      _category = deck.category;
      _colorIndex = deck.colorIndex;
      final existing = DatabaseService.instance.getCardsForDeck(deck.id);
      _cards.addAll(existing);
      _originalCardIds.addAll(existing.map((c) => c.id));
    }
    _titleController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  bool get _canSave => _titleController.text.trim().isNotEmpty;

  String get _deckId => widget.deck?.id ?? _pendingDeckId;
  late final String _pendingDeckId = _uuid.v4();

  Future<void> _save() async {
    if (!_canSave) return;
    final db = DatabaseService.instance;

    final deck = widget.deck ??
        DeckModel(
          id: _pendingDeckId,
          title: '',
          category: _category,
          colorIndex: _colorIndex,
          createdAt: DateTime.now(),
        );
    deck.title = _titleController.text.trim();
    deck.category = _category;
    deck.colorIndex = _colorIndex;

    await context.read<DeckProvider>().saveDeck(deck);

    // Persist cards and reconcile deletions (edit mode).
    await db.saveCards(_cards);
    final currentIds = _cards.map((c) => c.id).toSet();
    for (final id in _originalCardIds.difference(currentIds)) {
      await db.deleteCard(id);
    }

    if (mounted) Navigator.pop(context);
  }

  void _addCard() {
    showCardEditor(
      context,
      deckId: _deckId,
      onSave: (card) => setState(() => _cards.add(card)),
    );
  }

  void _editCard(int index) {
    showCardEditor(
      context,
      deckId: _deckId,
      existing: _cards[index],
      onSave: (card) => setState(() => _cards[index] = card),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Deck' : 'New Deck'),
        actions: [
          TextButton(
            onPressed: _canSave ? _save : null,
            child: Text('Save',
                style: AppTextStyles.button(
                    color: _canSave ? primary : AppColors.textSecondary)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _titleController,
            maxLength: AppConstants.maxDeckTitleLength,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            decoration: const InputDecoration(
              hintText: 'Deck title (e.g. Biology Chapter 3)',
              border: UnderlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          _sectionLabel('Category'),
          const SizedBox(height: 10),
          _categorySelector(primary),
          const SizedBox(height: 24),
          _sectionLabel('Deck Color'),
          const SizedBox(height: 12),
          _colorPicker(),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 8),
          _sectionLabel('Cards (${_cards.length} added)'),
          const SizedBox(height: 12),
          ..._cards.asMap().entries.map((e) => _cardRow(e.key, e.value)),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _addCard,
            icon: const Icon(Icons.add),
            label: const Text('Add Card'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primary,
              side: BorderSide(color: primary, width: 1.5),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppConstants.buttonRadius)),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'You can add more cards later from the deck view.',
              style: AppTextStyles.caption(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(text,
      style: AppTextStyles.body(
              color: Theme.of(context).textTheme.bodyLarge?.color)
          .copyWith(fontWeight: FontWeight.w800, fontSize: 16));

  Widget _categorySelector(Color primary) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: AppConstants.categories.map((cat) {
          final selected = cat == _category;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _category = cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppConstants.chipRadius),
                  border: Border.all(
                      color: selected ? primary : AppColors.textSecondary,
                      width: 1.4),
                ),
                child: Text(
                  cat,
                  style: AppTextStyles.button(
                      color: selected ? Colors.white : AppColors.textSecondary),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _colorPicker() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(AppColors.deckColors.length, (i) {
        final color = AppColors.deckColors[i];
        final selected = i == _colorIndex;
        return GestureDetector(
          onTap: () => setState(() => _colorIndex = i),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: selected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
              boxShadow: selected
                  ? [
                      BoxShadow(
                          color: color.withValues(alpha: 0.5),
                          blurRadius: 8,
                          spreadRadius: 1)
                    ]
                  : null,
            ),
            child: selected
                ? const Icon(Icons.check, color: Colors.white, size: 22)
                : null,
          ),
        );
      }),
    );
  }

  Widget _cardRow(int index, CardModel card) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        border: Border.all(color: AppColors.textSecondary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              card.front,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body(
                  color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: () => _editCard(index),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                size: 20, color: AppColors.error),
            onPressed: () => setState(() => _cards.removeAt(index)),
          ),
        ],
      ),
    );
  }
}

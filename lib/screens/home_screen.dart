import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/deck_model.dart';
import '../providers/deck_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/stats_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_routes.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/deck_card_widget.dart';
import 'create_deck_screen.dart';
import 'deck_detail_screen.dart';
import 'quiz_mode_screen.dart';
import 'study_mode_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  bool _isGrid = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeckProvider>().loadDecks();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _refresh() {
    context.read<DeckProvider>().loadDecks();
    context.read<StatsProvider>().load();
  }

  Future<void> _openDeck(DeckModel deck) async {
    await AppRoutes.push(context, DeckDetailScreen(deck: deck));
    if (mounted) _refresh();
  }

  Future<void> _startStudy(DeckModel deck) async {
    final count = context.read<DeckProvider>().cardCount(deck.id);
    if (count < 2) {
      _needMoreCards();
      return;
    }
    await AppRoutes.push(context, StudyModeScreen(deck: deck));
    if (mounted) _refresh();
  }

  Future<void> _startQuiz(DeckModel deck) async {
    final count = context.read<DeckProvider>().cardCount(deck.id);
    if (count < 2) {
      _needMoreCards();
      return;
    }
    await AppRoutes.push(context, QuizModeScreen(deck: deck));
    if (mounted) _refresh();
  }

  void _needMoreCards() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add at least 2 cards first.')),
    );
  }

  Future<void> _createDeck() async {
    await AppRoutes.push(context, const CreateDeckScreen());
    if (mounted) _refresh();
  }

  void _showDeckOptions(DeckModel deck) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit Deck'),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await AppRoutes.push(
                      context, CreateDeckScreen(deck: deck));
                  if (mounted) _refresh();
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline,
                    color: AppColors.error),
                title: const Text('Delete Deck',
                    style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDelete(deck);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(DeckModel deck) {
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
            onPressed: () {
              context.read<DeckProvider>().deleteDeck(deck.id);
              Navigator.pop(dialogContext);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final deckProvider = context.watch<DeckProvider>();
    final primary = context.watch<SettingsProvider>().primaryColor;
    final decks = deckProvider.filteredDecks;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Row(
          children: [
            Icon(Icons.bolt, color: primary),
            const SizedBox(width: 4),
            Text('FlipIQ',
                style: AppTextStyles.h2(
                        color: Theme.of(context).textTheme.bodyLarge?.color)
                    .copyWith(fontWeight: FontWeight.w900)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: primary.withValues(alpha: 0.15),
              child: Text('F',
                  style: AppTextStyles.button(color: primary)),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createDeck,
        backgroundColor: primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _greetingBanner(deckProvider, primary),
                  const SizedBox(height: 16),
                  _searchBar(primary),
                  const SizedBox(height: 20),
                  _sectionHeader(),
                  const SizedBox(height: 12),
                  if (decks.isEmpty)
                    _emptyState(deckProvider.searchQuery.isNotEmpty)
                  else if (_isGrid)
                    _deckGrid(decks)
                  else
                    _deckList(decks),
                ],
              ),
            ),
          ),
          const BannerAdWidget(),
        ],
      ),
    );
  }

  Widget _greetingBanner(DeckProvider provider, Color primary) {
    final streak = context.watch<StatsProvider>().currentStreak;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, Color.lerp(primary, Colors.black, 0.18)!],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$_greeting! 👋',
              style: AppTextStyles.h2(color: Colors.white)
                  .copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            'You have ${provider.totalDecks} '
            '${provider.totalDecks == 1 ? 'deck' : 'decks'} · '
            '${provider.totalCards} cards total',
            style: AppTextStyles.body(
                color: Colors.white.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(AppConstants.chipRadius),
            ),
            child: Text(
              '🔥 $streak day${streak == 1 ? '' : 's'} streak',
              style: AppTextStyles.button(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar(Color primary) {
    return TextField(
      controller: _searchController,
      onChanged: (v) => context.read<DeckProvider>().setSearchQuery(v),
      decoration: InputDecoration(
        hintText: 'Search your decks...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.04),
        contentPadding: const EdgeInsets.symmetric(vertical: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.chipRadius),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _sectionHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('My Decks',
            style: AppTextStyles.body(
                    color: Theme.of(context).textTheme.bodyLarge?.color)
                .copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
        IconButton(
          tooltip: _isGrid ? 'List view' : 'Grid view',
          icon: Icon(_isGrid ? Icons.view_list_rounded : Icons.grid_view_rounded),
          onPressed: () => setState(() => _isGrid = !_isGrid),
        ),
      ],
    );
  }

  Widget _deckGrid(List<DeckModel> decks) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: decks.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 218,
      ),
      itemBuilder: (_, i) => _buildDeckCard(decks[i]),
    );
  }

  Widget _deckList(List<DeckModel> decks) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: decks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _buildDeckCard(decks[i]),
    );
  }

  Widget _buildDeckCard(DeckModel deck) {
    final count = context.read<DeckProvider>().cardCount(deck.id);
    return DeckCardWidget(
      deck: deck,
      cardCount: count,
      onTap: () => _openDeck(deck),
      onStudy: () => _startStudy(deck),
      onQuiz: () => _startQuiz(deck),
      onLongPress: () => _showDeckOptions(deck),
    );
  }

  Widget _emptyState(bool isSearching) {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.style_outlined,
                size: 88, color: AppColors.textSecondary.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(isSearching ? 'No decks found' : 'No decks yet',
                style: AppTextStyles.h2(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(
              isSearching
                  ? 'Try a different search.'
                  : 'Tap + to create your first deck',
              style: AppTextStyles.body(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

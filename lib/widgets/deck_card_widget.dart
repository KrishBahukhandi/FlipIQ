import 'package:flutter/material.dart';

import '../models/deck_model.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';

/// A single deck item shown in the home grid/list.
class DeckCardWidget extends StatelessWidget {
  final DeckModel deck;
  final int cardCount;
  final VoidCallback onTap;
  final VoidCallback onStudy;
  final VoidCallback onQuiz;
  final VoidCallback onLongPress;

  const DeckCardWidget({
    super.key,
    required this.deck,
    required this.cardCount,
    required this.onTap,
    required this.onStudy,
    required this.onQuiz,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppColors.deckColor(deck.colorIndex);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(AppConstants.cardRadius),
      clipBehavior: Clip.antiAlias,
      elevation: 1.5,
      shadowColor: Colors.black26,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Color accent bar (6px).
              Container(width: 6, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        deck.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body(color: textColor)
                            .copyWith(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      _CategoryChip(label: deck.category, color: color),
                      const SizedBox(height: 8),
                      Text('$cardCount ${cardCount == 1 ? 'card' : 'cards'}',
                          style: AppTextStyles.caption(
                              color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text(formatLastStudied(deck.lastStudied),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption(
                              color: AppColors.textSecondary)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _MiniButton(
                              label: 'Study',
                              filled: true,
                              color: color,
                              onTap: onStudy,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: _MiniButton(
                              label: 'Quiz',
                              filled: false,
                              color: color,
                              onTap: onQuiz,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final Color color;
  const _CategoryChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppConstants.chipRadius),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption(color: color)
            .copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  final String label;
  final bool filled;
  final Color color;
  final VoidCallback onTap;

  const _MiniButton({
    required this.label,
    required this.filled,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? color : Colors.transparent,
      borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        child: Container(
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
            border: filled ? null : Border.all(color: color, width: 1.5),
          ),
          child: Text(
            label,
            style: AppTextStyles.button(
                color: filled ? Colors.white : color),
          ),
        ),
      ),
    );
  }
}

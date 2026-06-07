import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';

enum QuizOptionState { idle, correct, wrong, dimmed }

/// An A/B/C/D answer option button used in Quiz Mode.
class QuizOptionWidget extends StatelessWidget {
  final String letter; // A, B, C, D
  final String text;
  final QuizOptionState state;
  final Color primaryColor;
  final VoidCallback? onTap;

  const QuizOptionWidget({
    super.key,
    required this.letter,
    required this.text,
    required this.state,
    required this.primaryColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color borderColor;
    Color fillColor;
    Color contentColor;
    IconData? trailingIcon;

    switch (state) {
      case QuizOptionState.idle:
        borderColor = theme.dividerColor;
        fillColor = theme.cardColor;
        contentColor = theme.textTheme.bodyLarge?.color ?? AppColors.textPrimary;
        break;
      case QuizOptionState.correct:
        borderColor = AppColors.success;
        fillColor = AppColors.success.withValues(alpha: 0.14);
        contentColor = AppColors.success;
        trailingIcon = Icons.check_circle;
        break;
      case QuizOptionState.wrong:
        borderColor = AppColors.error;
        fillColor = AppColors.error.withValues(alpha: 0.14);
        contentColor = AppColors.error;
        trailingIcon = Icons.cancel;
        break;
      case QuizOptionState.dimmed:
        borderColor = theme.dividerColor;
        fillColor = theme.cardColor;
        contentColor = AppColors.textSecondary;
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
        border: Border.all(color: borderColor, width: 1.8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppConstants.buttonRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                _LetterBadge(letter: letter, color: contentColor),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    text,
                    style: AppTextStyles.body(color: contentColor)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(trailingIcon, color: contentColor, size: 22),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LetterBadge extends StatelessWidget {
  final String letter;
  final Color color;
  const _LetterBadge({required this.letter, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
      ),
      child: Text(
        letter,
        style: AppTextStyles.button(color: color),
      ),
    );
  }
}

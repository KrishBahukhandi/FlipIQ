import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';

/// 3D horizontal flip card used in Study Mode.
///
/// Front face: white card with a "QUESTION" label and the card's front text.
/// Back face: [primaryColor] background with an "ANSWER" label and back text.
class FlipCardWidget extends StatelessWidget {
  final String front;
  final String back;
  final Color primaryColor;
  final ValueChanged<bool>? onFlipDone;

  const FlipCardWidget({
    super.key,
    required this.front,
    required this.back,
    required this.primaryColor,
    this.onFlipDone,
  });

  @override
  Widget build(BuildContext context) {
    return FlipCard(
      direction: FlipDirection.HORIZONTAL,
      speed: 400,
      onFlipDone: onFlipDone,
      front: _face(
        label: 'QUESTION',
        text: front,
        background: Colors.white,
        labelColor: AppColors.textSecondary,
        textColor: AppColors.textPrimary,
      ),
      back: _face(
        label: 'ANSWER',
        text: back,
        background: primaryColor,
        labelColor: Colors.white70,
        textColor: Colors.white,
      ),
    );
  }

  Widget _face({
    required String label,
    required String text,
    required Color background,
    required Color labelColor,
    required Color textColor,
  }) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Text(
              label,
              style: AppTextStyles.caption(color: labelColor)
                  .copyWith(letterSpacing: 1.5, fontWeight: FontWeight.w700),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: AppTextStyles.h2(color: textColor)
                    .copyWith(fontWeight: FontWeight.w800, height: 1.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hint label shown under the card until the first flip.
class TapToFlipHint extends StatelessWidget {
  const TapToFlipHint({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.touch_app_outlined,
            size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text('Tap to flip',
            style: AppTextStyles.caption(color: AppColors.textSecondary)),
      ],
    );
  }
}

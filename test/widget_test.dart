import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flipiq/utils/app_colors.dart';
import 'package:flipiq/widgets/stat_card_widget.dart';

void main() {
  testWidgets('StatCardWidget renders its value and label',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: StatCardWidget(
            emoji: '🔥',
            value: '7',
            label: 'Day Streak',
            accent: AppColors.accent,
          ),
        ),
      ),
    );

    expect(find.text('7'), findsOneWidget);
    expect(find.text('Day Streak'), findsOneWidget);
    expect(find.text('🔥'), findsOneWidget);
  });
}

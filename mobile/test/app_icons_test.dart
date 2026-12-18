import 'package:bookie_ai/core/icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppIcons.category', () {
    test('maps icon names stored by new default categories', () {
      expect(AppIcons.category('utensils'), Icons.restaurant_outlined);
      expect(AppIcons.category('piggy-bank'), Icons.savings_outlined);
      expect(AppIcons.category(' Package '), Icons.inventory_2_outlined);
    });

    test('maps emoji stored by older rows to the same icons', () {
      expect(AppIcons.category('🍔'), AppIcons.category('utensils'));
      // With and without the U+FE0F variation selector.
      expect(AppIcons.category('✈️'), Icons.flight_outlined);
      expect(AppIcons.category('✈'), Icons.flight_outlined);
      expect(AppIcons.category('🏛️'), Icons.account_balance_outlined);
      // ZWJ family sequence.
      expect(AppIcons.category('👨‍👩‍👧'), Icons.family_restroom);
    });

    test('falls back to a generic icon for unknown or empty values', () {
      expect(AppIcons.category(null), AppIcons.categoryFallback);
      expect(AppIcons.category(''), AppIcons.categoryFallback);
      expect(AppIcons.category('🦄'), AppIcons.categoryFallback);
      expect(AppIcons.category('not-an-icon'), AppIcons.categoryFallback);
    });
  });

  testWidgets('CategoryIcon renders an Icon, never the stored text',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CategoryIcon('🍔'))),
    );
    expect(find.byIcon(Icons.restaurant_outlined), findsOneWidget);
    expect(find.text('🍔'), findsNothing);
  });
}

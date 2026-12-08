// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:ai_recipe_generator/main.dart';

void main() {
  testWidgets('Recipe app renders its main controls', (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeApp());

    expect(find.text('AI Recipe Generator'), findsOneWidget);
    expect(find.text('Generate Recipe with AI'), findsOneWidget);
    expect(find.text('Ingredients you have'), findsOneWidget);
    expect(find.text('Dietary Preference'), findsOneWidget);
  });
}

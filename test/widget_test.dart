import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:currency_converter/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    // Verify that the app title is displayed
    expect(find.text('Currency Converter'), findsOneWidget);
  });

  testWidgets('UI elements are present', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    // Wait for the async currency loading
    await tester.pumpAndSettle();

    // Verify key UI elements exist
    expect(find.byType(TextField), findsOneWidget); // Amount input field
    expect(find.byType(DropdownButtonFormField<String>), findsNWidgets(2)); // Two dropdowns
    expect(find.text('Convert'), findsOneWidget); // Convert button
  });

  testWidgets('Amount field accepts input', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    // Find the amount text field
    final textField = find.byType(TextField);
    expect(textField, findsOneWidget);

    // Enter text
    await tester.enterText(textField, '100');
    await tester.pump();

    // Verify text was entered
    expect(find.text('100'), findsOneWidget);
  });

  testWidgets('Swap button exists and is tappable', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    // Find the swap button (IconButton with swap_vert icon)
    final swapButton = find.byIcon(Icons.swap_vert);
    expect(swapButton, findsOneWidget);

    // Tap the button
    await tester.tap(swapButton);
    await tester.pump();

    // If no exception thrown, button is tappable
    expect(swapButton, findsOneWidget);
  });

  testWidgets('Convert button is present', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    // Find the convert button
    expect(find.text('Convert'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Convert'), findsOneWidget);
  });
}
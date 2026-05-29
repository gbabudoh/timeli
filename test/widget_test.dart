// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:timeli/main.dart';

void main() {
  testWidgets('Timeli app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: TimeliApp()));

    // Verify that the app loads with the main title
    expect(find.text('Timeli'), findsOneWidget);
    expect(find.text('Your Global Time Assistant'), findsOneWidget);

    // Verify that the bottom navigation is present
    expect(find.text('Pulse'), findsOneWidget);
    expect(find.text('Golden Window'), findsOneWidget);
    expect(find.text('Jet Lag'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Verify that the voice button is present
    expect(find.byIcon(Icons.volume_up), findsOneWidget);

    // Test navigation to Profile screen
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Verify Profile screen loads
    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Manage your Timeli experience'), findsOneWidget);
  });
}

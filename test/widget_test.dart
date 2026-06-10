// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:qualite_eau_forages/main.dart';

void main() {
  testWidgets('Application launches and displays home screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MonApplication());

    // Verify that the app title is visible
    expect(find.text('Forages Ruraux — Qualité Eau'), findsOneWidget);
  });
}

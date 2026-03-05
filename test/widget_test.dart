import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zippy/main.dart'; // Ensure this matches your package name in pubspec.yaml

void main() {
  testWidgets('Zippy app smoke test', (WidgetTester tester) async {
    // 1. Build our app and trigger a frame.
    // We use ZippyApp instead of MyApp
    await tester.pumpWidget(const ZippyApp());

    // 2. Verify that the app title 'Zippy' is present in the AppBar.
    // This confirms the app launched successfully.
    expect(find.text('Zippy'), findsOneWidget);

    // 3. Verify that the Permission Card or Search bar is present
    // (This ensures the home page loaded)
    expect(find.byType(TextField), findsOneWidget); // Finds the search bar
  });
}
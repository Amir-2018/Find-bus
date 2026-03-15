// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:find_bus/main.dart';

void main() {
  testWidgets('Bus Tracker app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BusTrackerApp());

    // Verify that splash screen shows
    expect(find.text('Bus Tracker'), findsOneWidget);
    expect(find.text('Track buses in real-time'), findsOneWidget);
  });
}

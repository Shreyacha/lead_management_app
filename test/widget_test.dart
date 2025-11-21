// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_lead_manager/main.dart';

void main() {
  testWidgets('App launches and shows title', (WidgetTester tester) async {
    await tester.pumpWidget(const MiniLeadApp());
    await tester.pumpAndSettle();

    expect(find.text('Mini Lead Manager'), findsOneWidget);
  });

  testWidgets('Tap add button navigates to Add screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MiniLeadApp());
    await tester.pumpAndSettle();

    // Find FAB and tap
    final fab = find.byType(FloatingActionButton);
    expect(fab, findsOneWidget);
    await tester.tap(fab);
    await tester.pumpAndSettle();

    // Add screen should show Save or Update button
    expect(find.text('Save').first, findsOneWidget);
  });
}

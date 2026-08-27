import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skayla_app/main.dart';

void main() {
  testWidgets('Skayla Shop UI smokescreen test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SkaylaApp());

    // Verify that the brand name is present.
    expect(find.text('Skayla Shop'), findsOneWidget);
    
    // Check for essential widgets.
    expect(find.byIcon(Icons.menu), findsOneWidget);
  });
}

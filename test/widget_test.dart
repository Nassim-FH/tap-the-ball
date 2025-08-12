// Basic Flutter widget test for Tap the Ball game.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tap_the_ball/main.dart';

void main() {
  testWidgets('App loads home screen successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TapTheBallApp());

    // Verify that the app loads with the home screen
    expect(find.text('Tap the Ball'), findsOneWidget);
    expect(find.text('Start Game'), findsOneWidget);
  });

  testWidgets('App has sound toggle button', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TapTheBallApp());

    // Verify that sound toggle exists
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
  });
}

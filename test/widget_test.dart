import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retromotion/main.dart';
import 'package:retromotion/razr_flip.dart';

void main() {
  testWidgets('app builds and shows the closed RAZR', (tester) async {
    await tester.pumpWidget(const RetroMotionApp());
    await tester.pump();

    // The flip widget is present and starts closed (no timers/audio running).
    expect(find.byType(RazrFlip), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

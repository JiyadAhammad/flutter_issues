import 'package:flutte_issue/repro_197474.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
const Duration throttle = Duration(milliseconds: 500);

String fieldText(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

bool enabled(WidgetTester tester, String label) =>
    tester.widget<TextButton>(find.widgetWithText(TextButton, label)).onPressed != null;

Future<void> switchDraft(WidgetTester tester) async {
  await tester.tap(find.text('Switch draft'));
  await tester.pump(); // The frame that gives the field the other controller.
}

Future<void> ctrlZ(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
  await tester.pump();
}

void main() {
  final TargetPlatformVariant linux = TargetPlatformVariant.only(TargetPlatform.linux);

  testWidgets('the first edit after a controller swap can be undone', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Repro()));
    await tester.pump(throttle);
    await switchDraft(tester);
    await tester.pump(throttle);
    await tester.enterText(find.byType(TextField), 'bananas');
    await tester.pump(throttle);
    expect(enabled(tester, 'Undo'), isTrue); // Fails: Undo stays disabled.
    await ctrlZ(tester);
    expect(fieldText(tester), 'banana'); // Fails: still 'bananas'.
  }, variant: linux);

  testWidgets("undo never brings back the previous controller's text", (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Repro()));
    await tester.pump(throttle);
    await tester.enterText(find.byType(TextField), 'apples');
    await tester.pump(const Duration(milliseconds: 200));
    await switchDraft(tester); // Less than 500 ms after the edit.
    await tester.pump(throttle);
    await tester.enterText(find.byType(TextField), 'bananas');
    await tester.pump(throttle);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(fieldText(tester), 'banana'); // Fails: 'apples'.
  }, variant: linux);

  testWidgets('an undo while the new edit is throttled keeps the field text', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Repro()));
    await tester.pump(throttle);
    await tester.enterText(find.byType(TextField), 'apples');
    await tester.pump(const Duration(milliseconds: 200));
    await switchDraft(tester);
    await tester.pump(throttle);
    await tester.enterText(find.byType(TextField), 'bananas');
    await tester.pump(const Duration(milliseconds: 100));
    await ctrlZ(tester);
    expect(fieldText(tester), 'banana'); // Fails: 'apples', and Redo is disabled.
  }, variant: linux);
}
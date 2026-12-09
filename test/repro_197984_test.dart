import 'package:flutte_issue/repro_197984.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:vector_math/vector_math_64.dart' show Quad, Vector3;

void main() {
  test('getNearestPointInside asserts on NaN/Infinity input instead of LateInitializationError', () {
    final quad = Quad.points(
      Vector3(0, 0, 0),
      Vector3(10, 0, 0),
      Vector3(10, 10, 0),
      Vector3(0, 10, 0),
    );

    expect(
      () => InteractiveViewer.getNearestPointInside(Vector3(double.nan, 0, 0), quad),
      throwsAssertionError,
    );
    expect(
      () => InteractiveViewer.getNearestPointInside(Vector3(double.infinity, 0, 0), quad),
      throwsAssertionError,
    );
  });

  testWidgets('InteractiveViewer pan does not crash with NaN pointer sample (#195678)', (
    WidgetTester tester,
  ) async {
    final controller = TransformationController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 400,
            height: 300,
            child: InteractiveViewer(
              transformationController: controller,
              constrained: false,
              minScale: 1,
              maxScale: 6,
              boundaryMargin: const EdgeInsets.symmetric(horizontal: 100),
              child: const SizedBox(width: 2000, height: 300),
            ),
          ),
        ),
      ),
    );

    final Offset center = tester.getCenter(find.byType(InteractiveViewer));
    final TestGesture gesture = await tester.startGesture(center);
    await tester.pump();

    await gesture.moveBy(const Offset(20, 0));
    await tester.pump();

    await gesture.moveTo(const Offset(double.nan, double.nan));
    await tester.pump();

    await gesture.moveBy(const Offset(10, 0));
    await tester.pump();
    await gesture.up();

    expect(tester.takeException(), isNull);
    expect(controller.value.storage.every((double v) => v.isFinite), isTrue);
  });

  testWidgets('Repro197984Page renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Repro197984Page()));
    expect(find.text('Pan me'), findsOneWidget);
  });
}

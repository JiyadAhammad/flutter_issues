import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Modal sheet: a touch lifted while the sheet snaps does not assert _hold == null',
    (WidgetTester tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(400.0, 800.0);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SizedBox.expand())),
      );

      showModalBottomSheet<void>(
        context: tester.element(find.byType(Scaffold)),
        isScrollControlled: true,
        builder: (_) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 2 / 3,
          minChildSize: 1 / 3,
          snap: true,
          snapSizes: const <double>[2 / 3],
          builder: (_, ScrollController controller) => SingleChildScrollView(
            controller: controller,
            child: Column(
              children: <Widget>[for (int i = 0; i < 40; i++) Text('Line $i')],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder line = find.text('Line 3');

      // 1. Drag the sheet so it stops between snap sizes, then release so it starts snapping.
      final TestGesture drag = await tester.startGesture(
        tester.getCenter(line),
      );
      await drag.moveBy(const Offset(0.0, -60.0));
      await tester.pump();
      await drag.moveBy(const Offset(0.0, -60.0));
      await tester.pump();
      await drag.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      // 2. While the sheet is snapping, touch the sheet and lift finger without dragging.
      final TestGesture touch = await tester.startGesture(
        tester.getCenter(line),
      );
      await tester.pump();
      await touch.up();
      await tester.pump();

      // 3. Verify that no assertion error is thrown (Issue #195744 resolved)
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Inline sheet with competing gesture recognizer: touch during snap does not assert',
    (WidgetTester tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(400.0, 800.0);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GestureDetector(
              onTap: () {},
              child: DraggableScrollableSheet(
                initialChildSize: 2 / 3,
                minChildSize: 1 / 3,
                snap: true,
                snapSizes: const <double>[2 / 3],
                builder: (BuildContext context, ScrollController controller) {
                  return SingleChildScrollView(
                    controller: controller,
                    child: Column(
                      children: <Widget>[
                        for (int i = 0; i < 40; i++) Text('Line $i'),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder line = find.text('Line 3');
      final TestGesture drag = await tester.startGesture(
        tester.getCenter(line),
      );
      await drag.moveBy(const Offset(0.0, -60.0));
      await tester.pump();
      await drag.moveBy(const Offset(0.0, -60.0));
      await tester.pump();
      await drag.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      // Touch while snapping and lift without dragging
      final TestGesture touch = await tester.startGesture(
        tester.getCenter(line),
      );
      await tester.pump();
      await touch.up();
      await tester.pump();

      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'Tapping child during snap halts sheet without firing child onTap, and fires onTap once settled',
    (WidgetTester tester) async {
      tester.view
        ..devicePixelRatio = 1.0
        ..physicalSize = const Size(400.0, 800.0);
      addTearDown(tester.view.reset);

      final DraggableScrollableController controller =
          DraggableScrollableController();
      addTearDown(controller.dispose);
      int childTaps = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DraggableScrollableSheet(
              controller: controller,
              initialChildSize: 0.5,
              minChildSize: 0.5,
              maxChildSize: 1.0,
              snap: true,
              snapSizes: const <double>[0.5, 1.0],
              builder:
                  (BuildContext context, ScrollController scrollController) {
                    return SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        children: <Widget>[
                          GestureDetector(
                            onTap: () {
                              childTaps++;
                            },
                            child: const SizedBox(
                              height: 100,
                              child: Text('Tap Target'),
                            ),
                          ),
                          for (int i = 0; i < 40; i++) Text('Item $i'),
                        ],
                      ),
                    );
                  },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.size, 0.5);

      // Drag up and release to trigger snap towards 1.0.
      final TestGesture drag = await tester.startGesture(
        tester.getCenter(find.text('Item 5')),
      );
      await drag.moveBy(const Offset(0.0, -60.0));
      await tester.pump();
      await drag.moveBy(const Offset(0.0, -60.0));
      await tester.pump();
      await drag.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32)); // In flight

      final double midSnapSize = controller.size;
      expect(midSnapSize, greaterThan(0.5));
      expect(midSnapSize, lessThan(1.0));

      // Touch child while sheet is snapping.
      final TestGesture touch = await tester.startGesture(
        tester.getCenter(find.text('Tap Target')),
      );
      await tester.pump();

      // Sheet animation is halted while held.
      await tester.pump(const Duration(milliseconds: 50));
      expect(controller.size, midSnapSize);

      // Lifting touch does not fire child onTap because pointer events were ignored during snap.
      await touch.up();
      await tester.pump();
      expect(childTaps, 0);
      expect(tester.takeException(), isNull);

      // Let sheet settle.
      await tester.pumpAndSettle();

      // Once settled, tapping child triggers onTap.
      await tester.tap(find.text('Tap Target'));
      await tester.pump();
      expect(childTaps, 1);
    },
  );

  testWidgets(
    'position.hold callback is called once when superseded by snap and drag',
    (WidgetTester tester) async {
      final DraggableScrollableController controller =
          DraggableScrollableController();
      addTearDown(controller.dispose);
      late ScrollController innerController;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DraggableScrollableSheet(
              controller: controller,
              snap: true,
              snapSizes: const <double>[0.5, 1.0],
              builder: (BuildContext context, ScrollController sc) {
                innerController = sc;
                return SingleChildScrollView(
                  controller: sc,
                  child: const SizedBox(height: 1000),
                );
              },
            ),
          ),
        ),
      );

      int holdCanceledCount = 0;
      innerController.position.hold(() {
        holdCanceledCount++;
      });
      expect(holdCanceledCount, 0);

      // Cancelled when superseded by snap (goBallistic):
      (innerController.position as ScrollPositionWithSingleContext).goBallistic(
        0.0,
      );
      expect(holdCanceledCount, 1);

      // Re-register hold callback:
      innerController.position.hold(() {
        holdCanceledCount++;
      });
      expect(holdCanceledCount, 1);

      // Cancelled when superseded by drag:
      innerController.position.drag(DragStartDetails(), () {});
      expect(holdCanceledCount, 2);
    },
  );

  testWidgets(
    'snapAnimationDuration settles within the specified duration without pumpAndSettle',
    (WidgetTester tester) async {
      const Duration snapDuration = Duration(milliseconds: 500);
      final DraggableScrollableController controller =
          DraggableScrollableController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DraggableScrollableSheet(
              controller: controller,
              snap: true,
              snapAnimationDuration: snapDuration,
              snapSizes: const <double>[0.5, 1.0],
              builder:
                  (BuildContext context, ScrollController scrollController) {
                    return SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        children: <Widget>[
                          for (int i = 0; i < 40; i++) Text('Item $i'),
                        ],
                      ),
                    );
                  },
            ),
          ),
        ),
      );

      expect(controller.size, 0.5);

      // Drag up past the midpoint and release to trigger snap towards 1.0.
      final TestGesture drag = await tester.startGesture(
        tester.getCenter(find.text('Item 0')),
      );
      await drag.moveBy(const Offset(0.0, -100.0));
      await tester.pump();
      await drag.moveBy(const Offset(0.0, -100.0));
      await tester.pump();
      await drag.up();
      await tester.pump();

      // Pump 16ms frames covering snapDuration (32 frames * 16ms = 512ms >= 500ms).
      for (int i = 0; i < 32; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      // Must be fully settled at 1.0 without pumpAndSettle().
      expect(controller.size, 1.0);
    },
  );
}

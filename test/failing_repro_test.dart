import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Issue #195744 failing test: a touch lifted while the sheet snaps should not throw assertion',
    (WidgetTester tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(400, 800);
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
      await drag.moveBy(const Offset(0, -60));
      await tester.pump();
      await drag.moveBy(const Offset(0, -60));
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

      // 3. Fails here: takeException() returns `_AssertionError: Failed assertion: '_hold == null'`
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
    },
  );
}

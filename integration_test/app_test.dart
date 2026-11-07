import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutte_issue/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Device Test: open sheet, snap, and touch during snap does not assert _hold == null',
    (WidgetTester tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Find the button to open the sheet and tap it
      final Finder openButton = find.text(
        'Open DraggableScrollableSheet Modal',
      );
      expect(openButton, findsOneWidget);
      await tester.tap(openButton);
      await tester.pumpAndSettle();

      // Find an item inside the sheet
      final Finder line3 = find.text('Line 3');
      expect(line3, findsOneWidget);

      // 1. Drag the sheet so it stops between snap sizes, then release so it starts snapping
      final TestGesture drag = await tester.startGesture(
        tester.getCenter(line3),
      );
      await drag.moveBy(const Offset(0.0, -80.0));
      await tester.pump();
      await drag.moveBy(const Offset(0.0, -80.0));
      await tester.pump();
      await drag.up();
      await tester.pump();
      // Allow the snap animation to start
      await tester.pump(const Duration(milliseconds: 20));

      // 2. While snapping, touch the sheet and release without dragging (competing tap)
      final TestGesture touch = await tester.startGesture(
        tester.getCenter(line3),
      );
      await tester.pump();
      await touch.up();
      await tester.pump();

      // 3. Verify no assertion was caught
      expect(tester.takeException(), isNull);

      await tester.pumpAndSettle();
    },
  );
}

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';

Widget page(String title) => CupertinoPageScaffold(
  navigationBar: CupertinoNavigationBar(
    backgroundColor: CupertinoColors.transparent,
    automaticBackgroundVisibility: false,
    enableBackgroundFilterBlur: false,
    middle: Text(title),
  ),
  child: const SizedBox.expand(),
);

void main() {
  testWidgets(
    'enableBackgroundFilterBlur: false is respected during the transition',
    (WidgetTester tester) async {
      await tester.pumpWidget(CupertinoApp(home: page('A')));
      List<bool> blurs() => tester
          .widgetList<BackdropFilter>(find.byType(BackdropFilter))
          .map((BackdropFilter f) => f.enabled)
          .toList();

      expect(blurs(), everyElement(isFalse)); // passes before transition: [false]

      tester.state<NavigatorState>(find.byType(Navigator)).push(
        CupertinoPageRoute<void>(builder: (BuildContext context) => page('B')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100)); // mid-transition

      // FAILS: Returns [false, true] (or [true, false]) during transition because hero flight enables blur!
      expect(blurs(), everyElement(isFalse));
    },
  );
}
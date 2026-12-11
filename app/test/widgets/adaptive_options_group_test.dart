import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/views/toolbar/view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('advanced options wrap inside a side dock and preserve actions', (
    tester,
  ) async {
    var presses = 0;
    Future<void> show(EditorDockPosition position, double width) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: width,
                child: OptionsToolbarDock(
                  position: position,
                  child: AdaptiveOptionsGroup(
                    children: [
                      for (var i = 0; i < 6; i++)
                        SizedBox(
                          width: 60,
                          height: 44,
                          child: TextButton(
                            key: ValueKey(i),
                            onPressed: () => presses++,
                            child: Text('$i'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show(EditorDockPosition.left, 140);
    final first = tester.getRect(find.byKey(const ValueKey(0)));
    final last = tester.getRect(find.byKey(const ValueKey(5)));
    expect(last.top, greaterThan(first.top));
    expect(last.right, lessThanOrEqualTo(140));
    await tester.tap(find.byKey(const ValueKey(5)));
    expect(presses, 1);

    await show(EditorDockPosition.bottomRight, 210);
    expect(
      tester.getRect(find.byKey(const ValueKey(3))).top,
      greaterThan(tester.getRect(find.byKey(const ValueKey(0))).top),
    );
    expect(tester.takeException(), isNull);

    await show(EditorDockPosition.top, 400);
    expect(
      tester.getRect(find.byKey(const ValueKey(5))).top,
      tester.getRect(find.byKey(const ValueKey(0))).top,
    );
    expect(tester.takeException(), isNull);
  });
}

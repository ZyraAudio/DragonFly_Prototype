import 'package:butterfly/widgets/dragonfly_tool_icon.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'common tools get original glyphs and alternate pens keep their icons',
    () {
      expect(DragonFlyGlyph.forTool(PenTool()), DragonFlyGlyph.pen);
      expect(
        DragonFlyGlyph.forTool(PenTool(displayIcon: 'highlighterCircle')),
        DragonFlyGlyph.highlighter,
      );
      expect(DragonFlyGlyph.forTool(PenTool(displayIcon: 'pencil')), isNull);
      expect(DragonFlyGlyph.forTool(UndoTool()), DragonFlyGlyph.undo);
      expect(DragonFlyGlyph.forTool(HandTool()), DragonFlyGlyph.pan);
    },
  );
  testWidgets('all glyphs paint in both selection states', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Wrap(
            children: [
              for (final glyph in DragonFlyGlyph.values)
                for (final selected in [false, true])
                  DragonFlyIcon(
                    glyph,
                    size: selected ? 24 : 16,
                    selected: selected,
                  ),
            ],
          ),
        ),
      ),
    );
    expect(
      find.byType(DragonFlyIcon),
      findsNWidgets(DragonFlyGlyph.values.length * 2),
    );
    expect(tester.takeException(), isNull);
  });
}

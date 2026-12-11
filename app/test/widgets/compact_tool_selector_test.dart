import 'package:butterfly/widgets/compact_tool_selector.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('compact selector uses existing tools and supports edit', (
    tester,
  ) async {
    var selected = 0;
    var edits = 0;
    const tools = [
      PenTool(name: 'Test pen'),
      EraserTool(name: 'Test eraser'),
      UndoTool(name: 'Test undo'),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: StatefulBuilder(
              builder: (context, setState) => SizedBox(
                width: 64,
                child: CompactToolSelector(
                  tools: tools,
                  selectedIndex: selected,
                  iconBuilder: (tool, selected) => Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    size: 20,
                  ),
                  onToolSelected: (index) => setState(() => selected = index),
                  onEditSelected: () => edits++,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Choose tool: Test pen'));
    await tester.pumpAndSettle();
    expect(find.text('Test undo'), findsOneWidget);
    await tester.tap(find.text('Test eraser'));
    await tester.pumpAndSettle();
    expect(selected, 1);
    await tester.tap(find.byTooltip('Choose tool: Test eraser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit selected tool'));
    await tester.pumpAndSettle();
    expect(edits, 1);
    expect(selected, 1);
    expect(tester.takeException(), isNull);
  });
}

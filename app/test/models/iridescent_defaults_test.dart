import 'package:butterfly/models/defaults.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('new canvas includes the reflection toolkit in order', () {
    final tools = DocumentDefaults.createTools();
    expect(tools.map((tool) => tool.name), [
      'Pen',
      'Text',
      'Highlighter',
      'Eraser',
      'Connect',
      'Select',
      'Pan',
      'Undo',
      'Redo',
    ]);
    expect(tools.map((tool) => tool.id).toSet().length, tools.length);
    expect(tools[1], isA<LabelTool>());
    expect((tools[2] as PenTool).property.strokeWidth, 22);
    expect((tools[2] as PenTool).property.paint.previewColor.a, 0x66);
    expect((tools[4] as ShapeTool).property.shape, isA<LineShape>());
  });

  test('dark canvas defaults preserve visibility and highlighter color', () {
    final tools = DocumentDefaults.createTools(SRGBColor.black);
    expect((tools[0] as PenTool).property.paint.previewColor, SRGBColor.white);
    expect((tools[1] as LabelTool).foreground, SRGBColor.white);
    expect(
      (tools[2] as PenTool).property.paint.previewColor,
      const SRGBColor(0x66E3C54A),
    );
  });
}

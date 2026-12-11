import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter/material.dart';

enum DragonFlyGlyph {
  pen,
  highlighter,
  text,
  markdown,
  eraser,
  pathEraser,
  connector,
  rectangle,
  circle,
  triangle,
  lasso,
  selection,
  pan,
  undo,
  redo,
  add,
  dock;

  static DragonFlyGlyph? forTool(Tool tool) => switch (tool) {
    PenTool(displayIcon: 'highlighterCircle') => highlighter,
    PenTool(displayIcon: '') || PenTool(displayIcon: 'pen') => pen,
    LabelTool(mode: LabelMode.markdown) => markdown,
    LabelTool() => text,
    EraserTool(mode: EraserMode.path) => pathEraser,
    EraserTool() => eraser,
    ShapeTool(property: ShapeProperty(shape: LineShape())) => connector,
    ShapeTool(property: ShapeProperty(shape: RectangleShape())) => rectangle,
    ShapeTool(property: ShapeProperty(shape: CircleShape())) => circle,
    ShapeTool(property: ShapeProperty(shape: TriangleShape())) => triangle,
    SelectTool(mode: SelectMode.lasso) => lasso,
    SelectTool() => selection,
    HandTool() => pan,
    UndoTool() => undo,
    RedoTool() => redo,
    _ => null,
  };
}

class DragonFlyIcon extends StatelessWidget {
  final DragonFlyGlyph glyph;
  final double? size;
  final Color? color;
  final bool selected;
  const DragonFlyIcon(
    this.glyph, {
    super.key,
    this.size,
    this.color,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(size ?? theme.size ?? 24),
      painter: _GlyphPainter(
        glyph,
        color ?? theme.color ?? Colors.black,
        selected,
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  final DragonFlyGlyph glyph;
  final Color color;
  final bool selected;
  const _GlyphPainter(this.glyph, this.color, this.selected);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = selected ? 2.2 : 1.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void line(double x, double y, double a, double b) =>
        canvas.drawLine(Offset(x, y), Offset(a, b), paint);
    void path(Path p) => canvas.drawPath(p, paint);
    void dot(double x, double y) => canvas.drawCircle(Offset(x, y), 1.7, paint);
    switch (glyph) {
      case DragonFlyGlyph.pen:
        path(
          Path()
            ..moveTo(4, 20)
            ..lineTo(6, 13)
            ..lineTo(17, 2)
            ..lineTo(22, 7)
            ..lineTo(11, 18)
            ..close(),
        );
        line(6, 13, 11, 18);
        line(14, 5, 19, 10);
        line(4, 20, 2, 22);
      case DragonFlyGlyph.highlighter:
        path(
          Path()
            ..moveTo(4, 15)
            ..lineTo(15, 4)
            ..lineTo(20, 4)
            ..lineTo(22, 9)
            ..lineTo(11, 20)
            ..lineTo(7, 20)
            ..close(),
        );
        line(6, 13, 13, 18);
        line(3, 22, 12, 22);
      case DragonFlyGlyph.text:
      case DragonFlyGlyph.markdown:
        line(3, 5, 21, 5);
        line(3, 5, 3, 8);
        line(21, 5, 21, 8);
        line(12, 5, 12, 19);
        line(8, 19, 16, 19);
        if (glyph == DragonFlyGlyph.markdown) {
          path(
            Path()
              ..moveTo(18, 13)
              ..lineTo(18, 21)
              ..lineTo(15, 18),
          );
          line(18, 21, 21, 18);
        }
      case DragonFlyGlyph.eraser:
      case DragonFlyGlyph.pathEraser:
        path(
          Path()
            ..moveTo(3, 14)
            ..lineTo(13, 4)
            ..lineTo(16, 4)
            ..lineTo(21, 9)
            ..lineTo(21, 12)
            ..lineTo(12, 21)
            ..lineTo(9, 21)
            ..close(),
        );
        line(8, 9, 16, 17);
        if (glyph == DragonFlyGlyph.eraser) {
          line(12, 21, 22, 21);
        } else {
          for (final x in [15.0, 18.0, 21.0]) {
            line(x, 22, x + 0.3, 22);
          }
        }
      case DragonFlyGlyph.connector:
        line(5, 19, 19, 5);
        dot(4, 20);
        dot(20, 4);
      case DragonFlyGlyph.rectangle:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(3, 5, 21, 19),
            const Radius.circular(1.5),
          ),
          paint,
        );
      case DragonFlyGlyph.circle:
        canvas.drawCircle(const Offset(12, 12), 9, paint);
      case DragonFlyGlyph.triangle:
        path(
          Path()
            ..moveTo(12, 3)
            ..lineTo(21, 20)
            ..lineTo(3, 20)
            ..close(),
        );
      case DragonFlyGlyph.lasso:
        path(
          Path()
            ..moveTo(9, 18)
            ..cubicTo(-1, 16, 2, 3, 13, 3)
            ..cubicTo(24, 3, 24, 17, 13, 18)
            ..cubicTo(7, 19, 5, 21, 9, 22)
            ..lineTo(12, 20),
        );
      case DragonFlyGlyph.selection:
        for (var i = 0; i < 4; i++) {
          canvas.save();
          canvas.translate(12, 12);
          canvas.rotate(i * 1.5707963267948966);
          path(
            Path()
              ..moveTo(-8, -3)
              ..lineTo(-8, -8)
              ..lineTo(-3, -8),
          );
          canvas.restore();
        }
      case DragonFlyGlyph.pan:
        for (var i = 0; i < 4; i++) {
          canvas.save();
          canvas.translate(12, 12);
          canvas.rotate(i * 1.5707963267948966);
          line(0, -3, 0, -10);
          path(
            Path()
              ..moveTo(-3, -7)
              ..lineTo(0, -10)
              ..lineTo(3, -7),
          );
          canvas.restore();
        }
      case DragonFlyGlyph.undo:
      case DragonFlyGlyph.redo:
        if (glyph == DragonFlyGlyph.redo) {
          canvas.translate(24, 0);
          canvas.scale(-1, 1);
        }
        path(
          Path()
            ..moveTo(3, 10)
            ..lineTo(9, 4)
            ..moveTo(3, 10)
            ..lineTo(9, 16),
        );
        path(
          Path()
            ..moveTo(3, 10)
            ..lineTo(14, 10)
            ..cubicTo(23, 10, 23, 20, 14, 20)
            ..lineTo(10, 20),
        );
      case DragonFlyGlyph.add:
        line(12, 3, 12, 21);
        line(3, 12, 21, 12);
        path(
          Path()
            ..moveTo(7, 5)
            ..lineTo(5, 7)
            ..moveTo(17, 19)
            ..lineTo(19, 17),
        );
      case DragonFlyGlyph.dock:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(3, 3, 21, 21),
            const Radius.circular(2),
          ),
          paint,
        );
        for (var i = 0; i < 4; i++) {
          canvas.save();
          canvas.translate(12, 12);
          canvas.rotate(i * 1.5707963267948966);
          path(
            Path()
              ..moveTo(-2, -4)
              ..lineTo(0, -6)
              ..lineTo(2, -4),
          );
          canvas.restore();
        }
        dot(12, 12);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) =>
      glyph != oldDelegate.glyph ||
      color != oldDelegate.color ||
      selected != oldDelegate.selected;
}

import 'dart:math' as math;

import 'package:butterfly/cubits/settings.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Positions independent groups without laying a hit-testable sheet over the canvas.
class EditorDockLayout extends StatelessWidget {
  final Map<EditorDockPosition, List<Widget>> groups;

  const EditorDockLayout({super.key, required this.groups});

  @override
  Widget build(BuildContext context) => CustomMultiChildLayout(
    delegate: _EditorDockDelegate(groups.keys.toSet()),
    children: [
      for (final entry in groups.entries)
        LayoutId(
          id: entry.key,
          child: entry.value.length == 1
              ? entry.value.single
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: switch (entry.key.column) {
                    0 => CrossAxisAlignment.start,
                    2 => CrossAxisAlignment.end,
                    _ => CrossAxisAlignment.center,
                  },
                  spacing: 4,
                  children: [
                    for (final child in entry.value) Flexible(child: child),
                  ],
                ),
        ),
    ],
  );
}

class _EditorDockDelegate extends MultiChildLayoutDelegate {
  final Set<EditorDockPosition> positions;

  _EditorDockDelegate(this.positions);

  @override
  void performLayout(Size size) {
    final top = positions.where((p) => p.row == 0).toList();
    final middle = positions.where((p) => p.row == 1).toList();
    final bottom = positions.where((p) => p.row == 2).toList();

    double layoutRow(
      List<EditorDockPosition> row,
      double maxHeight,
      double startY, {
      bool fromBottom = false,
      bool centerY = false,
    }) {
      if (row.isEmpty) return 0;
      final hasCenter = row.any((p) => p.column == 1);
      var tallest = 0.0;
      for (final position in row) {
        final width = row.length == 1
            ? size.width
            : hasCenter
            ? size.width / 3
            : size.width / 2;
        final child = layoutChild(
          position,
          BoxConstraints(
            maxWidth: math.max(0, width - (row.length > 1 ? 4 : 0)),
            maxHeight: math.max(0, maxHeight),
          ),
        );
        tallest = math.max(tallest, child.height);
        final x = switch (position.column) {
          0 => 0.0,
          2 => size.width - child.width,
          _ => (size.width - child.width) / 2,
        };
        final y = fromBottom
            ? startY - child.height
            : centerY
            ? startY + (maxHeight - child.height) / 2
            : startY;
        positionChild(position, Offset(x, y));
      }
      return tallest;
    }

    final edgeLimit = size.height * (middle.isNotEmpty ? 0.38 : 0.5);
    final topHeight = layoutRow(top, edgeLimit, 0);
    final bottomHeight = layoutRow(
      bottom,
      edgeLimit,
      size.height,
      fromBottom: true,
    );
    final middleStart = topHeight + (topHeight > 0 ? 4 : 0);
    final middleEnd = size.height - bottomHeight - (bottomHeight > 0 ? 4 : 0);
    layoutRow(
      middle,
      math.max(0, middleEnd - middleStart),
      middleStart,
      centerY: true,
    );
  }

  @override
  bool shouldRelayout(_EditorDockDelegate oldDelegate) =>
      !setEquals(positions, oldDelegate.positions);
}

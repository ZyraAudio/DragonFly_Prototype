import 'package:butterfly/visualizer/tool.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// A small, scrollable selector for the tools already configured on a note.
/// The full reorderable toolbar remains available in the workspace menu.
class CompactToolSelector extends StatelessWidget {
  final List<Tool> tools;
  final int? selectedIndex;
  final Widget Function(Tool tool, bool selected) iconBuilder;
  final ValueChanged<int> onToolSelected;
  final VoidCallback onEditSelected;

  const CompactToolSelector({
    super.key,
    required this.tools,
    required this.selectedIndex,
    required this.iconBuilder,
    required this.onToolSelected,
    required this.onEditSelected,
  });

  @override
  Widget build(BuildContext context) {
    final index = selectedIndex;
    final selected = index != null && index >= 0 && index < tools.length
        ? tools[index]
        : null;
    String title(Tool tool) {
      final name = tool.name.trim();
      return name.isEmpty ? tool.getLocalizedName(context) : name;
    }

    return PopupMenuButton<int>(
      tooltip: selected == null
          ? 'Choose tool'
          : 'Choose tool: ${title(selected)}',
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(
        minWidth: 180,
        maxWidth: 300,
        maxHeight: 440,
      ),
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selected == null)
            const PhosphorIcon(PhosphorIconsLight.dotsThree)
          else
            iconBuilder(selected, true),
          const PhosphorIcon(PhosphorIconsLight.caretDown, size: 12),
        ],
      ),
      itemBuilder: (context) => [
        for (final (i, tool) in tools.indexed)
          PopupMenuItem<int>(
            value: i,
            child: Row(
              children: [
                iconBuilder(tool, i == index),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(title(tool), overflow: TextOverflow.ellipsis),
                ),
                if (i == index)
                  const PhosphorIcon(PhosphorIconsLight.check, size: 16),
              ],
            ),
          ),
        if (selected != null) ...[
          const PopupMenuDivider(),
          const PopupMenuItem<int>(
            value: -1,
            child: Text('Edit selected tool'),
          ),
        ],
      ],
      onSelected: (value) {
        if (value == -1) {
          onEditSelected();
        } else {
          onToolSelected(value);
        }
      },
    );
  }
}

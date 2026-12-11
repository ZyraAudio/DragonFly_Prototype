import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/widgets/editor_layout_menu.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract interface class SideDockableOptions {}

class OptionsToolbarDock extends InheritedWidget {
  final EditorDockPosition position;
  const OptionsToolbarDock({
    super.key,
    required this.position,
    required super.child,
  });

  static EditorDockPosition? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<OptionsToolbarDock>()
      ?.position;

  @override
  bool updateShouldNotify(OptionsToolbarDock oldWidget) =>
      position != oldWidget.position;
}

/// Uses the existing horizontal arrangement on the top and bottom, and
/// wraps related controls when the options toolbar occupies a side or corner.
class AdaptiveOptionsGroup extends StatelessWidget {
  final List<Widget> children;
  final MainAxisSize mainAxisSize;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final TextDirection? textDirection;

  const AdaptiveOptionsGroup({
    super.key,
    required this.children,
    this.mainAxisSize = MainAxisSize.min,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.textDirection,
  });

  static bool isCompact(BuildContext context) {
    final dock = OptionsToolbarDock.of(context);
    return dock != null && (dock.isCorner || dock.toolbarAxis == Axis.vertical);
  }

  @override
  Widget build(BuildContext context) {
    if (!isCompact(context)) {
      return Row(
        mainAxisSize: mainAxisSize,
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        textDirection: textDirection,
        children: children,
      );
    }
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      textDirection: textDirection,
      children: children.where((child) {
        return child is! SizedBox ||
            child.child != null ||
            child.height != null;
      }).toList(),
    );
  }
}

const kToolbarSmall = Size.fromHeight(48.0);
const kToolbarLarge = Size.fromHeight(75.0);

class ToolbarView extends StatefulWidget {
  final bool edgeAttached;
  final EditorDockPosition? dock;

  const ToolbarView({super.key, this.edgeAttached = false, this.dock});

  @override
  State<ToolbarView> createState() => _ToolbarViewState();
}

class _ToolbarViewState extends State<ToolbarView> {
  final GlobalKey _animatedKey = .new();

  @override
  Widget build(BuildContext context) {
    return Align(
      widthFactor: widget.dock == null ? null : 1,
      heightFactor: widget.dock == null ? null : 1,
      child: BlocBuilder<ToolCubit, ToolRuntimeState>(
        buildWhen: (previous, current) =>
            previous.temporaryToolbar != current.temporaryToolbar ||
            previous.toolbar != current.toolbar,
        builder: (context, toolState) {
          final toolbar = toolState.temporaryToolbar ?? toolState.toolbar;
          final dock = widget.dock;
          final margin = widget.edgeAttached
              ? toolbar == null
                    ? EdgeInsets.zero
                    : const EdgeInsets.all(8)
              : null;
          if (toolbar != null &&
              dock != null &&
              (dock.isCorner || dock.toolbarAxis == Axis.vertical)) {
            return Card(
              margin: margin,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final adaptable = toolbar is SideDockableOptions;
                  final width = dock.isCorner ? 250.0 : 184.0;
                  return SizedBox(
                    width: width,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const EditorLayoutMenu(
                          panel: EditorLayoutPanel.options,
                        ),
                        Flexible(
                          child: adaptable
                              ? OptionsToolbarDock(
                                  position: dock,
                                  child: toolbar,
                                )
                              : SizedBox(
                                  height: toolbar.preferredSize.height,
                                  child: toolbar,
                                ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          }
          return Card(
            margin: margin,
            child: AnimatedContainer(
              height: toolbar?.preferredSize.height ?? 0,
              key: _animatedKey,
              curve: Curves.fastOutSlowIn,
              duration: const Duration(milliseconds: 200),
              child: AnimatedSize(
                duration: const Duration(milliseconds: 100),
                curve: Curves.fastOutSlowIn,
                child: toolbar == null
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const EditorLayoutMenu(
                            panel: EditorLayoutPanel.options,
                          ),
                          Flexible(child: toolbar),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}

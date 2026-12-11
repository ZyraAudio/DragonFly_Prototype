import 'dart:math' as math;

import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/dialogs/import/add.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:butterfly/services/import.dart';
import 'package:butterfly/visualizer/tool.dart';
import 'package:butterfly/widgets/option_button.dart';
import 'package:butterfly/widgets/editor_layout_menu.dart';
import 'package:butterfly/widgets/dragonfly_tool_icon.dart';
import 'package:butterfly/widgets/compact_tool_selector.dart';
import 'package:butterfly/views/navigator/view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:reorderable_grid/reorderable_grid.dart';

import '../cubits/settings.dart';
import 'app_bar.dart';

class EditToolbar extends StatefulWidget {
  final bool isMobile;
  final bool? centered;
  final Axis direction;
  final bool edgeAttached;
  final bool forceDockDirection;

  const EditToolbar({
    super.key,
    required this.isMobile,
    this.centered,
    this.direction = .horizontal,
    this.edgeAttached = false,
    this.forceDockDirection = false,
  });

  @override
  State<EditToolbar> createState() => _EditToolbarState();
}

enum _MouseState { normal, multi }

class _EditToolbarState extends State<EditToolbar> {
  final ScrollController _scrollController = .new();

  _MouseState _mouseState = _MouseState.normal;

  @override
  void initState() {
    super.initState();

    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    HardwareKeyboard.instance.removeHandler(_handleKey);
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    if (HardwareKeyboard.instance.isControlPressed) {
      _mouseState = _MouseState.multi;
    } else {
      _mouseState = _MouseState.normal;
    }
    return false;
  }

  Axis get direction => widget.isMobile && !widget.forceDockDirection
      ? Axis.horizontal
      : widget.direction;

  @override
  Widget build(BuildContext context) {
    final toolbar = Directionality(
      textDirection: .ltr,
      child: BlocBuilder<SettingsCubit, ButterflySettings>(
        buildWhen: (previous, current) =>
            previous.inputConfiguration != current.inputConfiguration ||
            previous.toolbarSize != current.toolbarSize ||
            previous.toolbarRows != current.toolbarRows ||
            previous.toolbarPosition != current.toolbarPosition ||
            previous.compactToolSelector != current.compactToolSelector ||
            previous.editorDockOverride(EditorLayoutPanel.tools) !=
                current.editorDockOverride(EditorLayoutPanel.tools),
        builder: (context, settings) {
          final shortcuts = settings.inputConfiguration.getShortcuts();
          final size = settings.toolbarSize.size;
          return BlocBuilder<DocumentBloc, DocumentState>(
            builder: (context, state) {
              if (state is! DocumentLoadSuccess) return Container();
              final tools = state.info.tools;

              return BlocBuilder<ToolCubit, ToolRuntimeState>(
                buildWhen: (previous, current) =>
                    previous.index != current.index ||
                    previous.handler != current.handler ||
                    previous.toggleableHandlers != current.toggleableHandlers ||
                    previous.temporaryHandler != current.temporaryHandler ||
                    previous.selection != current.selection,
                builder: (context, toolState) =>
                    BlocBuilder<DocumentSaveCubit, DocumentSaveState>(
                      buildWhen: (previous, current) =>
                          previous.embedding != current.embedding ||
                          previous.fullScreen != current.fullScreen,
                      builder: (context, saveState) {
                        return Card(
                          margin: widget.edgeAttached ? EdgeInsets.zero : null,
                          elevation: widget.edgeAttached ? 6 : 10,
                          child: _buildBody(
                            state,
                            toolState,
                            saveState,
                            settings,
                            tools,
                            shortcuts,
                            size,
                          ),
                        );
                      },
                    ),
              );
            },
          );
        },
      ),
    );
    return widget.edgeAttached
        ? MenuTheme(data: floatingEditorMenuTheme(context), child: toolbar)
        : toolbar;
  }

  Widget _buildIcon(PhosphorIconData data, double size, [Color? color]) =>
      PhosphorIcon(data, size: size * (6 / 16), color: color);
  Widget _buildToolIcon(
    Tool tool,
    PhosphorIconData? override,
    double size, {
    bool selected = false,
    Color? color,
  }) {
    final glyph = override == null ? DragonFlyGlyph.forTool(tool) : null;
    return glyph == null
        ? _buildIcon(override ?? tool.icon(filled: selected), size, color)
        : DragonFlyIcon(
            glyph,
            size: size * (6 / 16),
            color: color,
            selected: selected,
          );
  }

  void _openAddTool(
    BuildContext context,
    DocumentBloc bloc,
    EditorController cubit,
  ) {
    final importService = context.read<ImportService>();
    showGeneralDialog(
      context: context,
      pageBuilder: (ctx, _, _) => MultiBlocProvider(
        providers: [BlocProvider.value(value: bloc)],
        child: MultiRepositoryProvider(
          providers: [
            RepositoryProvider.value(value: cubit),
            RepositoryProvider.value(value: importService),
          ],
          child: const AddDialog(),
        ),
      ),
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        // Animate the dialog from bottom to center
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: .zero,
          ).chain(CurveTween(curve: Curves.easeOutQuart)).animate(animation),
          child: child,
        );
      },
    );
  }

  bool get _canShowLayerSidebar {
    final viewport = MediaQuery.sizeOf(context);
    return viewport.width >= LeapBreakpoints.expanded && viewport.height >= 440;
  }

  void _toggleLayers(
    BuildContext context,
    DocumentBloc bloc,
    EditorController cubit,
    bool open,
  ) {
    if (_canShowLayerSidebar) {
      cubit.viewCubit.setNavigator(enabled: !open, page: NavigatorPage.layers);
      return;
    }
    cubit.viewCubit.setNavigator(page: NavigatorPage.layers);
    showDialog<void>(
      context: context,
      builder: (context) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: bloc),
          BlocProvider.value(value: cubit.transformCubit),
          if (cubit.editorSessionCubit != null)
            BlocProvider.value(value: cubit.editorSessionCubit!),
          BlocProvider.value(value: cubit.rendererCubit),
          BlocProvider.value(value: cubit.toolCubit),
          BlocProvider.value(value: cubit.inputCubit),
          BlocProvider.value(value: cubit.saveCubit),
          BlocProvider.value(value: cubit.viewCubit),
        ],
        child: RepositoryProvider.value(
          value: cubit,
          child: const DocumentNavigator(asDialog: true),
        ),
      ),
    );
  }

  Widget _buildCompactSelector(
    DocumentBloc bloc,
    EditorController cubit,
    List<Tool> tools,
    ToolRuntimeState runtime,
    double size,
  ) {
    return CompactToolSelector(
      tools: tools,
      selectedIndex: runtime.index,
      iconBuilder: (tool, selected) =>
          _buildToolIcon(tool, null, size, selected: selected),
      onToolSelected: (index) {
        if (!mounted || index < 0 || index >= tools.length) return;
        final latest = bloc.state;
        if (latest is! DocumentLoadSuccess) return;
        final tool = tools[index];
        final currentTools = latest.info.tools;
        final currentIndex = tool.id == null
            ? currentTools.indexOf(tool)
            : currentTools.indexWhere((candidate) => candidate.id == tool.id);
        if (currentIndex < 0) return;
        cubit.toolCubit.resetSelection();
        cubit.toolCubit.changeTool(
          cubit,
          bloc,
          index: currentIndex,
          context: context,
        );
      },
      onEditSelected: () {
        if (!mounted) return;
        final current = cubit.toolCubit.state.index;
        final latest = bloc.state;
        if (latest is! DocumentLoadSuccess ||
            current == null ||
            current < 0 ||
            current >= latest.info.tools.length) {
          return;
        }
        cubit.toolCubit.changeSelection(latest.info.tools[current], true);
      },
    );
  }

  Widget _buildBody(
    DocumentLoadSuccess state,
    ToolRuntimeState currentIndex,
    DocumentSaveState saveState,
    ButterflySettings settings,
    List<Tool> tools,
    Set<InputMapping> shortcuts,
    double size,
  ) {
    final corner =
        widget.forceDockDirection &&
        settings
            .editorDockPosition(
              EditorLayoutPanel.tools,
              isMobile: widget.isMobile,
            )
            .isCorner;
    final rows = settings.compactToolSelector
        ? 1
        : corner
        ? math.max(1, math.sqrt(tools.length + 1).ceil())
        : settings.toolbarRows;
    final fullSize = (size + 4) * rows;
    final bloc = context.read<DocumentBloc>();
    final cubit = context.read<EditorController>();
    final isMobile = widget.isMobile;
    final temp = currentIndex.temporaryHandler;
    final tempData = temp?.data;
    var tooltip = tempData?.name.trim() ?? '';
    if (tooltip.isEmpty && tempData != null) {
      tooltip = tempData.getLocalizedName(context);
    }
    return SizedBox(
      height: direction == .horizontal ? fullSize : null,
      width: direction == .horizontal ? null : fullSize,
      child: Scrollbar(
        controller: _scrollController,
        child: CustomScrollView(
          controller: _scrollController,
          scrollDirection: direction,
          shrinkWrap: true,
          slivers: [
            SliverToBoxAdapter(
              child: Center(
                child: EditorLayoutMenu(
                  panel: EditorLayoutPanel.tools,
                  isMobile: isMobile,
                ),
              ),
            ),
            if (saveState.embedding?.editable ?? true) ...[
              if (temp != null && tempData != null) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Center(
                      child: SizedBox.square(
                        dimension: size,
                        child: OptionButton(
                          tooltip: tooltip,
                          selected: true,
                          highlighted:
                              currentIndex.selection?.selected.contains(
                                tempData,
                              ) ??
                              false,
                          icon: _buildToolIcon(tempData, null, size),
                          selectedIcon: _buildToolIcon(
                            tempData,
                            null,
                            size,
                            selected: true,
                          ),
                          onLongPressed: () =>
                              cubit.toolCubit.changeSelection(tempData),
                          onPressed: () {
                            if (_mouseState == _MouseState.multi) {
                              cubit.toolCubit.insertSelection(tempData, true);
                            } else {
                              cubit.toolCubit.changeSelection(tempData, true);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: VerticalDivider()),
              ],
              if (settings.compactToolSelector)
                SliverToBoxAdapter(
                  child: Flex(
                    direction: direction,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildCompactSelector(
                        bloc,
                        cubit,
                        tools,
                        currentIndex,
                        size,
                      ),
                      for (final (i, tool) in tools.indexed)
                        if (tool is UndoTool || tool is RedoTool)
                          IconButton(
                            tooltip: tool.getLocalizedName(context),
                            icon: _buildToolIcon(tool, null, size),
                            onPressed: () => cubit.toolCubit.changeTool(
                              cubit,
                              bloc,
                              index: i,
                              context: context,
                            ),
                          ),
                      IconButton(
                        tooltip: AppLocalizations.of(context).add,
                        icon: const DragonFlyIcon(DragonFlyGlyph.add, size: 22),
                        onPressed: () => _openAddTool(context, bloc, cubit),
                      ),
                    ],
                  ),
                )
              else
                SliverReorderableGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: rows,
                    childAspectRatio: 1,
                  ),
                  //itemDragEnable: (index) => index != tools.length,
                  itemCount: tools.length + 1,
                  proxyDecorator: (child, index, animation) {
                    return Material(color: Colors.transparent, child: child);
                  },
                  itemBuilder: (context, i) {
                    if (tools.length <= i) {
                      final add = Padding(
                        key: ObjectKey('add-button'),
                        padding: direction == .horizontal
                            ? const EdgeInsets.only(
                                right: 4,
                                left: 8,
                                top: 8,
                                bottom: 8,
                              )
                            : const EdgeInsets.only(
                                right: 8,
                                left: 8,
                                top: 8,
                                bottom: 4,
                              ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AspectRatio(
                              aspectRatio: 1,
                              child: FloatingActionButton.small(
                                tooltip: AppLocalizations.of(context).add,
                                heroTag: null,
                                onPressed: () =>
                                    _openAddTool(context, bloc, cubit),
                                child: DragonFlyIcon(
                                  DragonFlyGlyph.add,
                                  size: size * 3 / 7,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                      return add;
                    }
                    final selected = i == currentIndex.index;
                    final tool = tools[i];
                    final highlighted =
                        currentIndex.selection?.selected.any(
                          (element) =>
                              (element is Tool && element.id == tool.id),
                        ) ??
                        false;
                    return ReorderableGridDelayedDragStartListener(
                      index: i,
                      key: ObjectKey(tool.id),
                      enabled: selected || highlighted,
                      child: Builder(
                        builder: (context) {
                          return cubit.toolCubit.useHandler(
                            bloc,
                            i,
                            (handler) {
                              String tooltip = tool.name.trim();
                              if (tooltip.isEmpty) {
                                tooltip = tool.getLocalizedName(context);
                              }
                              final status = handler.getStatus(bloc);
                              final theme = Theme.of(context);
                              final color = switch (status) {
                                .normal => null,
                                .disabled => theme.disabledColor,
                                .selected => theme.colorScheme.secondary,
                              };
                              var handlerIcon = handler.getIcon(bloc);
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4.0,
                                ),
                                child: OptionButton(
                                  tooltip: tooltip,
                                  onLongPressed: selected || highlighted
                                      ? null
                                      : () => context
                                            .read<ToolCubit>()
                                            .insertSelection(tool, true),
                                  onDoubleTap: highlighted || selected
                                      ? () => context
                                            .read<ToolCubit>()
                                            .insertSelection(tool, true)
                                      : null,
                                  onSecondaryPressed: () => context
                                      .read<ToolCubit>()
                                      .changeSelection(tool),
                                  focussed: shortcuts.contains(InputMapping(i)),
                                  selected:
                                      selected ||
                                      currentIndex.toggleableHandlers
                                          .containsKey(i),
                                  showBottom: selected || tool.isAction(),
                                  highlighted: highlighted,
                                  bottomIcon: selected || tool.isAction()
                                      ? PhosphorIcon(
                                          tool.isAction()
                                              ? PhosphorIconsLight.playCircle
                                              : widget.forceDockDirection
                                              ? switch (settings
                                                    .editorDockPosition(
                                                      EditorLayoutPanel.tools,
                                                      isMobile: isMobile,
                                                    )) {
                                                  .left =>
                                                    PhosphorIconsLight
                                                        .caretRight,
                                                  .right =>
                                                    PhosphorIconsLight
                                                        .caretLeft,
                                                  .bottom ||
                                                  .bottomLeft ||
                                                  .bottomRight =>
                                                    PhosphorIconsLight.caretUp,
                                                  _ =>
                                                    PhosphorIconsLight
                                                        .caretDown,
                                                }
                                              : isMobile
                                              ? PhosphorIconsLight.caretUp
                                              : switch (settings
                                                    .toolbarPosition) {
                                                  .top || .inline =>
                                                    PhosphorIconsLight
                                                        .caretDown,
                                                  .bottom =>
                                                    PhosphorIconsLight.caretUp,
                                                  .left =>
                                                    PhosphorIconsLight
                                                        .caretRight,
                                                  .right =>
                                                    PhosphorIconsLight
                                                        .caretLeft,
                                                },
                                          textDirection: tool.isAction()
                                              ? .ltr
                                              : null,
                                        )
                                      : null,
                                  selectedIcon: _buildToolIcon(
                                    tool,
                                    handlerIcon,
                                    size,
                                    selected: true,
                                    color: color,
                                  ),
                                  icon: _buildToolIcon(
                                    tool,
                                    handlerIcon,
                                    size,
                                    color: color,
                                  ),
                                  onPressed: () {
                                    if (_mouseState == _MouseState.multi) {
                                      cubit.toolCubit.insertSelection(
                                        tool,
                                        true,
                                      );
                                    } else if (!selected || temp != null) {
                                      cubit.toolCubit.resetSelection();
                                      cubit.toolCubit.changeTool(
                                        cubit,
                                        bloc,
                                        index: i,
                                        context: context,
                                      );
                                    } else {
                                      cubit.toolCubit.changeSelection(
                                        tool,
                                        true,
                                      );
                                    }
                                  },
                                ),
                              );
                            },
                            editable:
                                cubit.saveCubit.state.embedding?.editable !=
                                false,
                          );
                        },
                      ),
                    );
                  },
                  onReorder: (oldIndex, newIndex) {
                    if (oldIndex == newIndex) {
                      context.read<ToolCubit>().insertSelection(
                        tools[newIndex],
                        true,
                      );
                      return;
                    }
                    final id = tools[oldIndex].id;
                    if (id == null) return;
                    final delete = newIndex >= tools.length;
                    if (delete) {
                      bloc.add(ToolsRemoved([id]));
                      return;
                    }
                    if (oldIndex < newIndex) {
                      newIndex++;
                    }
                    bloc.add(ToolReordered(id, newIndex));
                  },
                ),
              SliverToBoxAdapter(
                child: BlocBuilder<WindowCubit, WindowState>(
                  builder: (context, windowState) {
                    final children = [
                      BlocBuilder<EditorViewCubit, EditorViewState>(
                        buildWhen: (previous, current) =>
                            previous.navigatorEnabled !=
                                current.navigatorEnabled ||
                            previous.navigatorPage != current.navigatorPage,
                        builder: (context, viewState) {
                          final open =
                              _canShowLayerSidebar &&
                              viewState.navigatorEnabled &&
                              viewState.navigatorPage == NavigatorPage.layers;
                          return IconButton(
                            tooltip: AppLocalizations.of(context).layers,
                            isSelected: open,
                            icon: const PhosphorIcon(PhosphorIconsLight.stack),
                            selectedIcon: const PhosphorIcon(
                              PhosphorIconsFill.stack,
                            ),
                            onPressed: () =>
                                _toggleLayers(context, bloc, cubit, open),
                          );
                        },
                      ),
                      IconButton(
                        icon: const PhosphorIcon(PhosphorIconsLight.wrench),
                        tooltip: AppLocalizations.of(context).document,
                        selectedIcon: const PhosphorIcon(
                          PhosphorIconsFill.wrench,
                        ),
                        isSelected:
                            currentIndex.selection?.selected.any(
                              (element) => element is EditorController,
                            ) ??
                            false,
                        onPressed: () {
                          cubit.toolCubit.changeSelection(cubit);
                        },
                      ),
                      BlocBuilder<EditorViewCubit, EditorViewState>(
                        builder: (context, viewState) {
                          final locks = viewState.locks;
                          Widget buildButton(
                            bool selected,
                            PersistentLockState Function() update,
                            PhosphorIconData icon,
                            String title,
                          ) => CheckboxMenuButton(
                            value: selected,
                            trailingIcon: PhosphorIcon(icon),
                            onChanged: (value) => context
                                .read<EditorViewCubit>()
                                .updateLocks(locks: update()),
                            child: Text(title),
                          );
                          final menuButtonBuilder = defaultMenuButton(
                            icon: const PhosphorIcon(
                              PhosphorIconsLight.lockKey,
                            ),
                            tooltip: AppLocalizations.of(context).lock,
                          );

                          return MenuAnchor(
                            alignmentOffset: widget.edgeAttached
                                ? const Offset(0, 8)
                                : Offset.zero,
                            menuChildren: [
                              buildButton(
                                locks.lockCollection,
                                () => locks.copyWith(
                                  lockCollection: !locks.lockCollection,
                                ),
                                PhosphorIconsLight.folder,
                                AppLocalizations.of(context).collection,
                              ),
                              buildButton(
                                locks.lockLayer,
                                () =>
                                    locks.copyWith(lockLayer: !locks.lockLayer),
                                PhosphorIconsLight.folder,
                                AppLocalizations.of(context).layer,
                              ),
                              buildButton(
                                locks.lockZoom,
                                () => locks.copyWith(lockZoom: !locks.lockZoom),
                                PhosphorIconsLight.magnifyingGlassPlus,
                                AppLocalizations.of(context).zoom,
                              ),
                              buildButton(
                                locks.lockRotation,
                                () => locks.copyWith(
                                  lockRotation: !locks.lockRotation,
                                ),
                                PhosphorIconsLight.arrowClockwise,
                                AppLocalizations.of(context).rotation,
                              ),
                              buildButton(
                                locks.lockHorizontal,
                                () => locks.copyWith(
                                  lockHorizontal: !locks.lockHorizontal,
                                ),
                                PhosphorIconsLight.arrowsHorizontal,
                                AppLocalizations.of(context).horizontal,
                              ),
                              buildButton(
                                locks.lockVertical,
                                () => locks.copyWith(
                                  lockVertical: !locks.lockVertical,
                                ),
                                PhosphorIconsLight.arrowsVertical,
                                AppLocalizations.of(context).vertical,
                              ),
                            ],
                            style: const MenuStyle(
                              alignment: Alignment.bottomLeft,
                            ),
                            builder: (context, controller, child) {
                              final button = menuButtonBuilder(
                                context,
                                controller,
                                child,
                              );
                              if (!widget.edgeAttached) return button;
                              return SizedBox(
                                height: direction == .horizontal
                                    ? fullSize
                                    : null,
                                width: direction == .vertical ? fullSize : null,
                                child: Center(child: button),
                              );
                            },
                          );
                        },
                      ),
                      if (windowState.fullScreen || saveState.fullScreen)
                        MainPopupMenu(
                          viewportKey: GlobalKey(),
                          isLarge: !isMobile,
                          floating: widget.edgeAttached,
                        ),
                    ];
                    if (direction == .horizontal) {
                      return Row(textDirection: .ltr, children: children);
                    }
                    return Column(children: children);
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/widgets/dragonfly_tool_icon.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class EditorLayoutMenu extends StatelessWidget {
  final EditorLayoutPanel panel;
  final bool isMobile;
  final double? propertyWidth;
  final ValueChanged<double>? onPropertyWidthChanged;

  const EditorLayoutMenu({
    super.key,
    required this.panel,
    this.isMobile = false,
    this.propertyWidth,
    this.onPropertyWidthChanged,
  });

  String get tooltip => switch (panel) {
    .tools => 'Move or resize toolbar',
    .options => 'Move options bar',
    .zoom => 'Move or resize zoom controls',
    .properties => 'Move or resize properties',
    .navigator => 'Move navigator',
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return BlocBuilder<SettingsCubit, ButterflySettings>(
      builder: (context, settings) {
        final l10n = AppLocalizations.of(context);
        Widget choice(String title, bool selected, VoidCallback action) =>
            MenuItemButton(
              leadingIcon: SizedBox(
                width: 20,
                child: selected
                    ? const PhosphorIcon(PhosphorIconsLight.check, size: 18)
                    : null,
              ),
              onPressed: action,
              child: Text(title),
            );
        final positions = [
          for (final position in EditorDockPosition.values)
            choice(
              position.getLocalizedName(context),
              settings.editorDockPosition(panel, isMobile: isMobile) ==
                  position,
              () => cubit.changeEditorDock(panel, position),
            ),
          if (settings.editorDockOverride(panel) != null)
            MenuItemButton(
              onPressed: () => cubit.changeEditorDock(panel, null),
              child: const Text('Restore original placement'),
            ),
        ];
        return MenuAnchor(
          menuChildren: [
            ...positions,
            if (panel == .tools) ...[
              MenuItemButton(
                onPressed: cubit.applyDrawingWorkspace,
                child: const Text('Drawing workspace preset'),
              ),
              if (settings.usesEditorDocking || settings.compactToolSelector)
                MenuItemButton(
                  onPressed: cubit.restoreOriginalWorkspace,
                  child: const Text('Restore original workspace'),
                ),
              CheckboxMenuButton(
                value: settings.compactToolSelector,
                onChanged: (value) =>
                    cubit.changeCompactToolSelector(value ?? false),
                child: const Text('Compact tool selector'),
              ),
              SubmenuButton(
                menuChildren: [
                  for (final mode in ScreenModifierMode.values)
                    choice(
                      mode.getLocalizedName(context),
                      settings.screenModifierMode == mode,
                      () => cubit.changeScreenModifier(mode),
                    ),
                ],
                child: const Text('Hold-to-use modifier'),
              ),
              SubmenuButton(
                menuChildren: [
                  for (final value in ToolbarSize.values)
                    choice(
                      value.getLocalizedName(context),
                      settings.toolbarSize == value,
                      () => cubit.changeToolbarSize(value),
                    ),
                ],
                child: Text(l10n.toolbarSize),
              ),
              SubmenuButton(
                menuChildren: [
                  for (var rows = 1; rows <= 4; rows++)
                    choice(
                      '$rows',
                      settings.toolbarRows == rows,
                      () => cubit.changeToolbarRows(rows),
                    ),
                ],
                child: Text(l10n.toolbarRows),
              ),
            ],
            if (panel == .zoom)
              SubmenuButton(
                menuChildren: [
                  choice(
                    'Full controls',
                    settings.zoomPanelControls == .full,
                    () => cubit.changeZoomPanelControls(.full),
                  ),
                  choice(
                    'Compact controls',
                    settings.zoomPanelControls == .inputAndButtons,
                    () => cubit.changeZoomPanelControls(.inputAndButtons),
                  ),
                  choice(
                    'Slider only',
                    settings.zoomPanelControls == .slider,
                    () => cubit.changeZoomPanelControls(.slider),
                  ),
                  choice(
                    'Reset only',
                    settings.zoomPanelControls == .none,
                    () => cubit.changeZoomPanelControls(.none),
                  ),
                ],
                child: const Text('Control size'),
              ),
            if (panel == .properties && onPropertyWidthChanged != null)
              SubmenuButton(
                menuChildren: [
                  for (final width in [480.0, 600.0, 720.0])
                    choice(
                      '${width.round()} px',
                      propertyWidth == width,
                      () => onPropertyWidthChanged!(width),
                    ),
                ],
                child: const Text('Panel width'),
              ),
          ],
          builder: (context, controller, child) => IconButton(
            tooltip: tooltip,
            icon: const DragonFlyIcon(DragonFlyGlyph.dock, size: 19),
            iconSize: 19,
            visualDensity: VisualDensity.compact,
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open(),
          ),
        );
      },
    );
  }
}

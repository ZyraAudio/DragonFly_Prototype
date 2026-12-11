import 'dart:math' as math;

import 'package:butterfly/api/file_system.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/dialogs/packs/select.dart';
import 'package:butterfly/views/toolbar/view.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:material_leap/material_leap.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:collection/collection.dart';

import '../../bloc/document_bloc.dart';

enum ColorPickerToolbarAction { delete, pin, eyeDropper }

class ColorToolbarView extends StatefulWidget
    implements PreferredSizeWidget, SideDockableOptions {
  final SRGBColor color;
  final List<Widget> actions;
  final ValueChanged<SRGBColor> onChanged;
  final void Function(BuildContext)? onEyeDropper;
  final double? strokeWidth;
  final void Function(double)? onStrokeWidthChanged;

  const ColorToolbarView({
    super.key,
    required this.color,
    required this.onChanged,
    this.onEyeDropper,
    this.actions = const [],
    this.strokeWidth,
    this.onStrokeWidthChanged,
  });

  @override
  State<ColorToolbarView> createState() => _ColorToolbarViewState();

  @override
  Size get preferredSize => kToolbarSmall;
}

class _ColorToolbarViewState extends State<ColorToolbarView> {
  late final ButterflyFileSystem _fileSystem;
  final ScrollController _scrollController = .new();
  Future<PackItem<ColorPalette>?>? _colorPalette;

  @override
  void initState() {
    super.initState();
    _fileSystem = context.read<ButterflyFileSystem>();
    _colorPalette = _loadPalette();
  }

  Future<PackItem<ColorPalette>?> _loadPalette() async {
    final settings = context.read<SettingsCubit>().state;
    final location = settings.selectedPalette;
    if (location != null) {
      final packs = await _fileSystem.getCoreAndUserPacks();
      final pack = packs
          .firstWhereOrNull((pack) => pack.$1 == location.namespace)
          ?.$2;
      final palette = pack?.getNamedPalettes().firstWhereOrNull(
        (e) => e.name == location.key,
      );
      if (pack != null && palette != null) {
        return palette.toPack(pack, location.namespace);
      }
    }
    return _fileSystem.findDefaultPalette();
  }

  @override
  void didUpdateWidget(covariant ColorToolbarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color != widget.color ||
        oldWidget.onEyeDropper != widget.onEyeDropper ||
        oldWidget.actions != widget.actions) {
      setState(() {});
    }
  }

  Future<void> _updatePalette(
    PackItem<ColorPalette> selected,
    ColorPalette palette,
  ) async {
    var location = selected.location;
    var newPack = selected.pack.setPalette(selected.key, palette);
    await _fileSystem.updatePack(location, newPack);
    setState(() {
      _colorPalette = Future.value(PackItem(location, newPack, palette));
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _addColor(PackItem<ColorPalette>? selected) async {
    final settingsCubit = context.read<SettingsCubit>();
    final response =
        await showDialog<ColorPickerResponse<ColorPickerToolbarAction>>(
          context: context,
          builder: (context) => ColorPicker<ColorPickerToolbarAction>(
            value: widget.color,
            suggested: settingsCubit.state.recentColors,
            secondaryActions: widget.onEyeDropper == null
                ? null
                : (close) => [
                    OutlinedButton(
                      onPressed: () =>
                          close(ColorPickerToolbarAction.eyeDropper),
                      child: Text(AppLocalizations.of(context).eyeDropper),
                    ),
                  ],
            primaryActions: _colorPalette == null
                ? null
                : (close) => [
                    OutlinedButton(
                      onPressed: () => close(ColorPickerToolbarAction.pin),
                      child: Text(AppLocalizations.of(context).pin),
                    ),
                  ],
          ),
        );
    if (response == null) return;
    final srgb = response.toSRGB();
    if (response.action == .eyeDropper) {
      widget.onEyeDropper?.call(context);
      return;
    }
    widget.onChanged(srgb);
    if (response.action != .pin) {
      settingsCubit.addRecentColors(srgb);
      return;
    }
    if (selected != null) {
      _updatePalette(
        selected,
        selected.item.copyWith(
          colors: List<SRGBColor>.from(selected.item.colors)..add(srgb),
        ),
      );
    }
  }

  void _changeColor(
    PackItem<ColorPalette> palette,
    int index,
    SRGBColor value,
  ) async {
    final settingsCubit = context.read<SettingsCubit>();
    final response =
        await showDialog<ColorPickerResponse<ColorPickerToolbarAction>>(
          context: context,
          builder: (context) => ColorPicker<ColorPickerToolbarAction>(
            value: value,
            suggested: settingsCubit.state.recentColors,
            secondaryActions: (close) => [
              OutlinedButton(
                onPressed: () => close(ColorPickerToolbarAction.delete),
                child: Text(AppLocalizations.of(context).delete),
              ),
            ],
          ),
        );
    if (response == null) return;
    if (response.action == .delete) {
      _updatePalette(
        palette,
        palette.item.copyWith(
          colors: List<SRGBColor>.from(palette.item.colors)..removeAt(index),
        ),
      );
    } else {
      _updatePalette(
        palette,
        palette.item.copyWith(
          colors: List<SRGBColor>.from(palette.item.colors)
            ..[index] = response.toSRGB(),
        ),
      );
    }
    widget.onChanged(response.toSRGB());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<DocumentBloc>().state;
    if (state is! DocumentLoadSuccess) return const SizedBox.shrink();
    final color = widget.color.withValues(a: 255);
    final dock = OptionsToolbarDock.of(context);
    return FutureBuilder<PackItem<ColorPalette>?>(
      future: _colorPalette,
      builder: (context, snapshot) {
        if (snapshot.connectionState == .waiting) {
          return const SizedBox.shrink();
        }
        final selected = snapshot.data;
        final palette = selected?.item ?? ColorPalette();
        final swatches = <Widget>[
          if (!palette.colors.contains(color))
            ColorButton.srgb(
              color: widget.color,
              selected: true,
              onTap: () => _addColor(selected),
            ),
          if (selected != null)
            for (var index = 0; index < palette.colors.length; index++)
              ColorButton.srgb(
                color: palette.colors[index],
                selected: palette.colors[index] == color,
                onTap: () => widget.onChanged(palette.colors[index]),
                onSecondaryTap: () =>
                    _changeColor(selected, index, palette.colors[index]),
                onLongPress: () =>
                    _changeColor(selected, index, palette.colors[index]),
              ),
        ];
        final add = IconButton(
          onPressed: () => _addColor(selected),
          icon: const PhosphorIcon(PhosphorIconsLight.plus),
          tooltip: AppLocalizations.of(context).add,
        );
        final pick = IconButton(
          onPressed: () async {
            final result = await showDialog<PackItem<ColorPalette>>(
              context: context,
              builder: (context) => SelectPackAssetDialog(
                selected: selected?.location,
                getItems: (pack) => pack.getNamedPalettes(),
              ),
            );
            if (result == null || !mounted) return;
            context.read<SettingsCubit>().changeSelectedPalette(
              result.location,
            );
            setState(() => _colorPalette = Future.value(result));
          },
          icon: const PhosphorIcon(PhosphorIconsLight.package),
          tooltip: AppLocalizations.of(context).selectAsset,
        );
        final stroke =
            widget.strokeWidth != null && widget.onStrokeWidthChanged != null
            ? NumberInput(
                value: widget.strokeWidth!,
                min: 0,
                step: 0.1,
                fractionDigits: 1,
                errorText: AppLocalizations.of(context).error,
                onChanged: widget.onStrokeWidthChanged,
              )
            : null;
        if (dock != null &&
            (dock.isCorner || dock.toolbarAxis == Axis.vertical)) {
          return LayoutBuilder(
            builder: (context, constraints) {
              const cell = 44.0;
              final available = math.max(
                1,
                (constraints.maxWidth / cell).floor(),
              );
              final columns = dock.isCorner
                  ? math.min(
                      available,
                      math.max(1, math.sqrt(swatches.length).ceil()),
                    )
                  : 1;
              return Scrollbar(
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  primary: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.actions.isNotEmpty)
                        Wrap(children: widget.actions),
                      if (stroke != null)
                        Padding(
                          padding: const EdgeInsets.all(4),
                          child: stroke,
                        ),
                      SizedBox(
                        width: cell * columns,
                        child: Wrap(
                          children: [
                            for (final swatch in swatches)
                              SizedBox.square(dimension: cell, child: swatch),
                          ],
                        ),
                      ),
                      Wrap(children: [if (selected != null) add, pick]),
                    ],
                  ),
                ),
              );
            },
          );
        }
        return Scrollbar(
          controller: _scrollController,
          child: Directionality(
            textDirection: .ltr,
            child: ListView(
              shrinkWrap: true,
              scrollDirection: .horizontal,
              controller: _scrollController,
              children: [
                if (widget.actions.isNotEmpty) ...[
                  ...widget.actions,
                  const VerticalDivider(),
                ],
                if (stroke != null) ...[
                  Center(child: SizedBox(width: 180, child: stroke)),
                  const VerticalDivider(),
                ],
                ...swatches,
                if (selected != null) AspectRatio(aspectRatio: 1, child: add),
                AspectRatio(aspectRatio: 1, child: pick),
              ],
            ),
          ),
        );
      },
    );
  }
}

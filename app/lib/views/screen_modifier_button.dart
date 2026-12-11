import 'package:butterfly/bloc/document_bloc.dart';
import 'package:butterfly/cubits/editor_controller.dart';
import 'package:butterfly/cubits/settings.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class _ModifierKey extends GlobalObjectKey {
  const _ModifierKey(super.value);
}

class ScreenModifierButton extends StatelessWidget {
  const ScreenModifierButton({super.key});

  static Widget forEditor(BuildContext context) =>
      ScreenModifierButton(key: _ModifierKey(context.read<EditorController>()));

  @override
  Widget build(BuildContext context) {
    final mode = context.select<SettingsCubit, ScreenModifierMode>(
      (cubit) => cubit.state.screenModifierMode,
    );
    final visible = context.select<EditorInputCubit, bool>(
      (cubit) => cubit.state.hideUi == HideState.visible,
    );
    final loaded = context.select<DocumentBloc, bool>(
      (bloc) => bloc.state is DocumentLoadSuccess,
    );
    if (!visible || !loaded || mode == ScreenModifierMode.off) {
      return const SizedBox.shrink();
    }
    final controller = context.read<EditorController>();
    final bloc = context.read<DocumentBloc>();
    final icon = switch (mode) {
      .eraser => PhosphorIconsLight.eraser,
      .pan => PhosphorIconsLight.hand,
      .lasso => PhosphorIconsLight.lasso,
      .off => PhosphorIconsLight.hand,
    };
    return HoldModifierControl(
      key: ValueKey(mode),
      label: 'Hold: ${mode.getLocalizedName(context)}',
      icon: PhosphorIcon(icon),
      onHold: () =>
          controller.toolCubit.beginScreenModifier(controller, bloc, mode),
      onRelease: () =>
          controller.toolCubit.releaseScreenModifier(controller, bloc),
      onCancel: () => controller.toolCubit.releaseScreenModifier(
        controller,
        bloc,
        force: true,
      ),
    );
  }
}

/// Raw pointer handling permits one finger to hold the modifier while another
/// pointer draws on the canvas, without a competing tap recognizer.
class HoldModifierControl extends StatefulWidget {
  final Widget icon;
  final String label;
  final VoidCallback onHold;
  final VoidCallback onRelease;
  final VoidCallback? onCancel;

  const HoldModifierControl({
    super.key,
    required this.icon,
    required this.label,
    required this.onHold,
    required this.onRelease,
    this.onCancel,
  });

  @override
  State<HoldModifierControl> createState() => _HoldModifierControlState();
}

class _HoldModifierControlState extends State<HoldModifierControl>
    with WidgetsBindingObserver {
  int? _pointer;
  VoidCallback? _release;
  VoidCallback? _cancel;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _start(PointerDownEvent event) {
    if (_pointer != null ||
        (event.kind == PointerDeviceKind.mouse &&
            event.buttons != kPrimaryMouseButton)) {
      return;
    }
    setState(() => _pointer = event.pointer);
    _release = widget.onRelease;
    _cancel = widget.onCancel ?? widget.onRelease;
    widget.onHold();
  }

  void _end({int? pointer, bool rebuild = true, bool force = false}) {
    if (_pointer == null || (pointer != null && pointer != _pointer)) return;
    final release = force ? _cancel : _release;
    _pointer = null;
    _release = null;
    _cancel = null;
    release?.call();
    if (rebuild && mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      if (_pointer != null) {
        _end(force: true);
      } else {
        widget.onCancel?.call();
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _end(rebuild: false, force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _pointer != null;
    final colors = ColorScheme.of(context);
    return Semantics(
      button: true,
      label: widget.label,
      child: Tooltip(
        message: widget.label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _start,
            onPointerUp: (event) => _end(pointer: event.pointer),
            onPointerCancel: (event) => _end(pointer: event.pointer),
            child: Material(
              shape: const CircleBorder(),
              color: pressed ? colors.primary : colors.surfaceContainerHighest,
              child: SizedBox.square(
                dimension: 48,
                child: Center(
                  child: IconTheme(
                    data: IconThemeData(
                      color: pressed ? colors.onPrimary : colors.onSurface,
                    ),
                    child: widget.icon,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

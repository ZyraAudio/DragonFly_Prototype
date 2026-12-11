import 'dart:ui' as ui;

import 'package:butterfly/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:settings_leap/settings_leap.dart';

enum IridescentLogo { high, medium, low }

const ravePalette = 'Skateland Glow Skate Night';
const calmPalettes = <String, List<Color>>{
  'Tranquility': [Color(0xFF597F70), Color(0xFF7DAA9D), Color(0xFF8CB7B9)],
  'Serenity': [Color(0xFF9481AC), Color(0xFF858CB5), Color(0xFF7999AD)],
  'Harmony': [Color(0xFFB3A183), Color(0xFFA5AD82), Color(0xFF799783)],
};
const neonColors = [Color(0xFFD500FF), Color(0xFF00F5FF), Color(0xFFB6FF00)];

@immutable
class IridescentAppearance {
  final IridescentLogo logo;
  final double accent;
  final bool custom;
  final String palette;
  final bool rave;
  final bool raveActive;

  bool get isRaving => rave && raveActive;

  const IridescentAppearance({
    this.logo = IridescentLogo.medium,
    this.accent = 2,
    this.custom = false,
    this.palette = 'Tranquility',
    this.rave = false,
    this.raveActive = false,
  });

  IridescentAppearance copyWith({
    IridescentLogo? logo,
    double? accent,
    bool? custom,
    String? palette,
    bool? rave,
    bool? raveActive,
  }) => IridescentAppearance(
    logo: logo ?? this.logo,
    accent: accent ?? this.accent,
    custom: custom ?? this.custom,
    palette: palette ?? this.palette,
    rave: rave ?? this.rave,
    raveActive: raveActive ?? this.raveActive,
  );
}

final iridescentAppearance = ValueNotifier(const IridescentAppearance());

List<String> accentPalettes() => [
  ...calmPalettes.keys,
  'Iridescent',
  ...getThemes().where(
    (name) => name != 'System colors' && name != 'Iridescent',
  ),
];

List<Color> schemeAccentColors(ColorScheme scheme) => [
  scheme.primary,
  scheme.secondary,
  scheme.tertiary,
];

List<Color> paletteColors(String palette, bool dark) {
  if (palette == ravePalette) return neonColors;
  return calmPalettes[palette] ??
      schemeAccentColors(
        getThemeData(palette == 'Iridescent' ? '' : palette, dark).colorScheme,
      );
}

List<Color> resolveAccent(IridescentAppearance appearance, ColorScheme scheme) {
  if (appearance.isRaving) return neonColors;
  return resolveNormalAccent(appearance, scheme);
}

List<Color> resolveNormalAccent(
  IridescentAppearance appearance,
  ColorScheme scheme,
) {
  if (!appearance.custom || !accentPalettes().contains(appearance.palette)) {
    return schemeAccentColors(scheme);
  }
  return paletteColors(
    appearance.palette,
    scheme.brightness == Brightness.dark,
  );
}

Future<void> loadIridescentAppearance(SharedPreferences prefs) async {
  final storedLogo = prefs.getString('iridescent_logo');
  final logo = IridescentLogo.values.firstWhere(
    (e) => e.name == storedLogo,
    orElse: () => IridescentLogo.medium,
  );
  final rave = prefs.getBool('dragonfly_rave') ?? false;
  final palette = prefs.getString('dragonfly_accent_palette') ?? 'Tranquility';
  iridescentAppearance.value = IridescentAppearance(
    logo: logo,
    // The old logo-only glow was a different effect; start the new accent at 2.
    accent: (prefs.getDouble('dragonfly_accent') ?? 2)
        .clamp(0.0, 24.0)
        .toDouble(),
    custom: prefs.getBool('dragonfly_custom_accent') ?? false,
    palette: accentPalettes().contains(palette) ? palette : 'Tranquility',
    rave: rave,
    // Preserve an actively selected legacy neon palette as the new override.
    raveActive:
        rave &&
        (prefs.getBool('dragonfly_rave_active') ??
            (palette == ravePalette &&
                (prefs.getBool('dragonfly_custom_accent') ?? false))),
  );
}

Future<void> saveIridescentAppearance(IridescentAppearance value) async {
  iridescentAppearance.value = value;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('iridescent_logo', value.logo.name);
  await prefs.setDouble('dragonfly_accent', value.accent);
  await prefs.setBool('dragonfly_custom_accent', value.custom);
  await prefs.setString('dragonfly_accent_palette', value.palette);
  await prefs.setBool('dragonfly_rave', value.rave);
  await prefs.setBool('dragonfly_rave_active', value.isRaving);
}

Future<void> setRaveEnabled(bool enabled) {
  final current = iridescentAppearance.value;
  // The experiment only unlocks the separate Personalization switch.
  return saveIridescentAppearance(
    current.copyWith(rave: enabled, raveActive: enabled && current.isRaving),
  );
}

Future<void> setRaveActive(bool active) {
  final current = iridescentAppearance.value;
  return saveIridescentAppearance(
    current.copyWith(raveActive: current.rave && active),
  );
}

class IridescentAccentBorder extends RoundedRectangleBorder {
  final List<Color> colors;
  final double strength;
  final bool rave;

  const IridescentAccentBorder({
    required this.colors,
    required this.strength,
    this.rave = false,
    super.borderRadius,
  });

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (strength <= 0 || rect.width <= 1.5 || rect.height <= 1.5) return;
    final edge = borderRadius
        .resolve(textDirection)
        .toRRect(rect.deflate(0.75));
    final gradient = LinearGradient(
      colors: [colors[0], colors[1], colors[2], colors[1], colors[0]],
    );
    if (rave) {
      // Layered static neon: a broad inner wash, dense halo and bright tube.
      // Insets keep the halo visible even when a card clips its outer edge.
      final intensity = strength.clamp(0.0, 1.0).toDouble();
      final inset = 1.0 + intensity * 3;
      if (rect.width <= inset * 2 || rect.height <= inset * 2) return;
      final neonEdge = borderRadius
          .resolve(textDirection)
          .toRRect(rect.deflate(inset));
      for (final (width, blur, opacity) in <(double, double, double)>[
        (8 + 24 * intensity, 3 + 13 * intensity, 0.75),
        (4 + 12 * intensity, 1 + 6 * intensity, 0.95),
        (2 + 5 * intensity, 0.6 + 2 * intensity, 1.0),
        (1 + 3 * intensity, 0, 1.0),
      ]) {
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * intensity
          ..shader = LinearGradient(
            colors: [
              for (final color in gradient.colors)
                color.withValues(alpha: intensity * opacity),
            ],
          ).createShader(rect);
        if (blur > 0) {
          paint.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blur);
        }
        canvas.drawRRect(neonEdge, paint);
      }
      final core = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9 * intensity
        ..shader = LinearGradient(
          colors: [
            for (final color in gradient.colors)
              Color.lerp(
                color,
                Colors.white,
                0.72,
              )!.withValues(alpha: intensity),
          ],
        ).createShader(rect);
      canvas.drawRRect(neonEdge, core);
      return;
    }
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1 + strength * 3
      ..shader = LinearGradient(
        colors: [
          for (final color in gradient.colors)
            color.withValues(alpha: strength * strength * 0.7),
        ],
      ).createShader(rect)
      ..maskFilter = ui.MaskFilter.blur(
        ui.BlurStyle.normal,
        0.6 + strength * 6,
      );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8 + strength * 0.7
      ..shader = LinearGradient(
        colors: [
          for (final color in gradient.colors)
            color.withValues(
              alpha: (0.12 + strength * 0.88).clamp(0.0, 1.0).toDouble(),
            ),
        ],
      ).createShader(rect);
    // A thin static outline and a soft halo, not a filled shape.
    canvas.drawRRect(edge, glow);
    canvas.drawRRect(edge, line);
  }

  @override
  IridescentAccentBorder scale(double t) => IridescentAccentBorder(
    colors: colors,
    rave: rave,
    strength: (strength * t).clamp(0.0, 1.0).toDouble(),
    borderRadius: borderRadius * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is IridescentAccentBorder) {
      return IridescentAccentBorder(
        colors: List.generate(
          colors.length,
          (i) => Color.lerp(a.colors[i], colors[i], t)!,
        ),
        strength: ui.lerpDouble(a.strength, strength, t)!,
        rave: t < 0.5 ? a.rave : rave,
        borderRadius: BorderRadiusGeometry.lerp(
          a.borderRadius,
          borderRadius,
          t,
        )!,
      );
    }
    if (a is RoundedRectangleBorder) {
      return IridescentAccentBorder(
        colors: colors,
        strength: strength * t,
        rave: rave,
        borderRadius: BorderRadiusGeometry.lerp(
          a.borderRadius,
          borderRadius,
          t,
        )!,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is IridescentAccentBorder) return b.lerpFrom(this, t);
    if (b is RoundedRectangleBorder) {
      return IridescentAccentBorder(
        colors: colors,
        strength: strength * (1 - t),
        rave: rave,
        borderRadius: BorderRadiusGeometry.lerp(
          borderRadius,
          b.borderRadius,
          t,
        )!,
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  bool operator ==(Object other) =>
      other is IridescentAccentBorder &&
      other.borderRadius == borderRadius &&
      other.strength == strength &&
      other.rave == rave &&
      listEquals(other.colors, colors);

  @override
  int get hashCode =>
      Object.hash(borderRadius, strength, rave, Object.hashAll(colors));
}

ThemeData withIridescentAccent(
  ThemeData theme,
  IridescentAppearance appearance,
  bool highContrast,
) {
  if (highContrast || appearance.accent <= 0) return theme;
  final colors = resolveAccent(appearance, theme.colorScheme);
  IridescentAccentBorder border(double radius) => IridescentAccentBorder(
    colors: colors,
    strength: appearance.accent / 24,
    rave: appearance.isRaving,
    borderRadius: BorderRadius.circular(radius),
  );
  return theme.copyWith(
    cardTheme: theme.cardTheme.copyWith(shape: border(12)),
    dialogTheme: theme.dialogTheme.copyWith(shape: border(24)),
    popupMenuTheme: theme.popupMenuTheme.copyWith(shape: border(12)),
    menuTheme: MenuThemeData(
      style: (theme.menuTheme.style ?? const MenuStyle()).copyWith(
        shape: WidgetStatePropertyAll(border(12)),
      ),
    ),
  );
}

ShapeBorder iridescentSurfaceShape(BuildContext context, double radius) {
  final shape = Theme.of(context).cardTheme.shape;
  return shape is IridescentAccentBorder
      ? IridescentAccentBorder(
          colors: shape.colors,
          strength: shape.strength,
          rave: shape.rave,
          borderRadius: BorderRadius.circular(radius),
        )
      : RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
}

class IridescentAccentFrame extends StatelessWidget {
  final Widget child;
  final double radius;
  const IridescentAccentFrame({
    super.key,
    required this.child,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final shape = iridescentSurfaceShape(context, radius);
    if (shape is! IridescentAccentBorder) return child;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: shape),
      child: child,
    );
  }
}

class IridescentEmblem extends StatelessWidget {
  final double? size;
  const IridescentEmblem({super.key, this.size});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IridescentAppearance>(
      valueListenable: iridescentAppearance,
      builder: (context, appearance, child) {
        final asset = switch (appearance.logo) {
          IridescentLogo.high => 'high.png',
          IridescentLogo.medium => 'logo.png',
          IridescentLogo.low => 'low.png',
        };
        final image = Image.asset(
          'images/iridescent/$asset',
          width: size,
          height: size,
          fit: BoxFit.contain,
        );
        final shape = Theme.of(context).cardTheme.shape;
        final strength = shape is IridescentAccentBorder ? shape.strength : 0.0;
        if (strength == 0) return image;
        final colors = resolveAccent(appearance, ColorScheme.of(context));
        final rave = appearance.isRaving;
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: strength * (rave ? 1.0 : 0.85),
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(
                    sigmaX: 1 + (rave ? 13 : 5) * strength,
                    sigmaY: 1 + (rave ? 13 : 5) * strength,
                  ),
                  child: ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (rect) => LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: colors,
                    ).createShader(rect),
                    child: image,
                  ),
                ),
              ),
              if (rave)
                Opacity(
                  opacity: strength,
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: 2 + 3 * strength,
                      sigmaY: 2 + 3 * strength,
                    ),
                    child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (rect) =>
                          LinearGradient(colors: colors).createShader(rect),
                      child: image,
                    ),
                  ),
                ),
              image,
            ],
          ),
        );
      },
    );
  }
}

class IridescentAppearanceSettings extends StatelessWidget {
  const IridescentAppearanceSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IridescentAppearance>(
      valueListenable: iridescentAppearance,
      builder: (context, appearance, child) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Center(child: IridescentEmblem(size: 112)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Dragonfly design'),
                DropdownButton<IridescentLogo>(
                  isExpanded: true,
                  value: appearance.logo,
                  items: IridescentLogo.values
                      .map(
                        (logo) => DropdownMenuItem(
                          value: logo,
                          child: Text(switch (logo) {
                            IridescentLogo.high => 'High detail',
                            IridescentLogo.medium => 'Medium detail',
                            IridescentLogo.low => 'Classic shape',
                          }),
                        ),
                      )
                      .toList(),
                  onChanged: (logo) {
                    if (logo != null) {
                      saveIridescentAppearance(appearance.copyWith(logo: logo));
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class IridescentAccentSettings extends StatelessWidget {
  const IridescentAccentSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<IridescentAppearance>(
      valueListenable: iridescentAppearance,
      builder: (context, appearance, child) {
        final scheme = ColorScheme.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Custom Accent'),
              value: appearance.custom,
              onChanged: appearance.isRaving
                  ? null
                  : (value) => saveIridescentAppearance(
                      appearance.copyWith(custom: value),
                    ),
            ),
            if (appearance.isRaving)
              _RaveOverriddenPalette(appearance: appearance, scheme: scheme)
            else if (appearance.custom)
              SettingsLeapListSetting<IridescentAppearance, String>(
                displayName: (context) => 'Accent color palette',
                options: [
                  for (final name in accentPalettes())
                    SettingsLeapOption(
                      id: name,
                      value: name,
                      displayName: (context) => name,
                      leadingBuilder: (context) => _AccentSwatch(
                        colors: paletteColors(
                          name,
                          scheme.brightness == Brightness.dark,
                        ),
                      ),
                    ),
                ],
                read: (state) => state.palette,
                write: (context, palette) {
                  final current = iridescentAppearance.value;
                  if (current.custom &&
                      !current.isRaving &&
                      accentPalettes().contains(palette)) {
                    saveIridescentAppearance(
                      current.copyWith(palette: palette),
                    );
                  }
                },
              ).buildTile(context, appearance)
            else
              ListTile(
                enabled: false,
                title: const Text('Accent color palette'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Follow Design'),
                    const SizedBox(width: 8),
                    Opacity(
                      opacity: 0.4,
                      child: _AccentSwatch(
                        colors: resolveAccent(appearance, scheme),
                      ),
                    ),
                  ],
                ),
              ),
            if (appearance.rave)
              SwitchListTile(
                key: const ValueKey('skateland-activate'),
                title: const Text(ravePalette),
                value: appearance.isRaving,
                onChanged: setRaveActive,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Accent: ${appearance.accent.round()}'),
                  Slider(
                    min: 0,
                    max: 24,
                    divisions: 24,
                    value: appearance.accent,
                    label: appearance.accent.round().toString(),
                    onChanged: (value) => iridescentAppearance.value =
                        iridescentAppearance.value.copyWith(accent: value),
                    onChangeEnd: (value) => saveIridescentAppearance(
                      iridescentAppearance.value.copyWith(accent: value),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RaveOverriddenPalette extends StatelessWidget {
  final IridescentAppearance appearance;
  final ColorScheme scheme;
  const _RaveOverriddenPalette({
    required this.appearance,
    required this.scheme,
  });

  @override
  Widget build(BuildContext context) {
    final border = Theme.of(context).cardTheme.shape;
    final strength = border is IridescentAccentBorder ? border.strength : 0.0;
    return CustomPaint(
      foregroundPainter: _NeonXPainter(strength),
      child: ListTile(
        key: const ValueKey('skateland-overridden-palette'),
        enabled: false,
        title: const Text('Accent color palette'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                appearance.custom ? appearance.palette : 'Follow Design',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            _AccentSwatch(colors: resolveNormalAccent(appearance, scheme)),
          ],
        ),
      ),
    );
  }
}

class _NeonXPainter extends CustomPainter {
  final double strength;
  const _NeonXPainter(this.strength);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 24 || size.height < 16) return;
    final path = Path()
      ..moveTo(10, 5)
      ..lineTo(size.width - 10, size.height - 5)
      ..moveTo(10, size.height - 5)
      ..lineTo(size.width - 10, 5);
    if (strength <= 0) {
      // Still communicate the override when decorative glow is disabled.
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.grey.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      return;
    }
    final shader = const LinearGradient(colors: neonColors)
        .createShader(Offset.zero & size);
    for (final (width, blur) in <(double, double)>[
      (3 + 12 * strength, 2 + 7 * strength),
      (1.5 + 4 * strength, 0),
    ]) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = width
        ..shader = shader;
      if (blur > 0) {
        paint.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blur);
      }
      canvas.drawPath(path, paint);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strength
        ..color = Colors.white.withValues(alpha: strength),
    );
  }

  @override
  bool shouldRepaint(covariant _NeonXPainter oldDelegate) =>
      strength != oldDelegate.strength;
}

class _AccentSwatch extends StatelessWidget {
  final List<Color> colors;
  const _AccentSwatch({required this.colors});
  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(colors: colors),
    ),
  );
}

class IridescentRaveSetting extends StatelessWidget {
  const IridescentRaveSetting({super.key});

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<IridescentAppearance>(
        valueListenable: iridescentAppearance,
        builder: (context, appearance, child) => SwitchListTile(
          key: const ValueKey('skateland-unlock'),
          title: const Text(ravePalette),
          subtitle: const Text('Unlock in Personalization.'),
          value: appearance.rave,
          onChanged: setRaveEnabled,
        ),
      );
}

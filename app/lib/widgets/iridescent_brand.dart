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
const neonColors = [Color(0xFFB73AF0), Color(0xFF25C8DE), Color(0xFFA8E755)];

@immutable
class IridescentAppearance {
  final IridescentLogo logo;
  final double accent;
  final bool custom;
  final String palette;
  final bool rave;

  const IridescentAppearance({
    this.logo = IridescentLogo.medium,
    this.accent = 2,
    this.custom = false,
    this.palette = 'Tranquility',
    this.rave = false,
  });

  IridescentAppearance copyWith({
    IridescentLogo? logo,
    double? accent,
    bool? custom,
    String? palette,
    bool? rave,
  }) => IridescentAppearance(
    logo: logo ?? this.logo,
    accent: accent ?? this.accent,
    custom: custom ?? this.custom,
    palette: palette ?? this.palette,
    rave: rave ?? this.rave,
  );
}

final iridescentAppearance = ValueNotifier(const IridescentAppearance());

List<String> accentPalettes(bool rave) => [
  ...calmPalettes.keys,
  'Iridescent',
  ...getThemes().where(
    (name) => name != 'System colors' && name != 'Iridescent',
  ),
  if (rave) ravePalette,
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
  if (!appearance.custom ||
      !accentPalettes(appearance.rave).contains(appearance.palette)) {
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
    palette: accentPalettes(rave).contains(palette) ? palette : 'Tranquility',
    rave: rave,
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
}

Future<void> setRaveEnabled(bool enabled) {
  final current = iridescentAppearance.value;
  // Unlock the palette, without automatically turning up the brightness.
  return saveIridescentAppearance(
    current.copyWith(
      rave: enabled,
      palette: !enabled && current.palette == ravePalette
          ? 'Tranquility'
          : current.palette,
    ),
  );
}

class IridescentAccentBorder extends RoundedRectangleBorder {
  final List<Color> colors;
  final double strength;

  const IridescentAccentBorder({
    required this.colors,
    required this.strength,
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
      listEquals(other.colors, colors);

  @override
  int get hashCode =>
      Object.hash(borderRadius, strength, Object.hashAll(colors));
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
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: strength * 0.85,
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(
                    sigmaX: 1 + 5 * strength,
                    sigmaY: 1 + 5 * strength,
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
              onChanged: (value) =>
                  saveIridescentAppearance(appearance.copyWith(custom: value)),
            ),
            if (appearance.custom)
              SettingsLeapListSetting<IridescentAppearance, String>(
                displayName: (context) => 'Accent color palette',
                options: [
                  for (final name in accentPalettes(appearance.rave))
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
                      accentPalettes(current.rave).contains(palette)) {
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
          title: const Text('Skateland Glow Skate Night Accent'),
          subtitle: const Text(
            'Unlock the neon accent palette. Mesa, Arizona.',
          ),
          value: appearance.rave,
          onChanged: setRaveEnabled,
        ),
      );
}

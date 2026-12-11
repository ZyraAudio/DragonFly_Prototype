import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';

import 'main.dart';

const kClassicFirstColor = Color(0xFFc4840d);
const kClassicSecondColor = Color(0xFF7b8f96);
const kClassicThemePrimary = isNightly
    ? kClassicSecondColor
    : kClassicFirstColor;
const kClassicThemeSecondary = isNightly
    ? kClassicFirstColor
    : kClassicSecondColor;
const kClassicTheme = FlexSchemeColor(
  primary: kClassicThemePrimary,
  secondary: kClassicThemeSecondary,
);
const kClassicThemeData = FlexSchemeData(
  name: '',
  description: '',
  light: kClassicTheme,
  dark: kClassicTheme,
);

const kIridescentLight = FlexSchemeColor(
  primary: Color(0xFF592779),
  secondary: Color(0xFF254B36),
  tertiary: Color(0xFF317B86),
);
const kIridescentDark = FlexSchemeColor(
  primary: Color(0xFFC9A4F0),
  secondary: Color(0xFF64D0D0),
  tertiary: Color(0xFFB4D76B),
);

bool _isIridescent(String name) => name.isEmpty || name == 'Iridescent';

const EdgeInsets settingsCardMargin = .all(8);
const EdgeInsets settingsCardPadding = .all(16);
const EdgeInsets settingsCardTitlePadding = .only(left: 12, top: 8, right: 12);

ThemeData getThemeData(
  String name,
  bool dark, [
  VisualDensity? density,
  ColorScheme? overridden,
  bool highContrast = false,
]) {
  final color = getFlexThemeColor(name, dark);
  final override = overridden != null && name == 'System colors';
  ThemeData theme;
  if (dark) {
    theme = FlexThemeData.dark(
      colors: override ? null : color,
      colorScheme: override ? overridden : null,
      useMaterial3: true,
      appBarElevation: 2,
      fontFamily: 'Comfortaa',
      visualDensity: density,
      darkIsTrueBlack: highContrast,
      fontFamilyFallback: ['Noto Sans Arabic', 'Roboto'],
    );
  } else {
    theme = FlexThemeData.light(
      colors: override ? null : color,
      colorScheme: override ? overridden : null,
      useMaterial3: true,
      appBarElevation: 0.5,
      fontFamily: 'Comfortaa',
      visualDensity: density,
      lightIsWhite: highContrast,
      fontFamilyFallback: ['Noto Sans Arabic', 'Roboto'],
    );
  }
  final brandSurface = dark ? const Color(0xFF14101C) : const Color(0xFFF0EBE4);
  final brandBackground = dark
      ? const Color(0xFF0D0A13)
      : const Color(0xFFF7F3ED);
  final useBrandSurfaces = _isIridescent(name) && !highContrast;
  return theme.copyWith(
    scaffoldBackgroundColor: useBrandSurfaces
        ? brandBackground
        : theme.scaffoldBackgroundColor,
    colorScheme: useBrandSurfaces
        ? theme.colorScheme.copyWith(surface: brandSurface)
        : theme.colorScheme,
    tabBarTheme: const TabBarThemeData(tabAlignment: TabAlignment.center),
    dropdownMenuTheme: DropdownMenuThemeData(
      inputDecorationTheme: defaultDropdownInputDecorationTheme(),
    ),
    sliderTheme: theme.sliderTheme.copyWith(year2023: false),
    progressIndicatorTheme: theme.progressIndicatorTheme.copyWith(
      year2023: false,
    ),
  );
}

InputDecorationTheme defaultDropdownInputDecorationTheme() {
  return const InputDecorationTheme(filled: true);
}

FlexSchemeColor getFlexThemeColor(String name, bool dark) {
  if (_isIridescent(name) || name == 'System colors') {
    return dark ? kIridescentDark : kIridescentLight;
  }
  final color = FlexColor.schemesList.firstWhere(
    (scheme) => scheme.name == name,
    orElse: () => kClassicThemeData,
  );
  if (dark) return color.dark;
  return color.light;
}

List<String> getThemes() {
  return [
    'System colors',
    'Classic',
    ...FlexColor.schemesList.map((e) => e.name),
  ];
}

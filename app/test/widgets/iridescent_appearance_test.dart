import 'package:butterfly/widgets/iridescent_brand.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('accent follows design unless custom, and zero preserves the theme', () {
    final theme = ThemeData.dark();
    const defaults = IridescentAppearance();
    expect(defaults.accent, 2);
    expect(
      resolveAccent(defaults, theme.colorScheme),
      schemeAccentColors(theme.colorScheme),
    );
    expect(
      resolveAccent(defaults.copyWith(custom: true), theme.colorScheme),
      calmPalettes['Tranquility'],
    );
    expect(
      withIridescentAccent(theme, defaults.copyWith(accent: 0), false),
      same(theme),
    );
    expect(withIridescentAccent(theme, defaults, true), same(theme));
    expect(
      withIridescentAccent(theme, defaults, false).cardTheme.shape,
      isA<IridescentAccentBorder>(),
    );
  });

  testWidgets('appearance controls render in the app settings theme', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await loadIridescentAppearance(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                IridescentAppearanceSettings(),
                IridescentAccentSettings(),
                IridescentRaveSetting(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Dragonfly design'), findsOneWidget);
    expect(find.text('Medium detail'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Accent: 2'), findsOneWidget);
    expect(find.text('Follow Design'), findsOneWidget);
    final picker = find.ancestor(
      of: find.text('Accent color palette'),
      matching: find.byType(ListTile),
    );
    expect(tester.widget<ListTile>(picker.first).enabled, isFalse);
    expect(accentPalettes(false), isNot(contains(ravePalette)));
    await tester.tap(find.byType(DropdownButton<IridescentLogo>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Classic shape').last);
    await tester.pumpAndSettle();
    expect(iridescentAppearance.value.logo, IridescentLogo.low);
    await tester.ensureVisible(find.text('Custom Accent'));
    await tester.tap(find.text('Custom Accent'));
    await tester.pumpAndSettle();
    expect(iridescentAppearance.value.custom, isTrue);
    expect(find.text('Tranquility'), findsOneWidget);
    await tester.ensureVisible(find.text('Skateland Glow Skate Night Accent'));
    await tester.tap(find.text('Skateland Glow Skate Night Accent'));
    await tester.pumpAndSettle();
    expect(
      accentPalettes(iridescentAppearance.value.rave),
      contains(ravePalette),
    );
    await saveIridescentAppearance(
      iridescentAppearance.value.copyWith(palette: ravePalette),
    );
    await setRaveEnabled(false);
    await tester.pumpAndSettle();
    expect(iridescentAppearance.value.palette, 'Tranquility');
    expect(tester.takeException(), isNull);
  });
}

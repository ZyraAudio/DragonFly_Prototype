import 'package:butterfly/widgets/iridescent_brand.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('normal accent follows design or the custom palette', () {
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

  test('rave is independent, opt-in, and respects zero and high contrast', () {
    final theme = ThemeData.dark();
    const normal = IridescentAppearance(
      custom: true,
      palette: 'Harmony',
      accent: 24,
    );
    final unlocked = normal.copyWith(rave: true);
    final active = unlocked.copyWith(raveActive: true);
    expect(accentPalettes(), isNot(contains(ravePalette)));
    expect(resolveAccent(unlocked, theme.colorScheme), calmPalettes['Harmony']);
    expect(resolveAccent(active, theme.colorScheme), neonColors);
    expect(
      resolveNormalAccent(active, theme.colorScheme),
      calmPalettes['Harmony'],
    );
    expect(
      resolveAccent(active.copyWith(raveActive: false), theme.colorScheme),
      calmPalettes['Harmony'],
    );
    expect(
      resolveAccent(active.copyWith(rave: false), theme.colorScheme),
      calmPalettes['Harmony'],
    );
    expect(
      resolveAccent(
        const IridescentAppearance(rave: true, raveActive: true),
        theme.colorScheme,
      ),
      neonColors,
    );
    final border =
        withIridescentAccent(theme, active, false).cardTheme.shape
            as IridescentAccentBorder;
    expect(border.rave, isTrue);
    expect(border.strength, 1);
    expect(border.scale(0.5).rave, isTrue);
    expect(
      withIridescentAccent(theme, active.copyWith(accent: 0), false),
      same(theme),
    );
    expect(withIridescentAccent(theme, active, true), same(theme));
  });

  test(
    'unlock, activation and normal selection persist independently',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await loadIridescentAppearance(prefs);
      await saveIridescentAppearance(
        const IridescentAppearance(
          custom: true,
          palette: 'Serenity',
          accent: 17,
        ),
      );
      await setRaveActive(true);
      expect(iridescentAppearance.value.isRaving, isFalse);
      await setRaveEnabled(true);
      expect(iridescentAppearance.value.isRaving, isFalse);
      await setRaveActive(true);
      await loadIridescentAppearance(prefs);
      expect(iridescentAppearance.value.isRaving, isTrue);
      expect(iridescentAppearance.value.palette, 'Serenity');
      expect(iridescentAppearance.value.accent, 17);
      await setRaveActive(false);
      expect(iridescentAppearance.value.rave, isTrue);
      expect(iridescentAppearance.value.palette, 'Serenity');
      await setRaveActive(true);
      await setRaveEnabled(false);
      await setRaveEnabled(true);
      expect(iridescentAppearance.value.isRaving, isFalse);
      expect(iridescentAppearance.value.palette, 'Serenity');
    },
  );

  test('legacy neon palette migrates to the separate override', () async {
    SharedPreferences.setMockInitialValues({
      'dragonfly_rave': true,
      'dragonfly_custom_accent': true,
      'dragonfly_accent_palette': ravePalette,
    });
    await loadIridescentAppearance(await SharedPreferences.getInstance());
    expect(iridescentAppearance.value.isRaving, isTrue);
    expect(iridescentAppearance.value.palette, 'Tranquility');
  });

  testWidgets('appearance controls unlock and restore the regular palette', (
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
    final activate = find.byKey(const ValueKey('skateland-activate'));
    final unlock = find.byKey(const ValueKey('skateland-unlock'));
    final overridden = find.byKey(
      const ValueKey('skateland-overridden-palette'),
    );
    expect(activate, findsNothing);
    await tester.ensureVisible(unlock);
    await tester.tap(unlock);
    await tester.pumpAndSettle();
    expect(activate, findsOneWidget);
    expect(iridescentAppearance.value.isRaving, isFalse);
    await tester.ensureVisible(activate);
    await tester.tap(activate);
    await tester.pumpAndSettle();
    expect(iridescentAppearance.value.isRaving, isTrue);
    expect(overridden, findsOneWidget);
    expect(tester.widget<ListTile>(overridden).enabled, isFalse);
    await tester.ensureVisible(activate);
    await tester.tap(activate);
    await tester.pumpAndSettle();
    expect(iridescentAppearance.value.isRaving, isFalse);
    expect(overridden, findsNothing);
    expect(find.text('Follow Design'), findsOneWidget);
    await tester.ensureVisible(unlock);
    await tester.tap(unlock);
    await tester.pumpAndSettle();
    expect(activate, findsNothing);
    expect(tester.takeException(), isNull);
  });
}

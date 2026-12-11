import 'package:butterfly/widgets/iridescent_brand.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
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
            child: IridescentAppearanceSettings(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Dragonfly design'), findsOneWidget);
    expect(find.text('Medium detail'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    await tester.tap(find.byType(DropdownButton<IridescentLogo>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Classic shape').last);
    await tester.pumpAndSettle();
    expect(iridescentAppearance.value.logo, IridescentLogo.low);
    expect(tester.takeException(), isNull);
  });
}

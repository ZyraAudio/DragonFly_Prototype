import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/src/generated/i18n/app_localizations.dart';
import 'package:butterfly/widgets/editor_dock_layout.dart';
import 'package:butterfly/widgets/editor_layout_menu.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'drawing workspace sets dock positions and preserves preferences',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      await cubit.changeScreenModifier(ScreenModifierMode.eraser);
      await cubit.applyDrawingWorkspace();
      final settings = ButterflySettings.fromPrefs(prefs);
      expect(
        settings.editorDockOverride(EditorLayoutPanel.navigator),
        EditorDockPosition.right,
      );
      expect(
        settings.editorDockOverride(EditorLayoutPanel.options),
        EditorDockPosition.left,
      );
      expect(
        settings.editorDockOverride(EditorLayoutPanel.tools),
        EditorDockPosition.top,
      );
      expect(settings.compactToolSelector, isTrue);
      expect(settings.screenModifierMode, ScreenModifierMode.eraser);
      await cubit.resetFlags();
      expect(cubit.state.compactToolSelector, isTrue);
      await cubit.changeCompactToolSelector(false);
      expect(ButterflySettings.fromPrefs(prefs).compactToolSelector, isFalse);
      expect(
        cubit.state.editorDockOverride(EditorLayoutPanel.navigator),
        EditorDockPosition.right,
      );
      await cubit.restoreOriginalWorkspace();
      expect(cubit.state.usesEditorDocking, isFalse);
      expect(cubit.state.compactToolSelector, isFalse);
      expect(cubit.state.screenModifierMode, ScreenModifierMode.eraser);
    },
  );

  test(
    'each panel saves all eight positions without changing the others',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      final expected = <EditorLayoutPanel, EditorDockPosition>{};
      for (final panel in EditorLayoutPanel.values) {
        for (final position in EditorDockPosition.values) {
          await cubit.changeEditorDock(panel, position);
          expected[panel] = position;
          for (final entry in expected.entries) {
            expect(cubit.state.editorDockOverride(entry.key), entry.value);
            expect(
              ButterflySettings.fromPrefs(prefs).editorDockOverride(entry.key),
              entry.value,
            );
          }
        }
      }
      await cubit.resetFlags();
      expect(cubit.state.usesEditorDocking, isTrue);
      await cubit.changeOptionsPanelPosition(OptionsPanelPosition.top);
      expect(cubit.state.editorDockOverride(EditorLayoutPanel.options), isNull);
      expect(
        cubit.state.editorDockOverride(EditorLayoutPanel.tools),
        EditorDockPosition.bottomRight,
      );
      for (final panel in EditorLayoutPanel.values) {
        await cubit.changeEditorDock(panel, null);
      }
      expect(cubit.state.usesEditorDocking, isFalse);
    },
  );

  testWidgets(
    'local move menu lists all eight positions and saves the selection',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = SettingsCubit(prefs);
      addTearDown(cubit.close);
      await tester.pumpWidget(
        BlocProvider<SettingsCubit>.value(
          value: cubit,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: Center(
                child: EditorLayoutMenu(panel: EditorLayoutPanel.options),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Move options bar'));
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(EditorLayoutMenu));
      for (final position in EditorDockPosition.values) {
        expect(find.text(position.getLocalizedName(context)), findsOneWidget);
      }
      await tester.tap(
        find.text(EditorDockPosition.bottomRight.getLocalizedName(context)),
      );
      await tester.pumpAndSettle();
      expect(
        cubit.state.editorDockOverride(EditorLayoutPanel.options),
        EditorDockPosition.bottomRight,
      );
      expect(
        ButterflySettings.fromPrefs(prefs)
            .editorDockOverride(EditorLayoutPanel.options),
        EditorDockPosition.bottomRight,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('eight docks do not overlap or intercept an empty canvas', (
    tester,
  ) async {
    var canvasTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => canvasTaps++,
                ),
              ),
              Positioned.fill(
                child: EditorDockLayout(
                  groups: {
                    for (final position in EditorDockPosition.values)
                      position: [
                        SizedBox(
                          key: ValueKey(position),
                          width: 100,
                          height: 60,
                        ),
                      ],
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final rects = [
      for (final position in EditorDockPosition.values)
        tester.getRect(find.byKey(ValueKey(position))),
    ];
    for (var i = 0; i < rects.length; i++) {
      for (var j = i + 1; j < rects.length; j++) {
        expect(rects[i].overlaps(rects[j]), isFalse);
      }
    }
    await tester.tapAt(const Offset(400, 300));
    expect(canvasTaps, 1);
    expect(tester.takeException(), isNull);
  });
}

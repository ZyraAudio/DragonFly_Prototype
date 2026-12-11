import 'package:butterfly/cubits/settings.dart';
import 'package:butterfly/views/screen_modifier_button.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('modifier mode persists separately from experiments', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = SettingsCubit(prefs);
    addTearDown(cubit.close);
    expect(cubit.state.screenModifierMode, ScreenModifierMode.off);
    for (final mode in ScreenModifierMode.values) {
      await cubit.changeScreenModifier(mode);
      expect(ButterflySettings.fromPrefs(prefs).screenModifierMode, mode);
      await cubit.resetFlags();
      expect(cubit.state.screenModifierMode, mode);
    }
    final configured = EraserTool(strokeWidth: 23);
    expect(ScreenModifierMode.eraser.resolveTool([configured]), configured);
    expect(ScreenModifierMode.pan.resolveTool([]), isA<HandTool>());
    expect(ScreenModifierMode.lasso.resolveTool([]), isA<SelectTool>());
    expect(ScreenModifierMode.off.resolveTool([]), isNull);
  });

  testWidgets('hold survives unrelated pointer and releases on cancel', (
    tester,
  ) async {
    var held = 0;
    var released = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: HoldModifierControl(
              icon: const Icon(Icons.edit),
              label: 'Hold: eraser',
              onHold: () => held++,
              onRelease: () => released++,
            ),
          ),
        ),
      ),
    );
    final center = tester.getCenter(find.byType(HoldModifierControl));
    final finger = await tester.startGesture(center, pointer: 1);
    await tester.pump();
    expect(held, 1);
    final second = await tester.startGesture(
      center + const Offset(100, 0),
      pointer: 2,
    );
    await second.up();
    expect(released, 0);
    await finger.cancel();
    await tester.pump();
    expect(released, 1);
    final another = await tester.startGesture(center, pointer: 3);
    await tester.pump();
    expect(held, 2);
    await another.up();
    await tester.pump();
    expect(released, 2);
    expect(tester.takeException(), isNull);
  });
}

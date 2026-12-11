import 'package:butterfly/widgets/reflection_check_in.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('optional check-in choices return editable descriptors', (
    tester,
  ) async {
    Map<String, String>? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showDialog<Map<String, String>>(
                  context: context,
                  builder: (_) => const ReflectionCheckInDialog(),
                );
              },
              child: const Text('Start'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calm'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Steady'));
    await tester.tap(find.text('Steady'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Creative time'));
    await tester.tap(find.text('Creative time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open canvas'));
    await tester.pumpAndSettle();
    expect(result, {
      'How I feel': 'Calm',
      'My energy and activities': 'Energy: Steady\n\nActivities: Creative time',
    });
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open canvas'));
    await tester.pumpAndSettle();
    expect(result, isEmpty);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });
}

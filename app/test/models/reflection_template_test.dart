import 'package:butterfly/models/reflection_template.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_leap/material_leap.dart' show SRGBColor;
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'check-in descriptors serialize as separate editable note elements',
    () async {
      final template = await ReflectionTemplate.dailyCheckIn.create(
        dark: false,
        initialEntries: {
          'How I feel': 'Calm, unsure',
          'My energy and activities': 'Energy: Steady',
          'Unknown section': 'Do not insert',
          'What might help': '   ',
        },
      );
      final reopened = NoteData.fromData(
        template.createDocument(name: 'Fictional check-in').exportAsBytes(),
      );
      final elements = reopened.getPage()!.content.whereType<MarkdownElement>();
      expect(elements, hasLength(6));
      expect(
        elements.map((e) => e.text),
        containsAll(['How I feel', 'Calm, unsure', 'Energy: Steady']),
      );
      expect(elements.map((e) => e.text), isNot(contains('Do not insert')));
      expect(elements.map((e) => e.id).toSet(), hasLength(6));
    },
  );

  for (final layout in ReflectionTemplate.values) {
    for (final dark in [false, true]) {
      test(
        '${layout.title} uses editable standard note elements (dark: $dark)',
        () async {
          final template = await layout.create(dark: dark);
          expect(template.getMetadata()?.type, NoteFileType.template);
          expect(template.getMetadata()?.name, layout.title);
          final document = template.createDocument(name: 'Fictional test');
          final reopened = NoteData.fromData(document.exportAsBytes());
          expect(reopened.getMetadata()?.type, NoteFileType.document);
          expect(reopened.name, 'Fictional test');
          final page = reopened.getPage()!;
          expect(page.areas.map((a) => a.name), layout.sections);
          expect(page.content.whereType<ShapeElement>(), hasLength(4));
          expect(page.layers.map((layer) => layer.name), [
            'Section outlines',
            'Section headings',
            'My notes',
          ]);
          expect(page.layers.last.content, isEmpty);
          expect(
            page.areas.every((a) => a.position.x >= 120 && a.position.y >= 120),
            isTrue,
          );
          final headings = page.content.whereType<MarkdownElement>().toList();
          expect(headings.map((e) => e.text), layout.sections);
          expect(
            headings.every(
              (e) => e.foreground == (dark ? SRGBColor.white : SRGBColor.black),
            ),
            isTrue,
          );
          expect(page.backgrounds, hasLength(1));
          expect(reopened.getInfo()?.tools, isNotEmpty);
          expect(headings.map((e) => e.id).toSet(), hasLength(headings.length));
        },
      );
    }
  }
}

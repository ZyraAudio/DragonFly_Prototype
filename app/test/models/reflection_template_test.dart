import 'package:butterfly/models/reflection_template.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_leap/material_leap.dart' show SRGBColor;
import 'package:flutter_test/flutter_test.dart';

void main() {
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

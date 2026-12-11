import 'dart:math';

import 'package:butterfly/models/defaults.dart';
import 'package:butterfly_api/butterfly_api.dart';
import 'package:material_leap/material_leap.dart' show SRGBColor;

/// Optional, general-purpose writing and planning layouts.
enum ReflectionTemplate {
  dailyJournal('Daily journal', 'Make space for the day.', [
    'Date and context',
    'What happened?',
    'Thoughts and observations',
    'What comes next?',
  ]),
  thoughtMap('Thought map', 'Organize an idea into smaller parts.', [
    'Main idea',
    'Related thoughts',
    'Open questions',
    'Possible next steps',
  ]),
  weeklyReflection('Weekly reflection', 'Look back and plan ahead.', [
    'Highlights',
    'Challenges',
    'What helped?',
    'Looking ahead',
  ]);

  final String title;
  final String description;
  final List<String> sections;

  const ReflectionTemplate(this.title, this.description, this.sections);

  Future<NoteData> create({required bool dark}) async {
    final background = Background.texture(
      texture: (dark ? PatternTemplate.plainDark : PatternTemplate.plain)
          .create(),
    );
    final foreground = dark ? SRGBColor.white : SRGBColor.black;
    final template = await DocumentDefaults.createTemplate(
      name: title,
      backgrounds: [background],
    );
    final page = template.getPage() ?? DocumentPage(backgrounds: [background]);
    final areas = <Area>[];
    final headings = <PadElement>[];
    for (final (index, section) in sections.indexed) {
      final x = (index % 2) * 500.0 + 24;
      final y = (index ~/ 2) * 320.0 + 24;
      areas.add(
        Area(name: section, width: 476, height: 296, position: Point(x, y)),
      );
      headings.add(
        MarkdownElement(
          id: createUniqueId(),
          position: Point(x + 20, y + 20),
          text: section,
          scale: 2,
          foreground: foreground,
        ),
      );
    }
    return template
        .setPage(
          page.copyWith(
            areas: areas,
            layers: [DocumentLayer(id: createUniqueId(), content: headings)],
          ),
        )
        .$1;
  }
}

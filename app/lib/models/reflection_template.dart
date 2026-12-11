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
  ]),
  dailyCheckIn('Daily check-in', 'A few words about today.', [
    'How I feel',
    'My energy and activities',
    'What is on my mind',
    'What might help',
  ]),
  smallSteps('Small steps', 'Make room for manageable goals.', [
    'What matters to me',
    'One small step',
    'Support or resources',
    'Notes and progress',
  ]),
  sessionNotes('Conversation notes', 'Prepare topics for a conversation.', [
    'Things I want to discuss',
    'Questions to ask',
    'Things I want to remember',
    'Next steps',
  ]);

  final String title;
  final String description;
  final List<String> sections;

  const ReflectionTemplate(this.title, this.description, this.sections);

  Future<NoteData> create({
    required bool dark,
    Map<String, String> initialEntries = const {},
  }) async {
    final background = Background.texture(
      texture: (dark ? PatternTemplate.plainDark : PatternTemplate.plain)
          .create(),
    );
    final foreground = dark ? SRGBColor.white : SRGBColor.black;
    final outline = dark
        ? const SRGBColor(0xFF535663)
        : const SRGBColor(0xFFC6C4CD);
    final template = await DocumentDefaults.createTemplate(
      name: title,
      backgrounds: [background],
    );
    final page = template.getPage() ?? DocumentPage(backgrounds: [background]);
    final areas = <Area>[];
    final boundaries = <PadElement>[];
    final headings = <PadElement>[];
    final entries = <PadElement>[];
    for (final (index, section) in sections.indexed) {
      // Leave space for the editor's header and side controls at 100% zoom.
      final x = (index % 2) * 500.0 + 120;
      final y = (index ~/ 2) * 320.0 + 120;
      areas.add(
        Area(name: section, width: 476, height: 296, position: Point(x, y)),
      );
      boundaries.add(
        ShapeElement(
          id: createUniqueId(),
          firstPosition: Point(x, y),
          secondPosition: Point(x + 476, y + 296),
          property: ShapeProperty(
            strokeWidth: 2,
            paint: ElementPaint.solid(color: outline),
            shape: const RectangleShape(
              topLeftCornerRadius: 12,
              topRightCornerRadius: 12,
              bottomLeftCornerRadius: 12,
              bottomRightCornerRadius: 12,
            ),
          ),
        ),
      );
      headings.add(
        MarkdownElement(
          id: createUniqueId(),
          position: Point(x + 20, y + 20),
          text: section,
          scale: 2,
          constraint: const ElementConstraint(size: 436),
          foreground: foreground,
        ),
      );
      final entry = initialEntries[section]?.trim();
      if (entry != null && entry.isNotEmpty) {
        entries.add(
          MarkdownElement(
            id: createUniqueId(),
            position: Point(x + 20, y + 82),
            text: entry,
            scale: 1.4,
            constraint: const ElementConstraint(size: 436),
            foreground: foreground,
          ),
        );
      }
    }
    return template
        .setPage(
          page.copyWith(
            areas: areas,
            layers: [
              DocumentLayer(
                id: createUniqueId(),
                name: 'Section outlines',
                content: boundaries,
              ),
              DocumentLayer(
                id: createUniqueId(),
                name: 'Section headings',
                content: headings,
              ),
              DocumentLayer(
                id: createUniqueId(),
                name: 'My notes',
                content: entries,
              ),
            ],
          ),
        )
        .$1;
  }
}

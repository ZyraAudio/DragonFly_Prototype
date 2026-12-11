import 'package:material_ui/material_ui.dart';

/// Optional descriptors, not a scored assessment. The result is returned to
/// the caller only when the person explicitly chooses to open a note.
class ReflectionCheckInDialog extends StatefulWidget {
  const ReflectionCheckInDialog({super.key});

  @override
  State<ReflectionCheckInDialog> createState() =>
      _ReflectionCheckInDialogState();
}

class _ReflectionCheckInDialogState extends State<ReflectionCheckInDialog> {
  static const _feelings = [
    'Calm',
    'Content',
    'Hopeful',
    'Tired',
    'Worried',
    'Sad',
    'Frustrated',
    'Overwhelmed',
    'Mixed',
    'Unsure',
  ];
  static const _energyLevels = ['Low', 'Steady', 'High', 'Variable'];
  static const _activities = [
    'Rest',
    'Work or study',
    'Movement',
    'Social time',
    'Time outdoors',
    'Creative time',
    'Other',
  ];
  final _selectedFeelings = <String>{};
  final _selectedActivities = <String>{};
  String? _energy;

  Widget _choices(List<String> choices, Set<String> selected) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final choice in choices)
        FilterChip(
          label: Text(choice),
          selected: selected.contains(choice),
          onSelected: (value) => setState(() {
            if (value) {
              selected.add(choice);
            } else {
              selected.remove(choice);
            }
          }),
        ),
    ],
  );

  Map<String, String> _entries() => {
    if (_selectedFeelings.isNotEmpty)
      'How I feel': _feelings.where(_selectedFeelings.contains).join(', '),
    if (_energy != null || _selectedActivities.isNotEmpty)
      'My energy and activities': [
        if (_energy != null) 'Energy: $_energy',
        if (_selectedActivities.isNotEmpty)
          'Activities: ${_activities.where(_selectedActivities.contains).join(', ')}',
      ].join('\n\n'),
  };

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Daily check-in'),
    scrollable: true,
    content: SizedBox(
      width: 420,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Everything is optional. Prototype: use fictional entries only.',
          ),
          const SizedBox(height: 16),
          Text('How I feel', style: Theme.of(context).textTheme.titleMedium),
          _choices(_feelings, _selectedFeelings),
          const SizedBox(height: 16),
          Text('Energy', style: Theme.of(context).textTheme.titleMedium),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final level in _energyLevels)
                ChoiceChip(
                  label: Text(level),
                  selected: _energy == level,
                  onSelected: (value) => setState(() {
                    _energy = value ? level : null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Activities', style: Theme.of(context).textTheme.titleMedium),
          _choices(_activities, _selectedActivities),
          const SizedBox(height: 12),
          const Text(
            'Your selections become editable text on a new canvas. Nothing is scored or submitted.',
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_entries()),
        child: const Text('Open canvas'),
      ),
    ],
  );
}

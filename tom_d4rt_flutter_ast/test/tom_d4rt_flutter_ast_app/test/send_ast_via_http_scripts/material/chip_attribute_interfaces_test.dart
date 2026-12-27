// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ChipAttributes, DeletableChipAttributes,
// SelectableChipAttributes, CheckmarkableChipAttributes,
// DisabledChipAttributes, ChipAnimationStyle (material).
//
// The chip attribute classes are interfaces: an InputChip implements all of
// them, and each exposes one aspect of a chip (its label, its delete button,
// its selection, its checkmark, whether it is enabled). ChipAnimationStyle
// sets the durations of a chip's animations. The script reads one InputChip
// through each interface and the animation style it carries, and returns the
// chip.
import 'package:material_ui/material_ui.dart';

dynamic build(BuildContext context) {
  print('=== ChipAnimationStyle ===');
  final animations = ChipAnimationStyle(
    selectAnimation: AnimationStyle(
      duration: const Duration(milliseconds: 150),
    ),
    deleteDrawerAnimation: AnimationStyle(
      duration: const Duration(milliseconds: 90),
    ),
  );
  print('select duration: ${animations.selectAnimation?.duration}');
  print(
    'delete drawer duration: '
    '${animations.deleteDrawerAnimation?.duration}',
  );
  print('enable animation unset: ${animations.enableAnimation == null}');

  final chip = InputChip(
    label: const Text('flutter'),
    selected: true,
    showCheckmark: false,
    onSelected: (bool value) {},
    onDeleted: () {},
    deleteIcon: const Icon(Icons.close),
    chipAnimationStyle: animations,
  );

  print('=== ChipAttributes ===');
  final ChipAttributes attributes = chip;
  print('label is Text: ${attributes.label is Text}');
  print(
    'chipAnimationStyle kept: '
    '${identical(attributes.chipAnimationStyle, animations)}',
  );

  print('=== DeletableChipAttributes ===');
  final DeletableChipAttributes deletable = chip;
  print(
    'deletable: ${deletable.onDeleted != null}, '
    'icon: ${deletable.deleteIcon is Icon}',
  );

  print('=== SelectableChipAttributes ===');
  final SelectableChipAttributes selectable = chip;
  print('selected: ${selectable.selected}');

  print('=== CheckmarkableChipAttributes ===');
  final CheckmarkableChipAttributes checkmarkable = chip;
  print('showCheckmark: ${checkmarkable.showCheckmark}');

  print('=== DisabledChipAttributes ===');
  final DisabledChipAttributes enabled = chip;
  final DisabledChipAttributes disabled = const InputChip(
    label: Text('off'),
    isEnabled: false,
  );
  print(
    'isEnabled: ${enabled.isEnabled}, disabled chip: ${disabled.isEnabled}',
  );

  return Material(child: Center(child: chip));
}

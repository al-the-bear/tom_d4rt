// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: BaseSliderTrackShape, BaseRangeSliderTrackShape,
// SliderTickMarkShape, RangeSliderTickMarkShape, RangeSliderThumbShape
// (material).
//
// A slider's look comes from shapes: the track shapes mix in
// BaseSliderTrackShape / BaseRangeSliderTrackShape, which place the track
// inside the slider's box leaving room for the thumb and its overlay; tick
// mark and thumb shapes report the size they paint. The script asks the round
// shapes for their sizes and the track shapes for their rectangles in a laid
// out box, and returns a Slider and a RangeSlider under the same theme.
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

dynamic build(BuildContext context) {
  final theme = SliderThemeData(
    trackHeight: 4,
    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
    rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 10),
    overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
  );
  final box = RenderConstrainedBox(
    additionalConstraints: BoxConstraints.tight(const Size(200, 48)),
  )..layout(const BoxConstraints(), parentUsesSize: true);

  print('=== BaseSliderTrackShape ===');
  const track = RoundedRectSliderTrackShape();
  print('track is BaseSliderTrackShape: ${track is BaseSliderTrackShape}');
  print(
    'track rect: ${track.getPreferredRect(parentBox: box, sliderTheme: theme)}',
  );

  print('=== BaseRangeSliderTrackShape ===');
  const rangeTrack = RoundedRectRangeSliderTrackShape();
  print(
    'range track is BaseRangeSliderTrackShape: '
    '${rangeTrack is BaseRangeSliderTrackShape}',
  );
  print(
    'range track rect: '
    '${rangeTrack.getPreferredRect(parentBox: box, sliderTheme: theme)}',
  );

  print('=== SliderTickMarkShape ===');
  const SliderTickMarkShape tick = RoundSliderTickMarkShape(tickMarkRadius: 3);
  print(
    'tick size: ${tick.getPreferredSize(sliderTheme: theme, isEnabled: true)}',
  );

  print('=== RangeSliderTickMarkShape ===');
  const RangeSliderTickMarkShape rangeTick = RoundRangeSliderTickMarkShape(
    tickMarkRadius: 2,
  );
  print(
    'range tick size: '
    '${rangeTick.getPreferredSize(sliderTheme: theme, isEnabled: true)}',
  );

  print('=== RangeSliderThumbShape ===');
  const RangeSliderThumbShape thumb = RoundRangeSliderThumbShape(
    enabledThumbRadius: 10,
  );
  print('range thumb size: ${thumb.getPreferredSize(true, false)}');

  return Material(
    child: SliderTheme(
      data: theme,
      child: SizedBox(
        width: 240,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Slider(value: 0.5, onChanged: (double value) {}),
            RangeSlider(
              values: const RangeValues(0.2, 0.8),
              onChanged: (RangeValues values) {},
            ),
          ],
        ),
      ),
    ),
  );
}

// RGB sliders panel for the color_picker_studio sample.
//
// Three independent `Slider`s (R / G / B), each labelled with the
// current integer channel value. Slider keys are stable
// (`Key('slider-r')` etc.) so tests can drive them without depending
// on label text. Changes are dispatched through a single
// `ValueChanged<Color>` callback owned by the parent — this panel is
// stateless and never owns the colour itself.
import 'package:material_ui/material_ui.dart';

import 'color_model.dart';

class RgbPanel extends StatelessWidget {
  final Color color;
  final ValueChanged<Color> onChanged;

  const RgbPanel({
    super.key,
    required this.color,
    required this.onChanged,
  });

  Color _withR(int r) => Color.fromARGB(0xFF, r, green8(color), blue8(color));
  Color _withG(int g) => Color.fromARGB(0xFF, red8(color), g, blue8(color));
  Color _withB(int b) => Color.fromARGB(0xFF, red8(color), green8(color), b);

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('rgb-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('R ${red8(color)}', key: const Key('rgb-r-label')),
        Slider(
          key: const Key('slider-r'),
          min: 0.0,
          max: 255.0,
          divisions: 255,
          value: red8(color).toDouble(),
          onChanged: (double v) => onChanged(_withR(v.round())),
        ),
        Text('G ${green8(color)}', key: const Key('rgb-g-label')),
        Slider(
          key: const Key('slider-g'),
          min: 0.0,
          max: 255.0,
          divisions: 255,
          value: green8(color).toDouble(),
          onChanged: (double v) => onChanged(_withG(v.round())),
        ),
        Text('B ${blue8(color)}', key: const Key('rgb-b-label')),
        Slider(
          key: const Key('slider-b'),
          min: 0.0,
          max: 255.0,
          divisions: 255,
          value: blue8(color).toDouble(),
          onChanged: (double v) => onChanged(_withB(v.round())),
        ),
      ],
    );
  }
}

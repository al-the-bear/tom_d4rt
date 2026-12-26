// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ImplicitlyAnimatedWidget, ImplicitlyAnimatedWidgetState,
// TickerMode (widgets).
//
// AnimatedOpacity is an ImplicitlyAnimatedWidget: its state, an
// ImplicitlyAnimatedWidgetState, drives the animation towards the new value.
// TickerMode switches tickers below it off. The script reads the widget's
// configuration in build; below a TickerMode that is off, a Builder
// reads the mode, and a Builder inside an AnimatedOpacity finds the
// ImplicitlyAnimatedWidgetState above it and reads its widget and
// animation. Output printed there is not captured, so a wrong value throws.
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== ImplicitlyAnimatedWidget ===');
  const fade = AnimatedOpacity(
    opacity: 0.5,
    duration: Duration(milliseconds: 300),
    curve: Curves.easeIn,
    child: SizedBox(),
  );
  print(
    'AnimatedOpacity is ImplicitlyAnimatedWidget: '
    '${fade is ImplicitlyAnimatedWidget}',
  );
  final ImplicitlyAnimatedWidget implicit = fade;
  print('duration: ${implicit.duration}');
  print('curve: ${implicit.curve}');

  print('=== ImplicitlyAnimatedWidgetState ===');
  print('=== TickerMode ===');
  print('checked in the Builders below');

  return TickerMode(
    enabled: false,
    child: Builder(
      builder: (outer) {
        final mode = TickerMode.valuesOf(outer);
        if (mode.enabled || TickerMode.getValuesNotifier(outer).value.enabled) {
          throw StateError('TickerMode is on below TickerMode(enabled: false)');
        }
        return AnimatedOpacity(
          opacity: 0.5,
          duration: const Duration(milliseconds: 300),
          child: Builder(
            builder: (inner) {
              ImplicitlyAnimatedWidgetState? state;
              inner.visitAncestorElements((element) {
                if (element is StatefulElement &&
                    element.state is ImplicitlyAnimatedWidgetState) {
                  state = element.state as ImplicitlyAnimatedWidgetState;
                  return false;
                }
                return true;
              });
              if (state == null) {
                throw StateError('no ImplicitlyAnimatedWidgetState above');
              }
              if (state!.widget.duration != const Duration(milliseconds: 300)) {
                throw StateError('state widget: ${state!.widget.duration}');
              }
              if (state!.animation.value != 0.0 &&
                  state!.animation.value != 1.0) {
                throw StateError('animation: ${state!.animation.value}');
              }
              return const Text('fading');
            },
          ),
        );
      },
    ),
  );
}

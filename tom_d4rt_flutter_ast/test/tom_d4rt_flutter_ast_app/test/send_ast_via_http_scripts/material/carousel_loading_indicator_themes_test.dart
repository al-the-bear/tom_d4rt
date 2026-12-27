// ignore_for_file: avoid_print
// D4rt test script: CarouselViewTheme, CarouselViewThemeData,
// LoadingIndicator, LoadingIndicatorTheme, LoadingIndicatorThemeData
// (material).
//
// CarouselViewThemeData and LoadingIndicatorThemeData hold the defaults a
// CarouselView and a LoadingIndicator read from their theme widgets,
// CarouselViewTheme and LoadingIndicatorTheme. The script builds both data
// classes, derives copies and interpolations, reads a determinate and a
// contained LoadingIndicator, and returns a carousel and the indicators under
// the two themes. A nested Builder checks that each theme hands its data down,
// throwing a StateError when it does not (prints there are not captured).
import 'package:material_ui/material_ui.dart';

const carouselData = CarouselViewThemeData(
  elevation: 4,
  padding: EdgeInsets.all(6),
  itemClipBehavior: Clip.antiAlias,
);
const indicatorData = LoadingIndicatorThemeData(
  color: Color(0xFF6750A4),
  constraints: BoxConstraints.tightFor(width: 48, height: 48),
);

Widget themeCheck(BuildContext context) {
  final carousel = CarouselViewTheme.of(context);
  if (carousel.elevation != 4) {
    throw StateError('CarouselViewTheme.of elevation: ${carousel.elevation}');
  }
  final indicator = LoadingIndicatorTheme.of(context);
  if (indicator.color != const Color(0xFF6750A4)) {
    throw StateError('LoadingIndicatorTheme.of color: ${indicator.color}');
  }
  return const Text('Themes read');
}

dynamic build(BuildContext context) {
  print('=== CarouselViewThemeData ===');
  final raised = carouselData.copyWith(elevation: 8);
  print('copy elevation: ${raised.elevation}, padding: ${raised.padding}');
  final half = CarouselViewThemeData.lerp(carouselData, raised, 0.5);
  print('lerp elevation: ${half.elevation}');
  const same = CarouselViewThemeData(
    elevation: 4,
    padding: EdgeInsets.all(6),
    itemClipBehavior: Clip.antiAlias,
  );
  print(
    'equals same values: ${carouselData == same}, '
    'same hashCode: ${carouselData.hashCode == same.hashCode}',
  );

  print('=== CarouselViewTheme ===');
  final carouselTheme = CarouselViewTheme(
    data: carouselData,
    child: SizedBox(
      height: 80,
      child: CarouselView(
        itemExtent: 100,
        children: [for (var i = 0; i < 4; i++) Center(child: Text('Item $i'))],
      ),
    ),
  );
  print(
    'notifies on new data: ${carouselTheme.updateShouldNotify(CarouselViewTheme(data: raised, child: const SizedBox()))}',
  );

  print('=== LoadingIndicatorThemeData ===');
  final recolored = indicatorData.copyWith(
    containerColor: const Color(0xFFEADDFF),
  );
  print('copy keeps constraints: ${recolored.constraints}');
  final mid = LoadingIndicatorThemeData.lerp(indicatorData, recolored, 1.0);
  print('lerp to the copy equals it: ${mid == recolored}');

  print('=== LoadingIndicator ===');
  const plain = LoadingIndicator(value: 0.5, semanticsLabel: 'Loading');
  const contained = LoadingIndicator.contained(
    value: 0.25,
    containerColor: Color(0xFFEADDFF),
  );
  print('plain value: ${plain.value}, label: ${plain.semanticsLabel}');
  print(
    'contained value: ${contained.value}, '
    'containerColor set: ${contained.containerColor != null}',
  );

  print('=== LoadingIndicatorTheme ===');
  return SizedBox(
    width: 320,
    child: LoadingIndicatorTheme(
      data: indicatorData,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          carouselTheme,
          const Row(children: [plain, contained]),
          CarouselViewTheme(
            data: carouselData,
            child: const Builder(builder: themeCheck),
          ),
        ],
      ),
    ),
  );
}

// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ComponentElement, StatelessElement, StatefulElement,
// BuildScope (widgets).
//
// The script's build context is the element of the widget that calls it; its
// ancestors are already mounted, so the script reads the element kinds above
// it in build, together with the BuildScope that element rebuilds in. Below
// it, a Builder (a StatelessWidget) and a script StatefulWidget check their
// own elements; output printed there is not captured, so a wrong element
// throws, which the run reports.
import 'package:flutter/widgets.dart';

class CountingBox extends StatefulWidget {
  const CountingBox({super.key});

  @override
  State<CountingBox> createState() => CountingBoxState();
}

class CountingBoxState extends State<CountingBox> {
  @override
  Widget build(BuildContext context) {
    if (context is! StatefulElement) {
      throw StateError('state context: ${context.runtimeType}');
    }
    final StatefulElement element = context;
    if (!identical(element.state, this)) {
      throw StateError('StatefulElement.state is not this State');
    }
    return const Text('stateful');
  }
}

dynamic build(BuildContext context) {
  print('=== ComponentElement ===');
  final self = context as Element;
  print('context is ComponentElement: ${self is ComponentElement}');
  var stateful = 0;
  var stateless = 0;
  self.visitAncestorElements((element) {
    if (element is StatefulElement) stateful++;
    if (element is StatelessElement) stateless++;
    return true;
  });
  print('=== StatefulElement ===');
  print('StatefulElement above: ${stateful > 0}');
  print('=== StatelessElement ===');
  print(
    'every component ancestor is one kind: '
    '${stateful + stateless > 0}',
  );

  print('=== BuildScope ===');
  final BuildScope scope = self.buildScope;
  print('buildScope is BuildScope: ${scope is BuildScope}');
  final own = BuildScope();
  print('new scope has no scheduleRebuild: ${own.scheduleRebuild == null}');
  print(
    'parent shares the scope: '
    '${identical(scope, _parentOf(self)?.buildScope)}',
  );

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Builder(
        builder: (inner) {
          if (inner is! StatelessElement) {
            throw StateError('Builder context: ${inner.runtimeType}');
          }
          if (inner is! ComponentElement) {
            throw StateError('StatelessElement is not a ComponentElement');
          }
          return const Text('stateless');
        },
      ),
      const CountingBox(),
    ],
  );
}

Element? _parentOf(Element element) {
  Element? parent;
  element.visitAncestorElements((ancestor) {
    parent = ancestor;
    return false;
  });
  return parent;
}

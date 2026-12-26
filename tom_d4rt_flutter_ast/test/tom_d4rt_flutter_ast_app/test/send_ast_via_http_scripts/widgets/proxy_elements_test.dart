// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: InheritedElement, ProxyElement, ParentDataElement
// (widgets).
//
// An InheritedWidget such as Directionality mounts an InheritedElement, a kind
// of ProxyElement that hands its one child through and notifies dependents.
// The script finds the Directionality above its build context and reads its
// element. A ParentDataWidget such as Positioned mounts a ParentDataElement;
// a Builder below a Positioned finds it as its parent and checks it (output
// printed there is not captured, so a wrong element throws).
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== InheritedElement ===');
  Element? directionality;
  context.visitAncestorElements((element) {
    if (element.widget is Directionality) {
      directionality = element;
      return false;
    }
    return true;
  });
  final found = directionality!;
  print(
    'Directionality element is InheritedElement: '
    '${found is InheritedElement}',
  );
  final InheritedElement inherited = found as InheritedElement;
  print('inherited widget: ${inherited.widget is InheritedWidget}');

  print('=== ProxyElement ===');
  final ProxyElement proxy = inherited;
  print('InheritedElement is ProxyElement: ${proxy is ProxyElement}');
  print('proxy widget is ProxyWidget: ${proxy.widget is ProxyWidget}');

  print('=== ParentDataElement ===');
  print('checked in the Builder below Positioned');

  return SizedBox(
    width: 120,
    height: 60,
    child: Stack(
      children: [
        Positioned(
          left: 5,
          top: 5,
          child: Builder(
            builder: (inner) {
              Element? parent;
              inner.visitAncestorElements((element) {
                parent = element;
                return false;
              });
              if (parent is! ParentDataElement) {
                throw StateError('parent: ${parent.runtimeType}');
              }
              if (parent!.widget is! Positioned) {
                throw StateError('parent widget: ${parent!.widget}');
              }
              return const Text('positioned');
            },
          ),
        ),
      ],
    ),
  );
}

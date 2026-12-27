// RUNNER BUCKET: guard — the guards profile (buildkit.yaml)
// The hand-written proxies in d4rt_runtime_registrations.dart call a script
// override and accept its result only when it already is the native type
// (`if (raw is Size) return raw;`). tom_d4rt hands a value the script built
// (`const Size(100, 60)`) back as a BridgedInstance, so the check failed and
// the proxy fell back to the framework default without a word: a script
// SingleChildLayoutDelegate laid its box out at constraints.biggest and its
// child at Offset.zero, a script CustomClipper<Rect> clipped to the whole box.
// tom_d4rt_ast returns them native; this twin holds the same contract.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tom_ast_generator/tom_ast_generator.dart' show AstBundler;
import 'package:tom_d4rt_flutter_ast/tom_d4rt_flutter_ast.dart';

const _delegateScript = r'''
import 'package:flutter/rendering.dart';

class CenterIn100x60 extends SingleChildLayoutDelegate {
  @override
  Size getSize(BoxConstraints constraints) => const Size(100, 60);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(const Size(40, 20));

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      const Offset(30, 20);

  @override
  bool shouldRelayout(CenterIn100x60 oldDelegate) => false;
}

SingleChildLayoutDelegate main() => CenterIn100x60();
''';

const _clipperScript = r'''
import 'package:flutter/rendering.dart';

class FixedClip extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) => const Rect.fromLTWH(0, 0, 100, 80);

  @override
  bool shouldReclip(FixedClip oldClipper) => false;
}

CustomClipper<Rect> main() => FixedClip();
''';

Future<T> _run<T>(String script) async {
  final d4rt = FlutterD4rt();
  final bundle = await AstBundler(
    bridgedLibraries: d4rt.interpreter.bridgedLibraryUris,
  ).createFromSource(script);
  return d4rt.executeAsync<T>(bundle);
}

void main() {
  group('addtestext5: proxies unwrap a script-built return value', () {
    test('a script SingleChildLayoutDelegate decides size, child constraints '
        'and child position [2026-12-26]', () async {
      final delegate = await _run<SingleChildLayoutDelegate>(_delegateScript);
      final loose = BoxConstraints.loose(const Size(300, 300));
      expect(delegate.getSize(loose), const Size(100, 60));
      expect(
        delegate.getConstraintsForChild(loose),
        BoxConstraints.tight(const Size(40, 20)),
      );
      expect(
        delegate.getPositionForChild(const Size(100, 60), const Size(40, 20)),
        const Offset(30, 20),
      );
    });

    test(
      'a script CustomClipper<Rect> decides the clip [2026-12-26]',
      () async {
        final clipper = await _run<CustomClipper<Rect>>(_clipperScript);
        expect(
          clipper.getClip(const Size(200, 80)),
          const Rect.fromLTWH(0, 0, 100, 80),
        );
      },
    );
  });
}

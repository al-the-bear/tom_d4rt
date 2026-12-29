// Runs `checkBridgeFreshness` on the project in args[0] and prints one line
// per stale file, then `fresh: <true|false>`. A separate process, so the test
// can point it at a scratch tool cache and pub cache through the environment
// (TOM_TOOL_CACHE, PUB_CACHE), which an in-process call cannot change.
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

Future<void> main(List<String> args) async {
  final freshness = await checkBridgeFreshness(args.single);
  for (final error in freshness.errors) {
    print('error: $error');
  }
  for (final stale in freshness.stale) {
    print('stale: ${stale.path}');
  }
  print('fresh: ${freshness.errors.isEmpty && freshness.stale.isEmpty}');
}

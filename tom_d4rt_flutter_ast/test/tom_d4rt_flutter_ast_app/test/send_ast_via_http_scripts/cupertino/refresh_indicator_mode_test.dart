// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RefreshIndicatorMode (cupertino).
//
// RefreshIndicatorMode is the state of a CupertinoSliverRefreshControl as the
// user pulls: inactive, drag, armed, refresh, done. The script reads the
// enum, maps each mode to a label, builds the default indicator for one mode,
// and puts a refresh control at the top of a scroll view.
import 'package:cupertino_ui/cupertino_ui.dart';

String label(RefreshIndicatorMode mode) {
  switch (mode) {
    case RefreshIndicatorMode.inactive:
      return 'idle';
    case RefreshIndicatorMode.drag:
      return 'pulling';
    case RefreshIndicatorMode.armed:
      return 'release to refresh';
    case RefreshIndicatorMode.refresh:
      return 'refreshing';
    case RefreshIndicatorMode.done:
      return 'done';
  }
}

dynamic build(BuildContext context) {
  print('=== RefreshIndicatorMode ===');
  print('values: ${RefreshIndicatorMode.values.map((m) => m.name).toList()}');
  print('armed index: ${RefreshIndicatorMode.armed.index}');
  print('labels: ${RefreshIndicatorMode.values.map(label).join(' / ')}');
  final indicator = CupertinoSliverRefreshControl.buildRefreshIndicator(
    context,
    RefreshIndicatorMode.drag,
    30,
    100,
    60,
  );
  print('drag indicator is Widget: ${indicator is Widget}');

  return SizedBox(
    height: 200,
    child: CustomScrollView(
      slivers: [
        CupertinoSliverRefreshControl(
          refreshTriggerPullDistance: 100,
          builder: (context, mode, pulled, trigger, extent) =>
              Center(child: Text(label(mode))),
        ),
        SliverToBoxAdapter(child: SizedBox(height: 60, child: indicator)),
        const SliverToBoxAdapter(child: Text('content')),
      ],
    ),
  );
}

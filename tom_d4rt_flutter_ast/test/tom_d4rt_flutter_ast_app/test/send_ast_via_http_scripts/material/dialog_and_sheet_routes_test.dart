// ignore_for_file: avoid_print
// D4rt test script: DialogRoute, ModalBottomSheetRoute,
// PersistentBottomSheetController (material).
//
// showDialog and showModalBottomSheet push a DialogRoute and a
// ModalBottomSheetRoute; Scaffold.showBottomSheet returns a
// PersistentBottomSheetController for the sheet it opens. The script builds
// both routes (without pushing them) and reads what they report to the
// navigator. The controller only exists once a sheet is shown, which cannot
// happen during build: SheetOpener opens one after the first frame and its
// second build checks the controller it got back, throwing a StateError when
// it is not a PersistentBottomSheetController.
import 'package:material_ui/material_ui.dart';

class SheetOpener extends StatefulWidget {
  const SheetOpener({super.key});

  @override
  State<SheetOpener> createState() => SheetOpenerState();
}

class SheetOpenerState extends State<SheetOpener> {
  Object? shown;

  @override
  void initState() {
    super.initState();
    // A sheet can only be shown after the first frame; the second build
    // checks the controller showBottomSheet returned.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = Scaffold.of(context)
          .showBottomSheet((BuildContext context) => const Text('Sheet'));
      setState(() => shown = controller);
    });
  }

  void checkController(Object value) {
    // Output printed after the script's build is not captured, so a wrong
    // answer throws, which the run reports.
    if (value is! PersistentBottomSheetController) {
      throw StateError('showBottomSheet returned ${value.runtimeType}');
    }
    // The interpreter hands the bridged future back; it must stay a Future.
    final Object closed = value.closed;
    if (closed is! Future) {
      throw StateError('closed is ${closed.runtimeType}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = shown;
    if (value == null) return const Text('No sheet yet');
    checkController(value);
    return const Text('Sheet open');
  }
}

dynamic build(BuildContext context) {
  print('=== DialogRoute ===');
  final dialog = DialogRoute<void>(
    context: context,
    builder: (BuildContext context) => const Text('Dialog'),
    barrierDismissible: false,
  );
  print(
    'dialog opaque: ${dialog.opaque}, '
    'barrierDismissible: ${dialog.barrierDismissible}',
  );
  print('dialog transitionDuration: ${dialog.transitionDuration}');
  print('dialog barrierColor: ${dialog.barrierColor}');

  print('=== ModalBottomSheetRoute ===');
  final sheet = ModalBottomSheetRoute<void>(
    builder: (BuildContext context) => const Text('Sheet'),
    isScrollControlled: true,
    isDismissible: false,
    modalBarrierColor: const Color(0x66000000),
  );
  print(
    'sheet barrierDismissible: ${sheet.barrierDismissible}, '
    'enableDrag: ${sheet.enableDrag}',
  );
  print(
    'sheet isScrollControlled: ${sheet.isScrollControlled}, '
    'barrierColor: ${sheet.barrierColor}',
  );

  print('=== PersistentBottomSheetController ===');
  return const SizedBox(
    width: 320,
    height: 300,
    child: Scaffold(body: SheetOpener()),
  );
}

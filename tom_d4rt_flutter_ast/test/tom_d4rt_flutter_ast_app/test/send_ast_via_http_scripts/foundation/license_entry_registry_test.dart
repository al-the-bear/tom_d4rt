// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: LicenseEntry, LicenseRegistry (foundation).
//
// LicenseEntry is one license the app shows on its licenses page: the
// packages it covers and its paragraphs. LicenseRegistry collects them; its
// `licenses` is a stream of every registered entry. The script builds an entry
// from text with line breaks and reads its packages and paragraphs. It only
// reads the registry: `addLicense` would register an entry for the rest of the
// app's life.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== LicenseEntry ===');
  final LicenseEntry entry = LicenseEntryWithLineBreaks(<String>[
    'corpus_pkg',
    'corpus_tool',
  ], 'Corpus License\n\nPermission is granted.\n  Indented clause.');
  print('packages: ${entry.packages.join(', ')}');
  final paragraphs = entry.paragraphs.toList();
  print('paragraphs: ${paragraphs.length}');
  for (final p in paragraphs) {
    print('paragraph indent=${p.indent}: ${p.text}');
  }
  print('is LicenseEntry: ${entry is LicenseEntry}');

  print('=== LicenseRegistry ===');
  final Stream<LicenseEntry> registered = LicenseRegistry.licenses;
  print('licenses is a Stream: ${registered is Stream<LicenseEntry>}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [for (final p in paragraphs) Text(p.text)],
  );
}

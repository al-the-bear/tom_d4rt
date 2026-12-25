/// The import URIs Flutter 3.50 moved into standalone packages, each mapped
/// to the library that replaced it.
///
/// Flutter 3.50 moved the Material and Cupertino libraries out of
/// `package:flutter` into `package:material_ui` and `package:cupertino_ui`.
/// A script written before still imports the old URI. The bundler accepts it
/// as bridged when the new URI is in its bridged libraries and warns once per
/// bundle with [movedLibraryWarning]; the runtimes load the new library for
/// it. The same table as tom_d4rt_ast's `moved_library_uris.dart`.
const Map<String, String> movedLibraryUris = {
  'package:flutter/material.dart': 'package:material_ui/material_ui.dart',
  'package:flutter/cupertino.dart': 'package:cupertino_ui/cupertino_ui.dart',
};

/// The warning for an import of the deprecated [oldUri] that loads [newUri].
String movedLibraryWarning(String oldUri, String newUri) =>
    "Warning: the import '$oldUri' is deprecated: Flutter 3.50 moved it to "
    "'$newUri', which this import loads instead. Import '$newUri'.";

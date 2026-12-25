/// The import URIs Flutter 3.50 moved into standalone packages, each mapped
/// to the library that replaced it.
///
/// Flutter 3.50 moved the Material and Cupertino libraries out of
/// `package:flutter` into `package:material_ui` and `package:cupertino_ui`.
/// A script written before still imports the old URI. The module loader then
/// loads the new library, when no bridge declares the old URI and a bridge
/// declares the new one, and warns once per script with
/// [movedLibraryWarning]. tom_ast_generator's bundler keeps the same table.
const Map<String, String> movedLibraryUris = {
  'package:flutter/material.dart': 'package:material_ui/material_ui.dart',
  'package:flutter/cupertino.dart': 'package:cupertino_ui/cupertino_ui.dart',
};

/// The warning for an import of the deprecated [oldUri] that loads [newUri].
String movedLibraryWarning(String oldUri, String newUri) =>
    "Warning: the import '$oldUri' is deprecated: Flutter 3.50 moved it to "
    "'$newUri', which this import loads instead. Import '$newUri'.";

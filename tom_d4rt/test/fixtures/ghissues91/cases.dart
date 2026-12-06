// The cases of GitHub #32 (ghissues91): which extension a library may apply
// implicitly. Shared by tom_d4rt's
// `test/ghissues91_extension_visibility_test.dart` (runs each case's sources)
// and tom_ast_generator's `tool/write_ghissues91_fixtures.dart` (bundles them
// for tom_d4rt_ast's `test/runtime/ghissues91_extension_visibility_test.dart`).
// No imports: the tool imports this file by its relative path.
//
// Each case runs `int main() => <int>[2].<member>();` behind [Gh91Case.directive]
// in [gh91Entry]. Without an extension source, `Count` (member `countValue`)
// and `Other` (member `otherValue`) are bridged extensions of [gh91Lib] on
// `List`, each answering the receiver's length. [Gh91Case.expected] is native
// Dart's answer; null means Dart rejects the call (the method is not defined
// for `List<int>`), which the interpreters report as a missing method.

const gh91Lib = 'package:repro/ext.dart';
const gh91Barrel = 'package:repro/barrel.dart';
const gh91Part = 'package:repro/ext_part.dart';
const gh91Entry = 'package:repro/entry.dart';

const _public = 'extension Count on List<int> { int countValue() => length; }';

const _show = "import '$gh91Lib' as p show Count;";
const _hide = "import '$gh91Lib' as p hide Count;";
const _plainHide = "import '$gh91Lib' hide Count;";
const _showOther = "import '$gh91Lib' as p show Other;";
const _through = "import '$gh91Barrel' as p;";
const _direct = "import '$gh91Lib' as p;";
const _use = "import '$gh91Lib';";
const _expose = "export '$gh91Lib' show Count;";
const _exposeHiding = "export '$gh91Lib' hide Count;";

class Gh91Case {
  const Gh91Case(
    this.id,
    this.description,
    this.directive, {
    this.expected,
    this.extensionSource,
    this.barrelSource,
    this.partSource,
    this.member = 'countValue',
  });

  final String id;
  final String description;
  final String directive;

  /// Native Dart's answer; null: Dart rejects the call.
  final int? expected;

  /// [gh91Lib]'s source; null: `Count` and `Other` are bridged extensions.
  final String? extensionSource;
  final String? barrelSource;
  final String? partSource;
  final String member;

  bool get bridged => extensionSource == null;

  String get entrySource => '$directive\nint main() => <int>[2].$member();';

  /// Every library of the case but a bridged [gh91Lib].
  Map<String, String> get sources => {
    gh91Entry: entrySource,
    gh91Lib: ?extensionSource,
    gh91Barrel: ?barrelSource,
    gh91Part: ?partSource,
  };
}

const gh91Cases = <Gh91Case>[
  // The ten cases of the issue.
  Gh91Case('01', 'bridged, prefixed import show Count', _show, expected: 1),
  Gh91Case('02', 'bridged, prefixed import hide Count (was 1)', _hide),
  Gh91Case(
    '03',
    'interpreted, prefixed import hide Count',
    _hide,
    extensionSource: _public,
  ),
  Gh91Case(
    '04',
    'bridged, through a barrel that only imports it (was 1)',
    _through,
    barrelSource: _use,
  ),
  Gh91Case(
    '05',
    'interpreted, through a barrel that only imports it',
    _through,
    barrelSource: _use,
    extensionSource: _public,
  ),
  Gh91Case(
    '06',
    'bridged, through a barrel that exports it',
    _through,
    barrelSource: _expose,
    expected: 1,
  ),
  Gh91Case('07', 'bridged, no import', ''),
  Gh91Case(
    '08',
    'interpreted private extension of another library',
    _direct,
    extensionSource:
        'extension _Count on List<int> { int countValue() => length; }',
  ),
  Gh91Case(
    '09',
    'private member of a public interpreted extension of another library '
        '(was 1)',
    _direct,
    member: '_countValue',
    extensionSource:
        'extension Count on List<int> { int _countValue() => length; }',
  ),
  Gh91Case(
    '10',
    'unnamed interpreted extension of another library (was 1)',
    _direct,
    extensionSource: 'extension on List<int> { int countValue() => length; }',
  ),
  // Further shapes.
  Gh91Case('11a', 'bridged, unprefixed import hide Count', _plainHide),
  Gh91Case(
    '11b',
    'interpreted, unprefixed import hide Count',
    _plainHide,
    extensionSource: _public,
  ),
  Gh91Case(
    '12a',
    'bridged, a show list naming another extension leaves Count out',
    _showOther,
  ),
  Gh91Case(
    '12b',
    'bridged, a show list naming another extension brings that one',
    _showOther,
    member: 'otherValue',
    expected: 1,
  ),
  Gh91Case(
    '13a',
    'bridged, through a barrel exporting with hide Count',
    _through,
    barrelSource: _exposeHiding,
  ),
  Gh91Case(
    '13b',
    'interpreted, through a barrel exporting with hide Count',
    _through,
    barrelSource: _exposeHiding,
    extensionSource: '$_public\nclass Keep {}',
  ),
  Gh91Case(
    '14',
    'an unnamed extension imported by a barrel does not pass through it',
    _through,
    barrelSource: _use,
    extensionSource: 'extension on List<int> { int countValue() => length; }',
  ),
  Gh91Case(
    '15',
    'inside the declaring library a private member and an unnamed extension '
        'apply, also from a part',
    _direct,
    member: 'length + p.viaLibrary',
    extensionSource:
        "part 'ext_part.dart';\n"
        'extension Count on List<int> { int _countValue() => length; }\n'
        'extension on List<int> { int unnamedValue() => length * 10; }\n'
        'int viaLibrary() => <int>[1, 2, 3]._countValue() + viaPart;',
    partSource:
        "part of 'ext.dart';\n"
        'int get viaPart => <int>[4].unnamedValue() + '
        '<int>[5, 6]._countValue();',
    // length 1 + (3 + (10 + 2))
    expected: 16,
  ),
  Gh91Case(
    '16',
    'a public member of the same extension stays visible from another '
        'library, and reaches its private sibling',
    _direct,
    extensionSource:
        'extension Count on List<int> {\n'
        '  int countValue() => _countValue();\n'
        '  int _countValue() => length;\n'
        '}',
    expected: 1,
  ),
];

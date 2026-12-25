// Without it `Zone.current` and `Zoen.current` would fail identically —
// `Undefined variable: Zone` / `Undefined variable: Zoen` — so the message
// would carry no signal that one of them is a decision and the other is a
// typo, and a reader could only learn the difference by guessing that a
// limitations doc exists and grepping it.
//
// This map closes that gap at the point of failure: when the undefined name is
// one the stdlib deliberately does not bridge, the message continues with the
// reason and a pointer to the section that holds the full argument.
//
// The prefix `Undefined variable: <name>` is deliberately unchanged. It is what
// the limitations doc tells readers to search for, what the test files
// match on with `contains`, and what interpreter_visitor.dart's
// extension-resolution path inspects. The reason is strictly a suffix.
//
// KEEPING THIS HONEST, in this tree: the limitations doc is canon in `tom_d4rt`
// and cannot be read from here without a cross-package path, so the pin is a
// different one — `test/runtime/intentionally_unbridged_test.dart` asserts that
// every key below is genuinely absent from a fully-registered environment. That
// catches the failure that actually matters here: a name gets bridged and the
// interpreter keeps explaining why it is not. The doc-to-map equality is pinned
// on the analyzer side, in `tom_d4rt/test/stdlib/intentionally_unbridged_test.dart`.
//
// This file is a mirror of tom_d4rt/lib/src/unbridged_reasons.dart. The map
// itself must stay identical in both trees — they share one stdlib bridge set,
// so they share one set of deliberate absences.

import 'exceptions.dart';

/// Why a deliberately-unbridged SDK identifier is absent, keyed by the name a
/// script actually writes.
///
/// The key is the *reported* identifier, not the class: a script reaches `Zone`
/// by writing `runZoned`, and the `dart:io` compression codecs by writing the
/// `gzip` / `zlib` globals, so those spellings are keys in their own right.
const Map<String, String> kUnbridgedReasons = <String, String>{
  // Cannot be honoured meaningfully — each asks the interpreter for a guarantee
  // it structurally cannot give.
  'Zone': _zone,
  'runZoned': _zone,
  'runZonedGuarded': _zone,
  'Expando':
      'an identity side-table needs stable native identity, which a '
      'value crossing the bridge does not have',
  'WeakReference':
      'weakness is a property of the native heap, and interpreter '
      'structures the script cannot see keep the target reachable',
  'Finalizer':
      'same as WeakReference, plus a GC-timed callback would be '
      'non-deterministic re-entry into sandboxed code',
  'SocketMessage': _fileDescriptorPassing,
  'SocketControlMessage': _fileDescriptorPassing,
  'ResourceHandle': _fileDescriptorPassing,
  'HttpOverrides':
      'setting it swaps the HttpClient implementation process-wide '
      'and outlives the script, which is the host access the sandbox exists to '
      'prevent',

  // Not a class, so there is nothing to bridge.
  'BadCertificateCallback':
      'a typedef, not a class — the setter it names already '
      'accepts a plain function value',

  // Deferred pending a concrete consumer — no semantic obstacle, simply unbuilt.
  'Link':
      'deferred: symlink manipulation, would need FilesystemPermission '
      'path granularity and no consumer has asked',
  'gzip': _compression,
  'zlib': _compression,
  'GZipCodec': _compression,
  'ZLibCodec': _compression,
  'ZLibEncoder': _compression,
  'ZLibDecoder': _compression,
  'MutableRectangle':
      'deferred: the immutable Rectangle is bridged and covers '
      'the common case',
  'Float32x4': _simd,
  'Int32x4': _simd,
  'Float64x2': _simd,
  'Float32x4List': _simd,
  'Int32x4List': _simd,
  'Float64x2List': _simd,
};

const String _zone =
    'zones intercept the control flow, scheduling and error '
    'handling the interpreter owns, so a bridged Zone would be a no-op shell';

const String _compression =
    'deferred: compression codecs, to be added on '
    'concrete demand';

const String _fileDescriptorPassing =
    'refused: it carries raw OS file descriptors across a socket, which no '
    'permission check can see and which the sandbox therefore cannot contain';

const String _simd =
    'deferred: every lane operation would cost a bridge '
    'crossing, so bridged SIMD is slower than the scalar code it replaces';

const String _isolateEmbedding =
    'refused: the Dart 3.13 isolate-embedding API blocks or pins OS threads, '
    'drives event loops by hand and takes only deeply immutable callbacks, '
    'which an interpreted closure is not; exposed to a script it could '
    'deadlock or shut down the host';

/// Why a deliberately-unbridged MEMBER on a bridged class is absent, keyed by
/// `Class.member`.
///
/// [kUnbridgedReasons] is keyed on the bare identifier a script writes,
/// which works because an unbridged CLASS fails in `Environment.get` — there is
/// no such name. A missing member on a class that IS bridged never reaches a
/// variable lookup: `buffer.asFloat32x4List()` resolves `buffer` fine and fails
/// one layer deeper, in bridged-member dispatch, where the only thing in scope
/// is a class and a member name. So it needs its own key shape, and the two
/// maps cannot be merged without one of them lying about what it is keyed on.
///
/// Every entry here is a member whose ABSENCE is the decision while the class
/// around them is bridged and useful. That is the whole membership rule: a
/// class nobody bridged belongs in [kUnbridgedReasons] instead.
const Map<String, String> kUnbridgedMemberReasons = <String, String>{
  // The three SIMD views on a bridged ByteBuffer. Pinned by the
  // intentionally-unbridged test.
  'ByteBuffer.asFloat32x4List': _simd,
  'ByteBuffer.asInt32x4List': _simd,
  'ByteBuffer.asFloat64x2List': _simd,
  // The RawSocket message pair. Pinned by the intentionally-unbridged test.
  'RawSocket.readMessage': _fileDescriptorPassing,
  'RawSocket.sendMessage': _fileDescriptorPassing,
  // The isolate-embedding API Dart 3.13 added to `Isolate`. Pinned by the
  // intentionally-unbridged test.
  'Isolate.create': _isolateEmbedding,
  'Isolate.handleEvent': _isolateEmbedding,
  'Isolate.isPinnedToCurrentThread': _isolateEmbedding,
  'Isolate.onEvent': _isolateEmbedding,
  'Isolate.pinToCurrentThread': _isolateEmbedding,
  'Isolate.runEventLoopSync': _isolateEmbedding,
  'Isolate.runSync': _isolateEmbedding,
  'Isolate.shutdownSync': _isolateEmbedding,
};

/// The suffix a member-miss message carries when the member is a decision.
///
/// Empty for an ordinary miss — a typo, a member that was never in the SDK, a
/// bridge that is simply incomplete. Strictly a SUFFIX, exactly as
/// [undefinedVariableMessage] is: `has no instance method named 'x'` is what
/// the limitations doc tells readers to grep for and what the
/// intentionally-unbridged test matches on with `contains`, so prepending or rewording would break the thing this is
/// meant to help.
String unbridgedMemberSuffix(String className, String memberName) {
  final reason = kUnbridgedMemberReasons['$className.$memberName'];
  if (reason == null) return '';
  return ' (not bridged: $reason; see doc/d4rt_limitations.md)';
}

/// The message for a failed variable lookup of [name].
///
/// Returns the bare `Undefined variable: <name>` for an ordinary miss — a typo,
/// a scope error, a genuinely missing declaration. For a name in
/// [kUnbridgedReasons] the reason follows, so the reader learns that the absence
/// is a decision without having to know the limitations doc exists.
String undefinedVariableMessage(String name) {
  final reason = kUnbridgedReasons[name];
  if (reason == null) return 'Undefined variable: $name';
  return 'Undefined variable: $name '
      '(not bridged: $reason; see doc/d4rt_limitations.md)';
}

/// The error a genuine lookup miss on [name] raises.
///
/// Every site that reports an undefined name goes through here, so that
/// the message and the type are produced together and cannot drift apart. The
/// type is what makes the failure unreachable from an interpreted `catch` —
/// see [UndefinedNameD4rtException] for why an undefined name must not be
/// catchable by script code.
UndefinedNameD4rtException undefinedNameError(String name) =>
    UndefinedNameD4rtException(undefinedVariableMessage(name), name: name);

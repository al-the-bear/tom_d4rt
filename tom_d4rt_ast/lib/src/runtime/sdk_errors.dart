/// The SDK error types the interpreter raises for operations that produce them
/// in real Dart.
///
/// Were every error the interpreter raises *itself* a `RuntimeD4rtException`,
/// `on TypeError` / `on NoSuchMethodError` / `on RangeError` /
/// `on AssertionError` in interpreted code could never match the operation
/// that should produce it — no matter which bridges are registered. Errors
/// thrown by a *native* callee need nothing; this file covers only the sites
/// where the interpreter is the thrower.
///
/// **These types `implement` rather than `extend`, and that is the point.**
/// `TypeError` and `NoSuchMethodError` offer no constructor that accepts a
/// message (`TypeError()` takes none; `NoSuchMethodError.withInvocation`
/// composes its own from the invocation). Using them directly would throw
/// away d4rt's diagnostics — messages that name the receiver, the member and
/// the failed extension-method lookup, which is why the interpreter has its
/// own exception types. Declaring `implements` keeps `value is TypeError`
/// true, so the SDK error bridges claim these instances and `on` clauses
/// match, while `toString()` still returns the message d4rt composed.
/// The SDK does the same thing for the same reason: `_TypeError` and
/// `_AssertionError` are private subtypes that exist to carry a message.
///
/// Consequence worth knowing: because the messages are preserved verbatim,
/// these types differ from a `RuntimeD4rtException` *only* in the type of the
/// thrown value, never in its message.
///
/// **There is no predicate here naming the types above, and its absence is
/// the point.** A catch-all in `execute()` relabelling anything it does not
/// recognise as `Unexpected error: …` would need a carve-out for these four
/// types, or a script whose own `assert` failed would reach its host reading
/// `Unexpected error: Assertion failed` — the shape made catchable *inside* a
/// script, destroyed on the way *out* of one. Such a carve-out leaves a
/// boundary nobody can predict: four types escape by type, everything else is
/// rewritten. The host boundary instead follows a rule that needs no list —
/// anything that is an `Error` or an `Exception` escapes as itself. See
/// `throwAsHostFacingError` in `exceptions.dart`.
library;

/// A `TypeError` carrying d4rt's own diagnostic.
///
/// Raised for a failing `as` cast and for the `!` null-check operator — real
/// Dart raises `TypeError` (`_TypeError`) for both.
class D4rtTypeError extends Error implements TypeError {
  D4rtTypeError(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A `NoSuchMethodError` carrying d4rt's own diagnostic.
///
/// Raised when a member lookup finally fails, *after* extension-method
/// resolution and any user-defined `noSuchMethod` have been given their chance.
///
/// Only the final sites raise this. The interpreter's intermediate
/// member-lookup failures raise `UndefinedMemberD4rtException` instead — the
/// typed signal several call sites read to decide whether to attempt extension
/// lookup. The distinction is the *stage*, not the wording: this type marks a
/// lookup that has run out of answers, that one asks a question the caller is
/// still deciding. Both carry d4rt's message verbatim.
class D4rtNoSuchMethodError extends Error implements NoSuchMethodError {
  D4rtNoSuchMethodError(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The `RangeError` the platform raises for an out-of-range index.
///
/// **A plain `RangeError`, deliberately not an `IndexError`.** `IndexError` is a
/// `RangeError` subtype and looks like the better fit, but the SDK's `List.[]`
/// does not use it: the VM raises a plain `RangeError`, and `on IndexError` does
/// **not** catch an out-of-range list access. Raising `IndexError` here would
/// make d4rt strictly *more* catchable than the platform, so a script written
/// against d4rt with `on IndexError` would break once compiled.
///
/// [length] may be 0, in which case `end` is -1 — below `start`.
/// `RangeError.range` accepts that and reports "Valid value range is empty",
/// matching what the platform says for an empty container.
///
/// **The interpreter has no call site of its own, and that is not a
/// deprecation.** A list-index guard calling this would pre-empt a native
/// operator: with `targetValue` a `List` and `indexValue` an `int`,
/// `targetValue[indexValue]` reaches the SDK's own `[]`, which raises a better
/// error than this composes — `RangeError (length)` on a read where this says
/// `(index)`, and `UnsupportedError` on an unmodifiable list where a bounds
/// test would pre-empt it with a RangeError. A helper is the right thing for a
/// BRIDGE that must raise an index error for a container the SDK cannot be
/// asked about; it is the wrong thing standing in front of a native list.
/// The reasoning above about `RangeError` versus `IndexError` is what makes it
/// safe to keep as API: delegation produces a plain `RangeError` too, so the
/// helper and the platform still agree.
RangeError indexRangeError(int index, int length) =>
    RangeError.range(index, 0, length - 1, 'index');

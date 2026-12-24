/// The SDK version a declaration was deprecated after, read from its
/// `@Deprecated` message, and the cutoff of `omitDeprecatedBefore`.
library;

/// A version `major.minor.patch[-prerelease]`, ordered as in semantic
/// versioning: a prerelease sorts before its release
/// (`3.8.0-12.0.pre` < `3.8.0`).
///
/// Flutter writes every deprecation as "... This feature was deprecated after
/// v3.8.0-12.0.pre.", and removes deprecated members by its own schedule, not
/// by age. `omitDeprecatedBefore` uses the version as the next best signal of
/// what an SDK newer than the one bridges are generated on may have removed.
class DeprecationVersion implements Comparable<DeprecationVersion> {
  final int major;
  final int minor;
  final int patch;

  /// The prerelease part without its leading `-`, or null for a release.
  final String? prerelease;

  const DeprecationVersion(
    this.major,
    this.minor,
    this.patch, [
    this.prerelease,
  ]);

  static final _version = RegExp(r'^(\d+)\.(\d+)\.(\d+)(?:-([0-9A-Za-z.]+))?$');
  static final _inMessage = RegExp(
    r'deprecated after v(\d+\.\d+\.\d+(?:-[0-9A-Za-z.]*[0-9A-Za-z])?)',
  );

  /// Parses `major.minor.patch[-prerelease]`; throws a [FormatException]
  /// naming [text] otherwise.
  factory DeprecationVersion.parse(String text) {
    final m = _version.firstMatch(text.trim());
    if (m == null) {
      throw FormatException(
        'omitDeprecatedBefore: "$text" is not a version '
        '(major.minor.patch, e.g. 3.9.0)',
      );
    }
    return DeprecationVersion(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
      m.group(4),
    );
  }

  /// The version a `@Deprecated` [message] names in Flutter's form
  /// ("deprecated after v3.8.0-12.0.pre"), or null when it names none.
  static DeprecationVersion? fromMessage(String? message) {
    if (message == null) return null;
    final m = _inMessage.firstMatch(message);
    return m == null ? null : DeprecationVersion.parse(m.group(1)!);
  }

  /// Whether this version is before [other].
  bool isBefore(DeprecationVersion other) => compareTo(other) < 0;

  @override
  int compareTo(DeprecationVersion other) {
    for (final (a, b) in [
      (major, other.major),
      (minor, other.minor),
      (patch, other.patch),
    ]) {
      if (a != b) return a.compareTo(b);
    }
    if (prerelease == other.prerelease) return 0;
    if (prerelease == null) return 1;
    if (other.prerelease == null) return -1;
    return _comparePrerelease(prerelease!, other.prerelease!);
  }

  /// Dot-separated identifiers, numeric ones compared as numbers.
  static int _comparePrerelease(String a, String b) {
    final pa = a.split('.');
    final pb = b.split('.');
    for (var i = 0; i < pa.length && i < pb.length; i++) {
      final na = int.tryParse(pa[i]);
      final nb = int.tryParse(pb[i]);
      final c = (na != null && nb != null)
          ? na.compareTo(nb)
          : pa[i].compareTo(pb[i]);
      if (c != 0) return c;
    }
    return pa.length.compareTo(pb.length);
  }

  @override
  bool operator ==(Object other) =>
      other is DeprecationVersion && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch, prerelease);

  @override
  String toString() =>
      '$major.$minor.$patch${prerelease == null ? '' : '-$prerelease'}';
}

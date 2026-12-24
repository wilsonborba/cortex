enum DesktopPlatform {
  linux('linux-x64', 'tar.gz', 'managed_archive'),
  macos('macos', 'development.zip', 'development');

  const DesktopPlatform(this.catalog, this.extension, this.distribution);
  final String catalog, extension, distribution;

  String get path => '/apps/cortex/v1/downloads/$catalog';
  String get artifactPath => '$path/$extension';
}

class DesktopVersion implements Comparable<DesktopVersion> {
  DesktopVersion._(this.major, this.minor, this.patch, this.build);

  final int major, minor, patch;
  final int? build;

  static DesktopVersion? parse(String value, {int? build}) {
    final match = RegExp(
      r'^(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})\.(0|[1-9][0-9]{0,8})$',
    ).firstMatch(value);
    if (match == null || (build != null && build <= 0)) return null;
    return DesktopVersion._(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3]!),
      build,
    );
  }

  String get version => '$major.$minor.$patch';

  @override
  int compareTo(DesktopVersion other) {
    final majorOrder = major.compareTo(other.major);
    if (majorOrder != 0) return majorOrder;
    final minorOrder = minor.compareTo(other.minor);
    if (minorOrder != 0) return minorOrder;
    final patchOrder = patch.compareTo(other.patch);
    if (patchOrder != 0) return patchOrder;
    return build == null || other.build == null
        ? 0
        : build!.compareTo(other.build!);
  }
}

class DesktopRelease {
  const DesktopRelease(this.version, this.uri, this.sha256, this.size);
  final DesktopVersion version;
  final Uri uri;
  final String sha256;
  final int size;
}

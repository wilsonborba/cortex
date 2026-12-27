import 'package:url_launcher/url_launcher.dart';

import '../../../dal/local/desktop_installation.dart';
import '../../../dal/remote/desktop_release_api.dart';
import '../../../domain/models/desktop_release.dart';

enum DesktopUpdateState { available, current, unavailable, unknownVersion }

class DesktopUpdateCheck {
  const DesktopUpdateCheck(this.state, {this.release, this.managed = false});
  final DesktopUpdateState state;
  final DesktopRelease? release;
  final bool managed;
}

class DesktopUpdateService {
  const DesktopUpdateService({
    this.api = const DesktopReleaseApi(),
    this.currentVersion = currentDesktopVersion,
    this.managedInstallation = isManagedDesktopInstallation,
    this.install = updateManagedDesktop,
    this.open = launchUrl,
  });

  final DesktopReleaseApi api;
  final Future<DesktopVersion?> Function() currentVersion;
  final Future<bool> Function() managedInstallation;
  final Future<void> Function(DesktopRelease) install;
  final Future<bool> Function(Uri, {LaunchMode mode}) open;

  Future<DesktopUpdateCheck> check(DesktopPlatform platform) async {
    final running = await currentVersion();
    if (running == null) {
      return const DesktopUpdateCheck(DesktopUpdateState.unknownVersion);
    }
    final release = await api.fetch(platform);
    if (release == null) {
      return const DesktopUpdateCheck(DesktopUpdateState.unavailable);
    }
    if (release.version.compareTo(running) <= 0) {
      return const DesktopUpdateCheck(DesktopUpdateState.current);
    }
    return DesktopUpdateCheck(
      DesktopUpdateState.available,
      release: release,
      managed:
          (platform == DesktopPlatform.linux ||
              platform == DesktopPlatform.macos) &&
          await managedInstallation(),
    );
  }

  Future<void> apply(DesktopUpdateCheck update) async {
    final release = update.release;
    if (update.state != DesktopUpdateState.available || release == null) {
      throw StateError('No available desktop release');
    }
    if (update.managed) {
      await install(release);
    } else if (!await open(release.uri, mode: LaunchMode.externalApplication)) {
      throw StateError('Could not open the desktop download');
    }
  }
}

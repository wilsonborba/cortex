import '../../domain/models/desktop_release.dart';

DesktopPlatform? get desktopPlatform => null;
Future<DesktopVersion?> currentDesktopVersion() async => null;
Future<bool> isManagedDesktopInstallation() async => false;
Future<void> updateManagedDesktop(DesktopRelease release) async =>
    throw UnsupportedError('Desktop updates are unavailable');

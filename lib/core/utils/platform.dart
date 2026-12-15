import 'platform_stub.dart'
    if (dart.library.js_interop) 'platform_web.dart'
    as impl;

bool get isAndroidPlatform => impl.isAndroidPlatform;

/// The installed Cortex platforms that currently share native handoff and
/// secure-session storage. Web and every unlisted OS return null.
String? get nativeAppPlatform =>
    nativeAppPlatformForOperatingSystem(impl.operatingSystemName);

/// Maps only the four supported installed targets. In particular, an unknown
/// desktop target must never inherit Android's native SSO label.
String? nativeAppPlatformForOperatingSystem(String? operatingSystem) =>
    switch (operatingSystem) {
      'android' => 'android',
      'ios' => 'ios',
      'macos' => 'macos',
      'linux' => 'linux',
      _ => null,
    };

bool get isNativeAppPlatform => nativeAppPlatform != null;

/// Voice uses the same native channel on the supported recorder runners.
bool get isNativeVoicePlatform =>
    const {'android', 'ios', 'macos'}.contains(nativeAppPlatform);

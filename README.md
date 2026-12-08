# Cortex

Cortex is an AI chat workspace application for Android, web, and desktop.

## Platforms

- **Android**: Direct APK distribution with native account login and Keystore security.
- **Web**: Progressive Web Application (PWA) with responsive desktop and mobile viewports.
- **Desktop (Linux, macOS, Windows)**: Native runners configured with official application branding and identifiers. Native distribution artifacts are built and released through official release channels.

## Development

Prerequisites: Flutter SDK (3.11+).

- Run analyzer: `flutter analyze`
- Run test suite: `flutter test`

## Release builds

Every release build embeds its version, so the account menu shows the running build:

- Web: `scripts/app_prod_deploy.sh` (builds and deploys with the version below).
- Android: `flutter build apk --release --dart-define=BUILD_VERSION="$(scripts/build_version.sh)"`, then `scripts/package_android_app.sh`.

`scripts/build_version.sh` prints the `pubspec.yaml` version, the commit (with `-dirty` for uncommitted changes) and the build time. A build without `BUILD_VERSION` shows "development".

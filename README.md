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


## Apple candidates

The iOS runner supports iPhone and iPad. Apple targets use the same native account handoff and OS-backed session storage. macOS file access is limited to user-selected files. Voice recording stays in the application cache and stops when the app leaves the foreground.

On a Mac with the required Xcode and Flutter3.41.4 toolchain:

```sh
flutter pub get --enforce-lockfile
export CORTEX_DEPLOYED_AT="$(date -u +'%Y-%m-%dT%H:%M:%SZ')"
python3 scripts/release_metadata.py --native
flutter build macos --release --dart-define=BUILD_VERSION="$(scripts/build_version.sh)"
python3 scripts/package_apple_app.py --app build/macos/Build/Products/Release/Cortex.app --arch arm64 --qa
```

The packaging check inspects every nested Mach-O architecture. A universal main executable alone does not prove a universal application. QA archives are not distribution releases. Verified Mac packaging requires the approved Developer ID team, a valid signature, accepted notarization and a valid stapled ticket. The script verifies these; it does not sign or publish.

`flutter build ios --release --no-codesign` checks device compilation only. Its output is not an installable IPA. iPhone/iPad installation requires an approved App Store or TestFlight channel. The public Apple controls remain unavailable until the backend has verified release metadata. They never link to unsigned CI artifacts.

Web deployments and native builds stamp separate string `version` and `build_number` fields, the source commit and the fixed release-run `deployed_at` instant. The account menu uses the same instant on one ICT display line.


### Desktop update packages

Cortex Desktop checks for updates from the installed Linux x64 and macOS apps.
The action is available in the native sign-in screen and under Account. The
desktop catalog and the CLI release channel are separate.

- Linux x64 uses the managed installer at `scripts/install_linux_app.sh`.
  It requires Bash, Python 3, curl, GNU tar and util-linux `flock`. Once the
  stable desktop catalog is published, run that script from the reviewed
  release checkout to install without administrator access. It creates the
  `cortex-desktop` user launcher and an Applications entry. Managed updates
  verify and install the advertised archive, then restart Cortex.
- macOS opens the stable development ZIP for manual installation. Quit Cortex
  before replacing the application. The matching DMG offers first installation
  by dragging Cortex into Applications. Keep the existing Mac signing and
  Keychain configuration when building the universal app.

From an exact approved release tag, build Linux x64 with
`flutter build linux --release --dart-define="BUILD_VERSION=$(scripts/build_version.sh)"`,
then run `scripts/package_linux_app.sh`. The resulting GitHub release asset is
`cortex-<version>-linux-x64.tar.gz`. Publish it through the stable
`/apps/cortex/v1/downloads/linux-x64` desktop catalog and its `tar.gz` route.

On macOS, use the approved universal build flow and verify both architecture
slices and the existing signature. Archive the same app through the established
development ZIP lane, then run
`scripts/package_macos_dmg.sh /path/to/Cortex.app /path/to/cortex-<version>-macos-universal-development.dmg`.
The script verifies the mounted app against the input bundle. Publish the DMG
alongside the ZIP and keep the current `/apps/cortex/v1/downloads/macos/development.zip`
channel available for existing clients. Enable stable metadata only after the
downloaded release bytes and platform installs have been verified.

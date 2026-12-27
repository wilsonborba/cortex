import 'package:asodya_ui/asodya_ui.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/preferences.dart';
import 'package:cortex/presentation/frontend/screens/landing/landing_page.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../design/components_golden_test.dart' show loadFonts;

/// Landing page redesigned with Asodya v3 tokens, locked Cortex logo, and
/// transparent floating Cyber 3D assets: light and dark, 390 and 1300 px.
void main() {
  setUpAll(loadFonts);

  test('Cyber 3D catalog stages transparent WebP icons and cast avatars', () {
    expect(AsodyaCyber3dCatalog.stagedAssetPaths, isNotEmpty);
    for (final path in AsodyaCyber3dCatalog.stagedAssetPaths) {
      expect(path, startsWith('lib/presentation/assets/cyber_3d/'));
      expect(path, endsWith('.webp'));
    }
  });

  for (final brightness in Brightness.values) {
    for (final width in [390.0, 1300.0]) {
      testWidgets('landing ${brightness.name} $width', (tester) async {
        tester.view.physicalSize = Size(width, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final prefs = Preferences();
        addTearDown(prefs.dispose);
        await tester.pumpWidget(
          PreferencesScope(
            preferences: prefs,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: cortexTheme(brightness),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: LandingPage(onSignIn: () {}),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('hero-image')), findsOneWidget);
        final heroAvatars = tester
            .widgetList<AsodyaFloatingAvatar>(find.byType(AsodyaFloatingAvatar))
            .toList();
        expect(heroAvatars, hasLength(2));
        expect(heroAvatars[0].castMember, AsodyaCastMember.teenager);
        expect(heroAvatars[0].pose, AsodyaCastPose.thinking);
        expect(heroAvatars[1].castMember, AsodyaCastMember.robotDog);
        expect(heroAvatars[1].pose, AsodyaCastPose.searching);
        expect(
          heroAvatars.where((w) => w.castMember == AsodyaCastMember.woman),
          isEmpty,
        );
        expect(find.byKey(const Key('landing-demo')), findsOneWidget);
        expect(find.byKey(const Key('landing-final-action')), findsOneWidget);
        final scroll = tester.state<ScrollableState>(
          find
              .byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              )
              .first,
        );
        tester.view.physicalSize = Size(
          width,
          1000 + scroll.position.maxScrollExtent.ceilToDouble(),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile(
            '../design/goldens/landing_${brightness.name}_${width.toInt()}.png',
          ),
        );
      });
    }
  }

  for (final brightness in Brightness.values) {
    for (final width in [390.0, 1300.0]) {
      testWidgets('landing signed in ${brightness.name} $width', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 420);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final prefs = Preferences();
        addTearDown(prefs.dispose);
        await tester.pumpWidget(
          PreferencesScope(
            preferences: prefs,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: cortexTheme(brightness),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: LandingPage(
                onSignIn: () {},
                signedIn: true,
                onOpenApp: () {},
                onLogOut: () {},
                emailLoader: () async => 'ana@example.com',
              ),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await tester.pumpAndSettle();
        if (width < 1024) {
          await tester.tap(find.byKey(const Key('section-menu')));
        } else {
          await tester.tap(find.byKey(const Key('landing-account')));
        }
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            '../design/goldens/landing_signed_in_${brightness.name}_${width.toInt()}.png',
          ),
        );
      });
    }
  }
}

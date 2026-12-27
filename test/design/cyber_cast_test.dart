import 'package:asodya_ui/asodya_ui.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/preferences.dart';
import 'package:cortex/presentation/frontend/screens/landing/landing_page.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:cortex/presentation/frontend/widgets/common/states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final width in [390.0, 1280.0]) {
      testWidgets(
        'landing hero pairs VR teenager + robotic dog with zero woman or box (${brightness.name}, ${width.toInt()}px)',
        (tester) async {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          final prefs = Preferences();
          addTearDown(prefs.dispose);

          await tester.pumpWidget(
            PreferencesScope(
              preferences: prefs,
              child: MaterialApp(
                theme: cortexTheme(brightness),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: LandingPage(onSignIn: () {}),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 200));

          final heroFinder = find.byKey(const Key('hero-image'));
          expect(heroFinder, findsOneWidget);

          final avatars = tester
              .widgetList<AsodyaFloatingAvatar>(
                find.descendant(
                  of: heroFinder,
                  matching: find.byType(AsodyaFloatingAvatar),
                ),
              )
              .toList();
          expect(avatars, hasLength(2));
          expect(avatars[0].castMember, AsodyaCastMember.teenager);
          expect(avatars[0].pose, AsodyaCastPose.thinking);
          expect(avatars[1].castMember, AsodyaCastMember.robotDog);
          expect(avatars[1].pose, AsodyaCastPose.searching);

          for (final avatar in avatars) {
            expect(avatar.castMember, isNot(AsodyaCastMember.woman));
            expect(
              avatar.resolveAsset().assetPath,
              isNot(contains('avatar_woman')),
            );
          }

          // Hero floating pairing has zero enclosing bordered frame/card.
          final decorated = find.descendant(
            of: heroFinder,
            matching: find.byType(DecoratedBox),
          );
          expect(decorated, findsNothing);

          final heroRect = tester.getRect(heroFinder);
          expect(heroRect.left, greaterThanOrEqualTo(0));
          expect(heroRect.right, lessThanOrEqualTo(width));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'EmptyState renders strictly futuristic tech cast across all visual states',
    (tester) async {
      tester.view.physicalSize = const Size(800, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final state in AsodyaVisualState.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: cortexTheme(Brightness.dark),
            home: Scaffold(
              body: SizedBox(
                width: 640,
                height: 500,
                child: EmptyState(
                  title: 'Empty ${state.key}',
                  visualState: state,
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        final emptyState = tester.widget<AsodyaEmptyState>(
          find.byType(AsodyaEmptyState),
        );
        expect(emptyState.castMember, isNotNull);
        expect(emptyState.castMember, isNot(AsodyaCastMember.woman));
        expect(emptyState.castMember, isNot(AsodyaCastMember.blackGuy));
        expect(emptyState.castMember, isNot(AsodyaCastMember.oldGuy));
        expect(emptyState.castMember, isNot(AsodyaCastMember.kid));

        final avatar = tester.widget<AsodyaFloatingAvatar>(
          find.byType(AsodyaFloatingAvatar),
        );
        expect(avatar.resolveAsset().assetPath, isNot(contains('avatar_woman')));
        expect(tester.takeException(), isNull);
      }
    },
  );
}

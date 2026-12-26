import 'package:asodya_ui/asodya_ui.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:cortex/presentation/frontend/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    test('${brightness.name}: Asodya v3 theme registers tokens and roles', () {
      final theme = cortexTheme(brightness);
      final p = theme.extension<Palette>()!;
      final ext = theme.extension<AsodyaThemeExtension>();
      expect(ext, isNotNull);
      expect(theme.extension<AsodyaMotionTheme>(), isNotNull);
      expect(theme.extension<AsodyaCyber3dTheme>(), isNotNull);

      expect(theme.colorScheme.primary, p.brandBackground);
      expect(theme.colorScheme.onPrimary, p.onBrand);
      expect(theme.colorScheme.secondary, p.brandCyan);
      expect(theme.colorScheme.tertiary, p.brandGreen);

      const selected = {WidgetState.selected};
      expect(
        theme.switchTheme.trackColor!.resolve(selected),
        p.brandBackground,
      );
      expect(theme.switchTheme.thumbColor!.resolve(selected), p.onBrand);
      expect(
        theme.checkboxTheme.fillColor!.resolve(selected),
        p.brandBackground,
      );
      expect(theme.progressIndicatorTheme.color, p.brandForeground1);
      expect(
        theme.segmentedButtonTheme.style!.backgroundColor!.resolve(selected),
        p.selected,
      );
      expect(
        theme.segmentedButtonTheme.style!.foregroundColor!.resolve(selected),
        p.text,
      );
      expect(theme.chipTheme.selectedColor, p.selected);
      expect(theme.chipTheme.backgroundColor, p.tagBackground);

      final border =
          theme.inputDecorationTheme.focusedBorder! as OutlineInputBorder;
      expect(border.borderSide.color, p.focusOuter);
      expect(border.borderSide.width, Strokes.thick);
    });
  }

  test('extensions copy and interpolate all palette and foundation roles', () {
    final p = Palette.dark.copyWith(raised: Palette.light.raised);
    expect(p.raised, Palette.light.raised);
    expect(p.text, Palette.dark.text);
    expect(
      Palette.dark.lerp(Palette.light, 1).background,
      Palette.light.background,
    );
    expect(
      Palette.dark.lerp(Palette.light, .5).raised,
      Color.lerp(Palette.dark.raised, Palette.light.raised, .5),
    );
    const tokens = FoundationTokens();
    expect(tokens.controlRadius, AsodyaRadius.control);
    expect(tokens.groupRadius, AsodyaRadius.card);
    expect(tokens.composerRadius, AsodyaRadius.card);
    expect(tokens.dialogRadius, AsodyaRadius.modal);
    expect(tokens.hover.inMilliseconds, 100);
    expect(tokens.menu.inMilliseconds, 200);
    expect(tokens.menuExit.inMilliseconds, 100);
    expect(tokens.panel.inMilliseconds, 300);
    expect(tokens.dialog.inMilliseconds, 250);
    expect(tokens.page.inMilliseconds, 150);
    expect(FoundationTokens.hoverCurve, MotionCurves.easyEase);
    expect(FoundationTokens.enterCurve, MotionCurves.decelerateMid);
    expect(FoundationTokens.exitCurve, MotionCurves.accelerateMid);
    final other = tokens.copyWith(hover: Duration.zero, groupRadius: 12);
    expect(tokens.lerp(other, .5).hover.inMilliseconds, 50);
    expect(tokens.lerp(other, .5).groupRadius, 10);
  });

  testWidgets('Reduce Motion disables every foundation duration', (
    tester,
  ) async {
    for (final reduce in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: cortexTheme(Brightness.dark),
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduce),
            child: Builder(
              builder: (context) {
                expect(Motion.of(context).inMilliseconds, reduce ? 0 : 100);
                expect(Motion.menuOf(context).inMilliseconds, reduce ? 0 : 200);
                expect(
                  Motion.panelOf(context).inMilliseconds,
                  reduce ? 0 : 300,
                );
                for (final d in [
                  Motion.menuExitOf(context),
                  Motion.dialogOf(context),
                  Motion.pageOf(context),
                ]) {
                  expect(d.inMilliseconds, reduce ? 0 : isPositive);
                }
                expect(Palette.from(context), Palette.dark);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
    }
  });
}

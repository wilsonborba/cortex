import 'package:asodya_ui/asodya_ui.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:cortex/presentation/frontend/theme/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Verifies Asodya v3 token values (Obsidian dark, crisp light, Purple/Green/Cyan,
/// zero Orange brand color, asymmetric `0px` stripe radii, calm rhythm).
void main() {
  test('palette matches canonical Asodya v3 Obsidian dark and crisp light tokens', () {
    const l = Palette.light, d = Palette.dark;
    expect(d.background, AsodyaColors.darkCanvas);
    expect(d.surface, AsodyaColors.darkSurfaceL1);
    expect(d.raised, AsodyaColors.darkSurfaceL2);
    expect(d.stroke, AsodyaColors.darkBorder);
    expect(d.text, AsodyaColors.darkInkPrimary);
    expect(d.muted, AsodyaColors.darkInkMuted);
    expect(d.brandPurple, AsodyaColors.brandPurpleDark);
    expect(d.brandGreen, AsodyaColors.brandGreenDark);
    expect(d.brandCyan, AsodyaColors.brandCyanDark);

    expect(l.background, AsodyaColors.lightCanvas);
    expect(l.surface, AsodyaColors.lightSurfaceL1);
    expect(l.raised, AsodyaColors.lightSurfaceL1);
    expect(l.stroke, AsodyaColors.lightBorder);
    expect(l.text, AsodyaColors.lightInkPrimary);
    expect(l.muted, AsodyaColors.lightInkMuted);
    expect(l.brandPurple, AsodyaColors.brandPurpleLight);
    expect(l.brandGreen, AsodyaColors.brandGreenLight);
    expect(l.brandCyan, AsodyaColors.brandCyanLight);

    // Zero Orange in brand accents (owner lock AS3.LOGO.LOCKED).
    for (final brandColor in [
      l.brandBackground,
      l.brandForeground1,
      l.brandPurple,
      l.brandGreen,
      l.brandCyan,
      d.brandBackground,
      d.brandForeground1,
      d.brandPurple,
      d.brandGreen,
      d.brandCyan,
    ]) {
      expect(brandColor, isNot(const Color(0xFFFF9100)));
      expect(brandColor, isNot(const Color(0xFFD95B00)));
    }

    final mixed = l.lerp(d, 1);
    expect(mixed.brandBackground2, d.brandBackground2);
    expect(mixed.successBorder, d.successBorder);
    expect(l.copyWith(divider: d.divider).divider, d.divider);
  });

  test('type ramp: Ubuntu Sans sizes, line heights, weights 400 and 600', () {
    final ramp = {
      'display': (TextStyles.display, 68, 92, 600),
      'largeTitle': (TextStyles.largeTitle, 40, 52, 600),
      'title1': (TextStyles.title1, 32, 40, 600),
      'title2': (TextStyles.title2, 28, 36, 600),
      'title3': (TextStyles.title3, 24, 32, 600),
      'subtitle1': (TextStyles.subtitle1, 20, 28, 600),
      'subtitle2': (TextStyles.subtitle2, 16, 22, 600),
      'body2': (TextStyles.body2, 16, 22, 400),
      'body1': (TextStyles.body1, 14, 20, 400),
      'body1Strong': (TextStyles.body1Strong, 14, 20, 600),
      'caption1': (TextStyles.caption1, 12, 16, 400),
      'caption1Strong': (TextStyles.caption1Strong, 12, 16, 600),
      'caption2': (TextStyles.caption2, 10, 14, 400),
      'code': (TextStyles.code, 14, 20, 400),
    };
    for (final MapEntry(key: name, value: (s, size, line, w)) in ramp.entries) {
      expect(s.fontSize, size, reason: name);
      expect(s.fontSize! * s.height!, closeTo(line, 1e-9), reason: name);
      expect(s.fontWeight!.value, w, reason: name);
      expect(
        s.fontFamily,
        name == 'code' ? TextStyles.mono : TextStyles.family,
      );
    }
    expect(TextStyles.family, 'Ubuntu Sans');
  });

  test('Asodya v3 spacing, layout widths, radii, and asymmetric 0px corners', () {
    expect(Space.section, 56);
    expect(Space.sidebarWidth, 260);
    expect(Space.railWidth, 48);
    expect(Space.detailsWidth, 320);
    expect(Space.chatColumnWidth, 768);
    expect(Space.contentMaxWidth, 1200);
    expect(Space.personaFormWidth, 560);
    expect(Space.dialogMaxWidth, 520);
    expect(
      [
        Radii.small,
        Radii.control,
        Radii.large,
        Radii.dialog,
        Radii.modal,
        Radii.sheet,
        Radii.circular,
      ],
      [4, 6, 6, 8, 12, 12, 10000],
    );
    expect(
      AsodyaRadius.hasSharpCornersOnEdge(
        AsodyaRadius.forAccentEdge(AsodyaAccentEdge.left),
        AsodyaAccentEdge.left,
      ),
      isTrue,
    );
    expect(
      AsodyaRadius.hasSharpCornersOnEdge(
        AsodyaRadius.forAccentEdge(AsodyaAccentEdge.top),
        AsodyaAccentEdge.top,
      ),
      isTrue,
    );
  });

  for (final b in Brightness.values) {
    test('${b.name}: theme applies Asodya v3 radii, borders, and durations', () {
      final t = cortexTheme(b);
      final p = t.extension<Palette>()!;
      expect(t.textTheme.displayLarge!.fontSize, 68);
      expect(t.textTheme.headlineLarge!.fontSize, 40);
      expect(t.textTheme.headlineMedium!.fontSize, 24);
      expect(t.textTheme.titleLarge!.fontSize, 20);
      expect(t.textTheme.titleMedium!.fontSize, 16);
      expect(t.textTheme.bodyLarge!.fontSize, 16);
      expect(t.textTheme.bodyMedium!.fontSize, 14);
      expect(t.textTheme.labelLarge!.fontWeight, FontWeight.w600);

      final dialog = t.dialogTheme.shape! as ShadowedBorder;
      expect(dialog.borderRadius, BorderRadius.circular(12));
      expect(t.dialogTheme.elevation, 0);
      expect(t.dialogTheme.barrierColor, p.overlay);
      final card = t.cardTheme.shape! as RoundedRectangleBorder;
      expect(card.borderRadius, BorderRadius.circular(8));
      final sheet = t.bottomSheetTheme.shape! as ShadowedBorder;
      expect(
        sheet.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(12)),
      );
      expect(t.colorScheme.scrim, p.overlay);
      final page = t.pageTransitionsTheme.builders[TargetPlatform.linux]!;
      expect(page.transitionDuration.inMilliseconds, 150);
    });
  }

  testWidgets('keyboard focus ring uses ergonomic Asodya v3 focus colors', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: cortexTheme(Brightness.dark),
        home: Center(
          child: FoundationFocus(
            child: TextButton(
              focusNode: node,
              onPressed: () {},
              child: const Text('Go'),
            ),
          ),
        ),
      ),
    );
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    node.requestFocus();
    await tester.pump();
    final ring = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.foregroundPainter)
        .whereType<FocusRingPainter>()
        .single;
    expect(ring.outer, Palette.dark.focusOuter);
    expect(ring.inner, Palette.dark.focusInner);
    expect(ring.radius, Radii.control);
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });
}

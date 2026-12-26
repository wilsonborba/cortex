import 'package:asodya_ui/asodya_ui.dart';
import 'package:cortex/presentation/frontend/theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every AppIcons entry resolves to a compiled Spectrum 2 AsodyaIconData', () {
    expect(AppIcons.all, isNotEmpty);
    for (final icon in AppIcons.all) {
      expect(icon, isA<AsodyaIconData>());
      expect(icon.paths, isNotEmpty, reason: icon.name);
      expect(icon.parsedPaths, isNotEmpty, reason: icon.name);
      expect(AppIcons.large(icon), icon, reason: icon.name);
    }
  });

  test('key semantic icons map to canonical Spectrum 2 icons', () {
    expect(AppIcons.chats, AsodyaIcons.chat);
    expect(AppIcons.support, AsodyaIcons.support);
    expect(AppIcons.profile, AsodyaIcons.user);
    expect(AppIcons.settings, AsodyaIcons.settings);
    expect(AppIcons.microphone, AsodyaIcons.microphone);
    expect(AppIcons.send, AsodyaIcons.send);
    expect(AppIcons.securityBlock, AsodyaIcons.shield);
    expect(AppIcons.checkboxMark, AsodyaIcons.check);
  });

  testWidgets('AppIcon renders via AsodyaIcon CustomPainter', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: AppIcon(AppIcons.chats, size: 20)),
        ),
      ),
    );
    expect(find.byType(AsodyaIcon), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

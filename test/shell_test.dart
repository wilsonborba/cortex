import 'dart:io';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cortex/app.dart';
import 'package:cortex/core/settings.dart';

void main() {
  test('web/index.html defines canonical mobile viewport meta tag', () {
    final html = File('web/index.html').readAsStringSync();
    expect(
      html,
      contains(
        '<meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover">',
      ),
    );
  });

  testWidgets(
    'the public landing shows locked Cortex logo, clean title, login, and Rule 29 version stamp',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CortexApp(
          initialLocation: '/v1/home',
          nativePlatformForTesting: () => 'web',
        ),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(
        find.byWidgetPredicate(
          (w) => w is AsodyaLogo && w.app == AsodyaAppId.cortex,
        ),
        findsOneWidget,
      );
      expect(find.text('Cortex'), findsOneWidget);
      expect(find.text('Asodya Cortex'), findsNothing);
      expect(find.text('Log in'), findsOneWidget);
      expect(find.textContaining('Wilson Borba'), findsNothing);
      expect(find.byType(AsodyaVersionLabel), findsOneWidget);
      expect(find.text(AppSettings.formattedVersionLabel), findsOneWidget);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig,
        isNotNull,
      );
    },
  );
}

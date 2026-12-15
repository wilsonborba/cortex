import 'dart:convert';

import 'package:cortex/dal/remote/cortex_api.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/shell/chat_defaults_page.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// `/me/settings` double: GET returns [settings], PATCH merges the body or
/// answers [failPatch] with HTTP 503.
class SettingsApi {
  final settings = <String, Object?>{
    'effort': 'low',
    'memory_scope': 'local',
    'thinking': false,
    'needs_web': false,
    'web_mode': 'fast',
    'cli_auto_update': false,
  };
  final patches = <Map<String, Object?>>[];
  bool failGet = false;
  bool failPatch = false;
  late final client = MockClient((request) async {
    expect(request.url.path, '/apps/cortex/v1/me/settings');
    if (request.method == 'GET') {
      if (failGet) return http.Response('{}', 503);
      return http.Response(jsonEncode({'data': settings}), 200);
    }
    final body = (jsonDecode(request.body) as Map).cast<String, Object?>();
    patches.add(body);
    if (failPatch) {
      return http.Response(
        jsonEncode({
          'message': 'unavailable',
          'data': {'error_number': 1007},
        }),
        503,
      );
    }
    settings.addAll(body);
    return http.Response(jsonEncode({'data': settings}), 200);
  });
}

Future<void> pumpPage(WidgetTester tester, SettingsApi api) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: cortexTheme(Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ChatDefaultsPage(
          api: CortexApi(
            baseUrl: 'https://api.test/apps/cortex/v1',
            client: api.client,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder segment(String switchKey, String text) =>
    find.descendant(of: find.byKey(Key(switchKey)), matching: find.text(text));

void main() {
  testWidgets('chat defaults load and every change is saved', (tester) async {
    final api = SettingsApi();
    await pumpPage(tester, api);
    expect(find.text('Defaults for new chats'), findsOneWidget);
    await tester.tap(segment('default-effort', 'High'));
    await tester.pumpAndSettle();
    await tester.tap(segment('default-memory', 'All memory'));
    await tester.pumpAndSettle();
    await tester.tap(segment('default-web', 'Deep'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('default-thinking')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('default-cli-auto-update')));
    await tester.pumpAndSettle();
    expect(api.patches, [
      {'effort': 'high'},
      {'memory_scope': 'global'},
      {'needs_web': true, 'web_mode': 'deep'},
      {'thinking': true},
      {'cli_auto_update': true},
    ]);
    expect(find.byKey(const Key('chat-defaults-save-failed')), findsNothing);
  });

  testWidgets('a refused change returns to the saved value', (tester) async {
    final api = SettingsApi()..failPatch = true;
    await pumpPage(tester, api);
    await tester.tap(find.byKey(const Key('default-thinking')));
    await tester.pumpAndSettle();
    expect(api.patches, [
      {'thinking': true},
    ]);
    expect(
      tester.widget<Switch>(find.byKey(const Key('default-thinking'))).value,
      isFalse,
    );
    expect(find.byKey(const Key('chat-defaults-save-failed')), findsOneWidget);
  });

  testWidgets('a load failure offers a retry', (tester) async {
    final api = SettingsApi()..failGet = true;
    await pumpPage(tester, api);
    expect(find.byKey(const Key('chat-defaults-load-failed')), findsOneWidget);
    api.failGet = false;
    await tester.tap(find.byKey(const Key('chat-defaults-retry')));
    await tester.pumpAndSettle();
    expect(find.text('Defaults for new chats'), findsOneWidget);
  });
}

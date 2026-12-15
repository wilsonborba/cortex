import 'package:cortex/dal/local/native_session_store.dart';
import 'package:cortex/dal/remote/auth_api_adapter.dart';
import 'package:cortex/domain/services/auth_service.dart';
import 'package:cortex/domain/services/session_controller.dart';
import 'package:cortex/domain/services/session_service.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/screens/native_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'native_entry_test.dart' show FakeSecureStorage;

class AppleVault extends FakeSecureStorage {
  bool unavailable = false;
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (unavailable && key == 'cortex.native.pending_handoff') {
      throw PlatformException(code: 'errSecMissingEntitlement');
    }
    return values[key];
  }
}

void main() {
  Future<List<String>> mount(WidgetTester tester, AppleVault vault) async {
    final requests = <String>[];
    final adapter = AuthApiAdapter(
      sessionStore: NativeSessionStore(storage: vault),
      nativePlatform: () => 'ios',
      httpClient: MockClient((request) async {
        requests.add(request.url.path);
        return http.Response('{}', 503);
      }),
    );
    final session = SessionController(
      service: SessionService(cookieReader: () => null),
    );
    addTearDown(session.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: NativeEntryPage(auth: AuthService(adapter), session: session),
      ),
    );
    await tester.pumpAndSettle();
    return requests;
  }

  testWidgets('fresh Apple install welcomes without claiming a failed login', (
    tester,
  ) async {
    final requests = await mount(tester, AppleVault());
    expect(find.text('Welcome to Cortex'), findsOneWidget);
    expect(
      find.text('Could not finish login. Check your connection and try again.'),
      findsNothing,
    );
    expect(find.byKey(const Key('native-restore-retry')), findsNothing);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    expect(requests, isEmpty);
  });
  testWidgets(
    'Apple storage failure blocks new secrets and has a successful retry without auth request',
    (tester) async {
      final vault = AppleVault()..unavailable = true;
      final requests = await mount(tester, vault);
      expect(
        find.text('Secure sign-in storage is unavailable. Retry.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Could not finish login. Check your connection and try again.',
        ),
        findsNothing,
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      vault.unavailable = false;
      await tester.tap(find.byKey(const Key('native-restore-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('native-restore-retry')), findsNothing);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      expect(requests, isEmpty);
    },
  );
  testWidgets(
    'corrupt saved handoff stays explicit until the user discards it',
    (tester) async {
      final vault = AppleVault()
        ..values['cortex.native.pending_handoff'] = 'not-json';
      final requests = await mount(tester, vault);
      expect(
        find.text(
          'Could not restore saved sign-in. Retry or discard the saved sign-in.',
        ),
        findsOneWidget,
      );
      expect(vault.values['cortex.native.pending_handoff'], 'not-json');
      await tester.tap(find.byKey(const Key('native-restore-discard')));
      await tester.pumpAndSettle();
      expect(
        vault.values.containsKey('cortex.native.pending_handoff'),
        isFalse,
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
      expect(requests, isEmpty);
    },
  );
}

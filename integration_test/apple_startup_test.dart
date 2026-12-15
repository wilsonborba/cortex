// Real native OS storage and browser-launch check. No owner identity or login
// credentials. Run only on disposable hosted Apple QA devices, explicitly opted in.
import 'dart:async';
import 'package:cortex/dal/local/native_session_store.dart';
import 'package:cortex/dal/remote/auth_api_adapter.dart';
import 'package:cortex/domain/services/auth_service.dart';
import 'package:cortex/domain/services/session_controller.dart';
import 'package:cortex/domain/services/session_service.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/screens/native_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

class _ObservedNativeAuth extends AuthService {
  _ObservedNativeAuth(super.adapter);
  final launched = Completer<NativeLoginAttempt>();
  @override
  Future<NativeLoginAttempt> startNativeLogin() async {
    // This is the production service and real url_launcher OS transport.
    final attempt = await super.startNativeLogin();
    launched.complete(attempt);
    return attempt;
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'native Log in launches OS browser and restores its secure handoff',
    (tester) async {
      expect(
        const bool.fromEnvironment('CORTEX_APPLE_HOSTED_QA'),
        isTrue,
        reason: 'Never clear an ordinary installed user Keychain during QA',
      );
      const store = NativeSessionStore();
      final adapter = AuthApiAdapter(sessionStore: store);
      final auth = _ObservedNativeAuth(adapter);
      final session = SessionController(
        service: const SessionService(isNative: true, sessionStore: store),
      );
      await store.clearSession();
      await store.clearPendingHandoff();
      try {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: NativeEntryPage(auth: auth, session: session),
          ),
        );
        await tester.pumpAndSettle();
        final l = AppLocalizations.of(
          tester.element(find.byType(NativeEntryPage)),
        );
        expect(find.text(l.nativeWelcomeTitle), findsOneWidget);
        expect(find.text(l.nativeLoginError), findsNothing);
        expect(find.text(l.nativeStorageUnavailable), findsNothing);
        await tester.tap(find.text(l.nativeSignIn));
        // The OS browser is real; do not capture its handoff URL or matching code.
        final attempt = await tester.runAsync(
          () => auth.launched.future.timeout(const Duration(seconds: 30)),
        );
        expect(attempt != null, isTrue);
        final uri = attempt!.launchUri;
        expect(
          uri?.scheme == 'https' && uri?.host == 'auth.asodya.com',
          isTrue,
        );
        final reopened = await AuthApiAdapter(
          sessionStore: const NativeSessionStore(),
        ).restoreNativeLogin();
        expect(reopened?.handoffId == attempt.handoffId, isTrue);
        expect(reopened?.challenge == attempt.challenge, isTrue);
        expect(reopened?.secret == attempt.secret, isTrue);
        // Session values below are synthetic local Keychain fixtures, never sent
        // to an HTTP client or shown as a real authenticated user.
        await store.writeSession(
          sid: 'apple-local-qa-session',
          csrf: 'apple-local-qa-csrf',
        );
        expect(
          await const NativeSessionStore().readSessionId() ==
              'apple-local-qa-session',
          isTrue,
        );
        expect(
          await const NativeSessionStore().readCsrfToken() ==
              'apple-local-qa-csrf',
          isTrue,
        );
        await tester.pumpWidget(const SizedBox());
        binding.reportData = {
          ...?binding.reportData,
          'native_startup': {
            'real_login_button': true,
            'real_os_browser_launch': true,
            'pending_handoff_reopened': true,
            'real_keychain_roundtrip': true,
            'production_sign_in': false,
            'scope':
                'disposable native device; no account approval or credentials',
          },
        };
      } finally {
        await store.clearPendingHandoff();
        await store.clearSession();
        session.dispose();
      }
      expect(await const NativeSessionStore().readPendingHandoff(), isNull);
      expect(await const NativeSessionStore().readSessionId(), isNull);
      expect(await const NativeSessionStore().readCsrfToken(), isNull);
    },
  );
}

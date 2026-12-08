import 'package:cortex/domain/models/remote_cli.dart';
import 'package:cortex/domain/services/remote_cli_controller.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/screens/remote/remote_sessions_screen.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'remote_cli_transcript_test.dart' as fixture;

class Devices extends fixture.Gateway {
  @override
  Future<List<RemoteCliSession>> sessions() async => [
    session,
    RemoteCliSession(
      id: fixture.id(101),
      deviceName: 'Office computer',
      platform: 'linux',
      lastSeen: DateTime.utc(2026),
      online: true,
      chatSessionId: fixture.otherChat,
    ),
  ];
}

Widget app(RemoteCliController controller) => MaterialApp(
  locale: const Locale('en'),
  theme: cortexTheme(Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: RemoteSessionsScreen(controller: controller)),
);
void main() {
  testWidgets(
    'a device choice opened by the previous controller cannot resume on its replacement',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final firstGateway = Devices()..binding = fixture.otherChat;
      firstGateway.load = (id, _) async => fixture.page(chatId: id);
      final first = RemoteCliController(gateway: firstGateway);
      await tester.pumpWidget(app(first));
      await tester.pumpAndSettle();
      await first.openConversation(fixture.page().conversation);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('remote-resume-device')));
      await tester.pumpAndSettle();
      expect(find.text('Office computer'), findsOneWidget);
      final secondGateway = Devices()..binding = fixture.otherChat;
      final second = RemoteCliController(gateway: secondGateway);
      await tester.pumpWidget(app(second));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Office computer'));
      await tester.pumpAndSettle();
      expect(firstGateway.submittedPrompts, isEmpty);
      expect(secondGateway.submittedPrompts, isEmpty);
      expect(second.activeSession, isNull);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      first.dispose();
      second.dispose();
      await firstGateway.close();
      await secondGateway.close();
    },
  );
}

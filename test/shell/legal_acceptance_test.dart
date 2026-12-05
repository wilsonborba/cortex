import 'dart:async';
import 'dart:convert';

import 'package:cortex/dal/remote/legal_api_adapter.dart';
import 'package:cortex/domain/models/legal_acceptance.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/shell/legal_acceptance_panel.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, Object?> status({
  bool termsAccepted = false,
  bool privacyAccepted = false,
}) => {
  'terms_of_service': {
    'accepted': termsAccepted,
    'version': termsAccepted ? '2026-09-14' : null,
    'accepted_at': termsAccepted ? '2026-09-15T10:00:00Z' : null,
    'current_version': '2026-09-14',
  },
  'privacy_policy': {
    'accepted': privacyAccepted,
    'version': privacyAccepted ? '2026-09-14' : null,
    'accepted_at': privacyAccepted ? '2026-09-15T10:00:00Z' : null,
    'current_version': '2026-09-14',
  },
};

http.Response jsonResponse(Object body, int code) => http.Response(
  jsonEncode(body),
  code,
  headers: const {'content-type': 'application/json'},
);

Future<void> mountPanel(
  WidgetTester tester,
  LegalApiAdapter api, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: cortexTheme(Brightness.light),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Column(
          children: [
            LegalAcceptancePanel(
              location: '/v1/chats',
              enabled: true,
              api: api,
            ),
            const Expanded(child: Center(child: Text('workspace'))),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 20));
}

void main() {
  test('status contract requires each document at the current version', () {
    final result = LegalAcceptanceStatus.fromJson(
      status(termsAccepted: true, privacyAccepted: false),
    );

    expect(result.documents, hasLength(2));
    expect(result.pending.map((item) => item.type), [
      LegalDocumentType.privacyPolicy,
    ]);
  });

  testWidgets('accepts only the selected document and refreshes status', (
    tester,
  ) async {
    var acceptedTerms = false;
    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/status')) {
        return jsonResponse({
          'message': 'Legal acceptance status retrieved',
          'data': status(termsAccepted: acceptedTerms),
        }, 200);
      }
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body, {'document_type': 'terms_of_service'});
      acceptedTerms = true;
      return jsonResponse({'message': 'Accepted', 'data': {}}, 200);
    });
    final api = LegalApiAdapter(
      baseUrl: 'https://gateway.test',
      client: client,
    );
    await mountPanel(tester, api);

    expect(
      find.byKey(const Key('legal-accept-terms_of_service')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('legal-accept-privacy_policy')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('legal-accept-terms_of_service')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();

    expect(requests.map((request) => request.url.path), [
      '/apps/domain/v1/legal/status',
      '/apps/domain/v1/legal/accept',
      '/apps/domain/v1/legal/status',
    ]);
    expect(
      find.byKey(const Key('legal-accept-terms_of_service')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('legal-accept-privacy_policy')),
      findsOneWidget,
    );
  });

  testWidgets('status failure exposes retry without an acceptance action', (
    tester,
  ) async {
    var calls = 0;
    final api = LegalApiAdapter(
      baseUrl: 'https://gateway.test',
      client: MockClient((_) async {
        calls++;
        return calls == 1
            ? jsonResponse({'detail': 'temporarily unavailable'}, 503)
            : jsonResponse({
                'data': status(termsAccepted: true, privacyAccepted: true),
              }, 200);
      }),
    );
    await mountPanel(tester, api);

    expect(find.text('Could not check document acceptance.'), findsOneWidget);
    expect(
      find.byKey(const Key('legal-accept-terms_of_service')),
      findsNothing,
    );
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(calls, 2);
    expect(find.text('Could not check document acceptance.'), findsNothing);
    expect(
      find.byKey(const Key('legal-accept-terms_of_service')),
      findsNothing,
    );
  });

  testWidgets('acceptance failure keeps the document pending', (tester) async {
    final api = LegalApiAdapter(
      baseUrl: 'https://gateway.test',
      client: MockClient((request) async {
        if (request.url.path.endsWith('/status')) {
          return jsonResponse({'data': status()}, 200);
        }
        return jsonResponse({'detail': 'temporary write failure'}, 503);
      }),
    );
    await mountPanel(tester, api);

    await tester.tap(find.byKey(const Key('legal-accept-terms_of_service')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(
      find.text('Could not save acceptance. Please try again.'),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('legal-accept-terms_of_service')),
      findsOneWidget,
    );
  });

  testWidgets('status response after panel disposal does not notify', (
    tester,
  ) async {
    final pending = Completer<http.Response>();
    var calls = 0;
    final api = LegalApiAdapter(
      baseUrl: 'https://gateway.test',
      client: MockClient((_) {
        calls++;
        return pending.future;
      }),
    );
    await mountPanel(tester, api);
    expect(calls, 1);

    await tester.pumpWidget(const SizedBox.shrink());
    pending.complete(jsonResponse({'data': status()}, 200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(tester.takeException(), isNull);
    expect(calls, 1);
  });

  testWidgets('accept response after panel disposal does not refresh status', (
    tester,
  ) async {
    final acceptPending = Completer<http.Response>();
    var statusCalls = 0;
    var acceptCalls = 0;
    final api = LegalApiAdapter(
      baseUrl: 'https://gateway.test',
      client: MockClient((request) {
        if (request.url.path.endsWith('/status')) {
          statusCalls++;
          return Future.value(jsonResponse({'data': status()}, 200));
        }
        acceptCalls++;
        return acceptPending.future;
      }),
    );
    await mountPanel(tester, api);

    await tester.tap(find.byKey(const Key('legal-accept-terms_of_service')));
    await tester.pump();
    expect(statusCalls, 1);
    expect(acceptCalls, 1);
    await tester.pumpWidget(const SizedBox.shrink());
    acceptPending.complete(
      jsonResponse({'message': 'Accepted', 'data': {}}, 200),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(tester.takeException(), isNull);
    expect(statusCalls, 1);
  });
}

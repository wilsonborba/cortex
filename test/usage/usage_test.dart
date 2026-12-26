import 'dart:async';
import 'dart:convert';
import 'package:cortex/dal/remote/cortex_api.dart';
import 'package:cortex/domain/models/telemetry.dart';
import 'package:cortex/domain/models/usage_stats_metric.dart';
import 'package:cortex/domain/services/usage_controller.dart';
import 'package:cortex/dal/remote/reports_template_catalog_api.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/screens/usage/usage_screen.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:cortex/presentation/frontend/theme/tokens.dart';
import 'package:reports_view/reports_view.dart' as reports;
import 'package:flutter/material.dart';
import 'package:cortex/presentation/frontend/widgets/common/states.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, Object?> _groupedBarTemplate() => {
  'template_id': 'grouped_bar',
  'version': 1,
  'kind': 'chart',
  'visual': 'grouped_bar',
  'title': 'Grouped bar',
  'slots': [
    {
      'slot_name': 'category',
      'role': 'dimension',
      'is_required': true,
      'min_count': 1,
      'max_count': 1,
      'accepted_types': ['string'],
    },
    {
      'slot_name': 'value',
      'role': 'measure',
      'is_required': true,
      'min_count': 1,
      'max_count': 4,
      'accepted_types': ['integer', 'float', 'percent'],
    },
  ],
  'options': [
    {
      'option_name': 'sort',
      'value_type': 'enum',
      'default_value': 'none',
      'allowed_values': ['none', 'asc', 'desc'],
    },
  ],
};

class Api {
  final requests = <Uri>[];
  bool admin = false, empty = false;
  int failures = 0;
  Completer<void>? gate;
  Completer<http.Response>? pendingEventsPage;
  late final client = MockClient((request) async {
    requests.add(request.url);
    if (request.url.path.endsWith('/telemetry/events') &&
        request.url.queryParameters.containsKey('before') &&
        pendingEventsPage != null) {
      final pending = pendingEventsPage!;
      pendingEventsPage = null;
      return pending.future;
    }
    await gate?.future;
    Object data;
    if (failures > 0) {
      failures--;
      return http.Response(
        jsonEncode({
          'message': 'server detail',
          'data': {'error_number': 1038},
        }),
        503,
      );
    }
    switch (request.url.path.split('/').last) {
      case 'usage':
        data = {
          'window_hours': 24,
          'tokens': {'input': 1234, 'output': 56, 'total': 1290},
          'items': {'images': 2, 'audio': 3},
          'loyalty_weight': {
            'value': 1,
            'age': null,
            'frequency': null,
            'account_days': null,
            'sign_in_days_90': null,
          },
          'formula': '1 + age + frequency',
        };
      case 'timing':
        data = [
          for (final mode in ['fast', 'medium', 'deep'])
            for (final thinking in [false, true])
              {
                'kind': {'web_mode': mode, 'thinking': thinking},
                'expected_ms': thinking ? null : 1250,
              },
        ];
      case 'stats':
        data = empty
            ? []
            : [
                for (final mode in ['deep', 'fast'])
                  {
                    'kind': {'web_mode': mode, 'thinking': false},
                    'total_runs': mode == 'deep' ? 4 : 2,
                    'avg_latency_ms': 2500,
                    'avg_latency_seconds': 2.5,
                    'avg_input_tokens': 20,
                    'avg_output_tokens': 10,
                    'avg_total_tokens': 30,
                    'success_rate': .75,
                  },
              ];
      default:
        final before = request.url.queryParameters['before'];
        final start = before == null
            ? 0
            : (int.tryParse(before.split(':').last) ?? -1) + 1;
        final requestedLimit =
            int.tryParse(request.url.queryParameters['limit'] ?? '') ?? 20;
        final end = (start + requestedLimit).clamp(0, 41).toInt();
        data = empty
            ? []
            : [
                for (var i = start; i < end; i++)
                  {
                    'request_id': 'output:$i',
                    'output_id': 'output',
                    if (admin) 'user_uuid_id': 'user-$i',
                    'model': 'local-model',
                    'role': 'answer',
                    'input_tokens': i,
                    'output_tokens': 2,
                    'total_tokens': i + 2,
                    'started_at': '2026-11-10T10:00:00Z',
                    'finished_at': '2026-11-10T10:00:01Z',
                  },
              ];
    }
    return http.Response(
      jsonEncode({'message': '', 'data': data}),
      200,
      headers: {'content-type': 'application/json'},
    );
  });
}

class UnavailableReportsTemplateCatalog implements ReportsTemplateCatalog {
  int calls = 0;

  @override
  Future<reports.VisualTemplate> groupedBar({required String language}) async {
    calls++;
    throw const FormatException('The grouped_bar template is not published.');
  }
}

class PublishedReportsTemplateCatalog implements ReportsTemplateCatalog {
  @override
  Future<reports.VisualTemplate> groupedBar({required String language}) async =>
      reports.VisualTemplate.fromJson(_groupedBarTemplate());
}

Future<GoRouter> pump(
  WidgetTester tester,
  Api api,
  UsageView view, {
  Locale locale = const Locale('en'),
  double scale = 1,
  bool settle = true,
  ReportsTemplateCatalog? catalog,
}) async {
  tester.view.physicalSize = scale == 1
      ? const Size(1000, 950)
      : const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final controller = UsageController(
    api: CortexApi(baseUrl: 'https://api.test', client: api.client),
  );
  final router = GoRouter(
    initialLocation: view == UsageView.usage
        ? '/v1/usage'
        : '/v1/usage/${view.name}',
    routes: [
      for (final tab in UsageView.values)
        GoRoute(
          path: tab == UsageView.usage ? '/v1/usage' : '/v1/usage/${tab.name}',
          builder: (_, _) => Scaffold(
            body: UsageScreen(
              controller: controller,
              view: tab,
              reportsTemplates: catalog ?? UnavailableReportsTemplateCatalog(),
            ),
          ),
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      locale: locale,
      theme: cortexTheme(Brightness.dark),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: child!,
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return router;
}

void main() {
  testWidgets('usage shows API counters and unavailable loyalty parts', (
    tester,
  ) async {
    final api = Api();
    await pump(tester, api, UsageView.usage);
    expect(find.text('Your usage in the last 24 hours'), findsOneWidget);
    // Cards (#67): label and value; no value is an info message bar.
    Finder card(String label, String value) => find.ancestor(
      of: find.text(value),
      matching: find.ancestor(
        of: find.text(label),
        matching: find.byType(UsageCard),
      ),
    );
    expect(card('Input tokens', '1,234'), findsOneWidget);
    expect(card('Output tokens', '56'), findsOneWidget);
    expect(card('Images', '2'), findsOneWidget);
    expect(card('Audio items', '3'), findsOneWidget);
    expect(card('Weight', '1'), findsOneWidget);
    expect(find.text('Not available yet'), findsNWidgets(4));
    expect(
      find.descendant(
        of: find.byType(UsageCard),
        matching: find.byType(MessageBar),
      ),
      findsNWidgets(4),
    );
    expect(api.requests.single.path, '/telemetry/usage');
  });
  testWidgets('timing has six API kinds and paths change the selected tab', (
    tester,
  ) async {
    final api = Api();
    final router = await pump(tester, api, UsageView.timing);
    expect(find.byKey(const Key('fluent-table')), findsOneWidget);
    expect(find.text('Fast, thinking off'), findsOneWidget);
    expect(find.text('1.25 s'), findsWidgets);
    expect(find.text('Not available yet'), findsWidgets);
    expect(find.textContaining('thinking off'), findsNWidgets(3));
    await tester.tap(find.byKey(const Key('usage-tab-Events')));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/v1/usage/events');
    expect(api.requests.last.path, '/telemetry/events');
    expect(find.text('User'), findsNothing);
  });
  test('usage metric mapping preserves units and reports missing values', () {
    final row = GroupStats(const RunKind('deep', false), const {
      'total_runs': 0,
      'avg_latency_ms': 2500,
      'avg_input_tokens': 20,
      'avg_output_tokens': 10,
      'avg_total_tokens': 30,
      'success_rate': .75,
    });
    expect(UsageStatsMetric.totalRuns.valueFor(row), 0);
    expect(UsageStatsMetric.averageLatency.valueFor(row), 2.5);
    expect(UsageStatsMetric.averageInputTokens.valueFor(row), 20);
    expect(UsageStatsMetric.averageOutputTokens.valueFor(row), 10);
    expect(UsageStatsMetric.averageTotalTokens.valueFor(row), 30);
    expect(UsageStatsMetric.successRate.valueFor(row), 75);

    final partial = GroupStats(const RunKind('deep', false), const {
      'total_runs': 4,
      'avg_latency_ms': double.nan,
    });
    expect(UsageStatsMetric.totalRuns.valueFor(partial), 4);
    expect(UsageStatsMetric.averageLatency.valueFor(partial), isNull);
    expect(UsageStatsMetric.averageInputTokens.valueFor(partial), isNull);
  });

  testWidgets(
    'stats requires the published Reports template and has no native fallback',
    (tester) async {
      final catalog = UnavailableReportsTemplateCatalog();
      await pump(tester, Api(), UsageView.stats, catalog: catalog);
      expect(find.byKey(const Key('stats-metric')), findsOneWidget);
      expect(find.byKey(const Key('stats-card')), findsNothing);
      expect(find.text('Not available yet'), findsOneWidget);
      expect(catalog.calls, 1);
      expect(find.byKey(const Key('fluent-table')), findsNothing);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(catalog.calls, 2);
    },
  );
  testWidgets(
    'stats consumes the public catalog shape and mounts Reports chart',
    (tester) async {
      final catalogRequests = <Uri>[];
      final catalogClient = MockClient((request) async {
        catalogRequests.add(request.url);
        return http.Response(
          jsonEncode({
            'templates': [_groupedBarTemplate()],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      addTearDown(catalogClient.close);
      final catalog = ReportsTemplateCatalogApi(
        client: catalogClient,
        baseUrl: 'https://reports.test',
      );

      await pump(tester, Api(), UsageView.stats, catalog: catalog);
      expect(catalogRequests, hasLength(1));
      expect(catalogRequests.single.path, '/apps/reports/v1/templates');
      expect(catalogRequests.single.queryParameters, {
        'kind': 'chart',
        'lang': 'en',
      });
      expect(find.byKey(const Key('stats-card')), findsOneWidget);
      expect(find.byType(reports.ChartFrame), findsOneWidget);
      final frame = tester.widget<reports.ChartFrame>(
        find.byType(reports.ChartFrame),
      );
      expect(frame.page.visual?.template, 'grouped_bar');
      expect(frame.page.visual?.version, 1);
      expect(frame.page.visual?.options['sort'], 'none');
      expect(frame.showAxisTitles, isTrue);
      expect(frame.subtitle, '2 - 4');
      expect(frame.page.rows.map((row) => row['kind']).toList(), [
        'Deep, thinking off',
        'Fast, thinking off',
      ]);
      expect(frame.page.rows.map((row) => row['value']).toList(), [4, 2]);

      final statsContext = tester.element(find.byKey(const Key('stats-card')));
      final chartContext = tester.element(find.byType(reports.ChartFrame));
      final reportPalette = Theme.of(
        chartContext,
      ).extension<reports.ReportPalette>();
      expect(reportPalette, isNotNull);
      final expectedPalette = Palette.from(statsContext);
      expect(reportPalette!.accent, expectedPalette.brandPurple);
      expect(reportPalette.series.take(3).toList(), [
        expectedPalette.brandPurple,
        expectedPalette.brandCyan,
        expectedPalette.brandGreen,
      ]);
      expect(find.byType(reports.VerticalBarChart), findsOneWidget);
      expect(frame.axisDimensionName, 'kind');
      expect(frame.axisMeasureName, 'value');
      expect(reportPalette.textPrimary, expectedPalette.text);

      await tester.tap(find.text('Show as table'));
      await tester.pumpAndSettle();
      expect(find.text('Show as chart'), findsOneWidget);
      expect(find.byType(reports.ChartFrame), findsOneWidget);
      expect(find.text('Deep, thinking off'), findsOneWidget);
      expect(find.text('Fast, thinking off'), findsOneWidget);
      expect(find.text('4'), findsWidgets);
      expect(find.text('2'), findsWidgets);
    },
  );
  testWidgets('events pages stay bounded and forward the server cursor', (
    tester,
  ) async {
    final api = Api()..admin = true;
    await pump(tester, api, UsageView.events);
    expect(find.text('User'), findsOneWidget);
    expect(find.text('user-0'), findsOneWidget);
    final next = find.byKey(const Key('events-page-next'));
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(api.requests.last.queryParameters, {
      'limit': '21',
      'before': 'output:19',
    });

    final table = tester.widget<FluentTable>(
      find.byKey(const Key('events-table')),
    );
    expect(table.rows.length, 20);
    expect(find.text('output:0'), findsNothing);
    expect(find.text('output:20'), findsOneWidget);

    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(api.requests.last.queryParameters, {
      'limit': '21',
      'before': 'output:39',
    });
    expect(
      tester.widget<FluentTable>(find.byKey(const Key('events-table'))).rows,
      hasLength(1),
    );

    final previous = find.byKey(const Key('events-page-previous'));
    await tester.ensureVisible(previous);
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(api.requests.last.queryParameters, {
      'limit': '21',
      'before': 'output:19',
    });
    expect(
      tester.widget<FluentTable>(find.byKey(const Key('events-table'))).rows,
      hasLength(20),
    );
    expect(find.text('output:20'), findsOneWidget);

    final first = find.byKey(const Key('events-page-previous'));
    await tester.ensureVisible(first);
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(api.requests.last.queryParameters, {'limit': '21'});
    expect(find.text('output:0'), findsOneWidget);
  });
  testWidgets('events page retry repeats the same cursor after failure', (
    tester,
  ) async {
    final api = Api()..admin = true;
    await pump(tester, api, UsageView.events);
    api.failures = 1;
    await tester.ensureVisible(find.byKey(const Key('events-page-next')));
    await tester.tap(find.byKey(const Key('events-page-next')));
    await tester.pumpAndSettle();
    expect(find.text('Telemetry data could not be loaded'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(api.requests.last.queryParameters, {
      'limit': '21',
      'before': 'output:19',
    });
    expect(find.text('user-20'), findsOneWidget);
    expect(find.text('user-0'), findsNothing);
  });
  testWidgets('stale events page cannot replace a newer telemetry tab', (
    tester,
  ) async {
    final pending = Completer<http.Response>();
    final api = Api()..pendingEventsPage = pending;
    final catalogClient = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'templates': [_groupedBarTemplate()],
        }),
        200,
        headers: {'content-type': 'application/json'},
      ),
    );
    addTearDown(catalogClient.close);
    final catalog = ReportsTemplateCatalogApi(
      client: catalogClient,
      baseUrl: 'https://reports.test',
    );
    final router = await pump(tester, api, UsageView.events, catalog: catalog);
    void expectStatsData() {
      expect(find.byType(reports.ChartFrame), findsOneWidget);
      final frame = tester.widget<reports.ChartFrame>(
        find.byType(reports.ChartFrame),
      );
      expect(frame.page.visual?.template, 'grouped_bar');
      expect(frame.page.rows.map((row) => row['value']).toList(), [4, 2]);
    }

    final next = find.byKey(const Key('events-page-next'));
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pump();

    router.go('/v1/usage/stats');
    await tester.pumpAndSettle();
    expectStatsData();

    pending.complete(
      http.Response(
        jsonEncode({'message': '', 'data': <Object>[]}),
        200,
        headers: {'content-type': 'application/json'},
      ),
    );
    await tester.pumpAndSettle();
    expectStatsData();
    expect(find.byKey(const Key('events-table')), findsNothing);
  });
  testWidgets('loading, failure retry and empty stats retain their states', (
    tester,
  ) async {
    final api = Api()
      ..gate = Completer<void>()
      ..failures = 1;
    await pump(tester, api, UsageView.stats, settle: false);
    expect(find.byType(reports.ChartFrame), findsNothing);
    expect(find.byType(SkeletonBox), findsOneWidget);
    api.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Telemetry data could not be loaded'), findsOneWidget);
    api.empty = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No usage records yet'), findsOneWidget);
  });
  testWidgets('all four views support EN, PT-BR and TH at 200 percent', (
    tester,
  ) async {
    for (final locale in [
      const Locale('en'),
      const Locale('pt', 'BR'),
      const Locale('th'),
    ]) {
      for (final view in UsageView.values) {
        await tester.pumpWidget(const SizedBox());
        await pump(tester, Api()..admin = true, view, locale: locale, scale: 2);
        expect(tester.takeException(), isNull, reason: '$locale $view');
        if (view == UsageView.usage) {
          final expected = switch (locale.languageCode) {
            'pt' => 'Seu uso nas últimas 24 horas',
            'th' => 'การใช้งานของคุณใน 24 ชั่วโมงที่ผ่านมา',
            _ => 'Your usage in the last 24 hours',
          };
          expect(find.text(expected), findsOneWidget);
        }
      }
    }
  });
}

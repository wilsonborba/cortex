import 'dart:async';

import 'shell/chat_defaults_page.dart';
import 'shell/settings_page.dart';
import '../../domain/models/telemetry.dart';
import '../../domain/services/usage_controller.dart';
import 'screens/usage/usage_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../dal/local/legal_consent_store.dart';
import '../../dal/remote/android_download_api.dart';
import '../../dal/remote/auth_api_adapter.dart';
import '../../dal/remote/cortex_api.dart';
import '../../dal/remote/legal_api_adapter.dart';
import '../../dal/remote/reports_template_catalog_api.dart';
import '../../domain/services/auth_service.dart';
import '../../domain/services/session_controller.dart';
import '../../l10n/generated/app_localizations.dart';
import 'screens/basic_pages.dart';
import '../../domain/services/chat_list_controller.dart';
import '../../domain/services/memory_controller.dart';
import '../../domain/services/persona_controller.dart';
import 'screens/personas/persona_page.dart';
import 'screens/chat/chat_list.dart';
import 'screens/chat/chat_screen.dart';
import 'screens/memory/memory_screen.dart';
import 'shell/app_shell.dart';
import 'shell/details_panel.dart';
import 'shell/legal_acceptance_panel.dart';
import 'screens/landing/landing_page.dart';
import 'screens/native_entry.dart';
import '../../core/utils/platform.dart';
import '../../dal/remote/remote_cli_api.dart';
import '../../domain/services/remote_cli_controller.dart';
import '../../domain/services/remote_cli_gateway.dart';
import 'screens/remote/remote_sessions_screen.dart';

const homeSections = {
  'overview',
  'downloads',
  'how-it-works',
  'memory',
  'engineering',
  'faq',
};
const _protected = [
  '/v1/chats',
  '/v1/memory',
  '/v1/personas',
  '/v1/usage',
  '/v1/remote',
  '/v1/settings',
];
final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);

/// The new Settings path of an old Memory or Personas path, with its query.
String _moved(Uri uri, String old) => uri
    .replace(path: uri.path.replaceFirst('/v1/$old', '/v1/settings/$old'))
    .toString();

bool isProtected(String path) =>
    _protected.any((p) => path == p || path.startsWith('$p/'));

/// Every screen has a path (28.1, 28.5). Screen content comes in #29 to #34.
GoRouter buildRouter({
  required SessionController session,
  required AuthService auth,
  DetailsController? details,
  Widget Function(BuildContext, String)? screen,
  String initialLocation = '/v1/home',
  bool? isNativeApp,
  CortexApi? api,
  RemoteCliGateway? remoteGateway,
  ReportsTemplateCatalog? reportsTemplates,
  Future<String?> Function()? emailLoader,
  Future<UserAccountInfo?> Function()? accountLoader,
  Future<AndroidDownloadAvailability> Function()? androidDownloadLoader,
  LegalApiAdapter? legalApi,
  LegalConsentStore? legalConsentStore,
  bool enableLegalAcceptance = false,
  Future<void> Function()? onSignedOut,
}) {
  final panel = details ?? DetailsController();
  final useNativeEntry = isNativeApp ?? isNativeAppPlatform;
  final cortex = api ?? CortexApi();
  Future<bool?>? sessionCheck;
  int? sessionCheckRevision;
  Future<void> recheckSession() async {
    if (!session.signedIn) return;
    final revision = session.revision;
    var pending = sessionCheck;
    if (pending == null || sessionCheckRevision != revision) {
      pending = auth.validateSession();
      sessionCheck = pending;
      sessionCheckRevision = revision;
    }
    try {
      if (await pending == false) {
        await session.rejectGatewaySession(expectedRevision: revision);
      }
    } finally {
      if (identical(sessionCheck, pending)) {
        sessionCheck = null;
        sessionCheckRevision = null;
      }
    }
  }

  cortex.onMissingSession = recheckSession;
  final legalClient = enableLegalAcceptance
      ? legalApi ?? LegalApiAdapter(onMissingSession: recheckSession)
      : null;
  final chats = ChatListController(api: cortex);
  final memory = MemoryController(api: cortex);
  final personas = PersonaController(api: cortex);
  final usage = UsageController(api: cortex);
  final remoteClient = remoteGateway ?? RemoteCliApi(filesApi: cortex);
  if (remoteClient is RemoteCliApi) {
    remoteClient.onMissingSession = recheckSession;
  }
  final remote = RemoteCliController(gateway: remoteClient);
  late final GoRouter router;
  var userEventsEpoch = 0;
  StreamSubscription<dynamic>? userEventsSub;
  void syncUserEvents() {
    userEventsEpoch++;
    final epoch = userEventsEpoch;
    unawaited(userEventsSub?.cancel());
    userEventsSub = null;
    if (!session.signedIn || screen != null) return;
    userEventsSub = cortex.userEvents().listen(
      (event) {
        if (epoch != userEventsEpoch) return;
        if (event.name == 'chat_deleted') {
          final deletedId = '${event.data['session_id'] ?? ''}';
          if (deletedId.isEmpty) return;
          chats.removeDeletedChat(deletedId);
          unawaited(remote.handleRemoteChatDeleted(deletedId));
          final loc = router.routerDelegate.currentConfiguration.uri.path;
          if (loc == '/v1/chats/$deletedId' ||
              loc.startsWith('/v1/chats/$deletedId/')) {
            router.go('/v1/chats');
          }
        }
      },
      onError: (Object _) {},
      cancelOnError: true,
    );
  }

  session.addListener(syncUserEvents);
  Future<void> signOut() async {
    if (onSignedOut != null) {
      await onSignedOut();
    }
    await auth.signOut();
    await session.refresh();
  }

  Widget screenPage(
    BuildContext c,
    String Function(AppLocalizations) title,
    Widget Function() build,
  ) => screen?.call(c, title(AppLocalizations.of(c))) ?? build();
  Widget uuidPage(
    GoRouterState s,
    List<String> keys,
    Widget Function() build,
  ) => keys.every((k) => _uuid.hasMatch(s.pathParameters[k] ?? ''))
      ? build()
      : const NotFoundPage();
  // Public pages follow the session (#75): with a session the header shows
  // the account menu and "Start a chat" opens the chats with no new login.
  final resolvedAccountLoader =
      accountLoader ??
      (emailLoader != null
          ? () async => UserAccountInfo(email: await emailLoader())
          : auth.adapter.currentAccount);
  Widget landing(BuildContext c, {Key? key, String? section}) =>
      ListenableBuilder(
        key: key,
        listenable: session,
        builder: (c, _) => LandingPage(
          section: section,
          signedIn: session.signedIn,
          onSignIn: () => auth.signIn(returnPath: '/v1/chats'),
          androidDownloadLoader: androidDownloadLoader,
          onOpenApp: () => GoRouter.of(c).go('/v1/chats'),
          onLogOut: signOut,
          emailLoader: emailLoader ?? auth.adapter.currentEmail,
          accountLoader: resolvedAccountLoader,
        ),
      );
  router = GoRouter(
    initialLocation: initialLocation,
    refreshListenable: session,
    errorBuilder: (_, _) => const NotFoundPage(),
    redirect: (context, state) {
      final path = state.uri.path;
      if (path == '/v1/entry' && session.signedIn) return '/v1/chats';
      if (isProtected(path) && !session.signedIn) {
        return Uri(
          path: useNativeEntry ? '/v1/entry' : '/v1/login',
          queryParameters: {'from': state.uri.toString()},
        ).toString();
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/v1/home'),
      GoRoute(path: '/overview', redirect: (_, _) => '/v1/home/overview'),
      GoRoute(path: '/downloads', redirect: (_, _) => '/v1/home/downloads'),
      // Memory and Personas moved into Settings (#62); old paths redirect.
      for (final old in ['memory', 'personas'])
        GoRoute(
          path: '/v1/$old',
          redirect: (_, s) => _moved(s.uri, old),
          routes: [
            GoRoute(path: ':rest', redirect: (_, s) => _moved(s.uri, old)),
          ],
        ),
      GoRoute(
        path: '/sync',
        builder: (_, s) => SyncPage(auth: auth, session: session, uri: s.uri),
      ),
      GoRoute(
        path: '/v1/login',
        builder: (_, s) => LoginRedirectPage(
          auth: auth,
          from: s.uri.queryParameters['from'] ?? '/v1/chats',
        ),
      ),
      GoRoute(path: '/v1/home', builder: (c, _) => landing(c)),
      GoRoute(
        path: '/v1/entry',
        builder: (_, _) => NativeEntryPage(
          auth: auth,
          session: session,
          consentStore: legalConsentStore,
        ),
      ),
      // Flat public paths: each page contains only its own subject.
      GoRoute(
        path: '/v1/home/:section',
        builder: (c, s) => homeSections.contains(s.pathParameters['section'])
            ? landing(
                c,
                key: ValueKey(s.pathParameters['section']),
                section: s.pathParameters['section'],
              )
            : const NotFoundPage(),
      ),
      ShellRoute(
        builder: (c, s, child) => AppShell(
          location: s.uri.path,
          legalEnabled: legalClient != null && session.signedIn,
          legalPanel: legalClient == null
              ? null
              : LegalAcceptancePanel(
                  location: s.uri.path,
                  enabled: session.signedIn,
                  api: legalClient,
                  consentStore: legalConsentStore,
                ),
          emailLoader: emailLoader ?? auth.adapter.currentEmail,
          accountLoader: resolvedAccountLoader,
          legalConsentStore: legalConsentStore,
          details: panel,
          onLogOut: signOut,
          // Test screens replace the content, so they get no live list.
          chatList: screen == null
              ? ChatList(controller: chats, location: s.uri.path)
              : null,
          child: child,
        ),
        routes: [
          // Settings tabs (#62): General, Memory and Personas, each with a path.
          ShellRoute(
            builder: (_, s, child) =>
                SettingsFrame(location: s.uri.path, child: child),
            routes: [
              GoRoute(
                path: '/v1/settings',
                builder: (_, _) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'chats',
                    builder: (c, _) => screenPage(
                      c,
                      (l) => l.settingsChats,
                      () => ChatDefaultsPage(api: cortex),
                    ),
                  ),
                  GoRoute(
                    path: 'memory',
                    pageBuilder: (c, s) => NoTransitionPage(
                      key: const ValueKey('memory-page'),
                      child: screenPage(
                        c,
                        (l) => l.memory,
                        () => MemoryScreen(controller: memory),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'memory/:node_id',
                    pageBuilder: (c, s) => NoTransitionPage(
                      key: const ValueKey('memory-page'),
                      child: screenPage(
                        c,
                        (l) => l.memory,
                        () => MemoryScreen(
                          controller: memory,
                          nodeId: s.pathParameters['node_id'],
                        ),
                      ),
                    ),
                  ),
                  // Personas: master and detail (#66).
                  GoRoute(
                    path: 'personas',
                    builder: (c, _) => screenPage(
                      c,
                      (l) => l.personas,
                      () => PersonasPage(controller: personas, api: cortex),
                    ),
                  ),
                  GoRoute(
                    path: 'personas/new',
                    builder: (c, _) => screenPage(
                      c,
                      (l) => l.newPersona,
                      () => PersonasPage(
                        controller: personas,
                        api: cortex,
                        creating: true,
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'personas/:persona_id',
                    builder: (c, state) => screenPage(
                      c,
                      (l) => l.personas,
                      () => PersonasPage(
                        controller: personas,
                        api: cortex,
                        id: state.pathParameters['persona_id'],
                      ),
                    ),
                  ),
                  GoRoute(
                    path: 'personas/:persona_id/edit',
                    builder: (c, state) => screenPage(
                      c,
                      (l) => l.editPersona,
                      () => PersonasPage(
                        controller: personas,
                        api: cortex,
                        id: state.pathParameters['persona_id'],
                        edit: true,
                      ),
                    ),
                  ),
                  for (final view in UsageView.values)
                    GoRoute(
                      path: view == UsageView.usage
                          ? 'usage'
                          : 'usage/${view.name}',
                      builder: (c, _) => screenPage(
                        c,
                        (l) => viewTitle(l, view),
                        () => UsageScreen(
                          controller: usage,
                          view: view,
                          reportsTemplates: reportsTemplates,
                          basePath: '/v1/settings/usage',
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          // Flat routes: one chat screen per path, never a stacked new-chat page.
          GoRoute(
            path: '/v1/chats',
            builder: (c, _) => screenPage(
              c,
              (l) => l.chats,
              () => ChatScreen(
                key: const ValueKey('new'),
                api: cortex,
                details: panel,
                chats: chats,
              ),
            ),
          ),
          GoRoute(
            path: '/v1/chats/temporary',
            builder: (c, _) => screenPage(
              c,
              (l) => l.temporaryChat,
              () => ChatScreen(
                key: const ValueKey('temporary'),
                api: cortex,
                details: panel,
                temporary: true,
              ),
            ),
          ),
          GoRoute(
            path: '/v1/chats/:session_id',
            builder: (c, s) => uuidPage(
              s,
              ['session_id'],
              () => screenPage(
                c,
                (l) => l.chats,
                () => ChatScreen(
                  key: ValueKey(s.pathParameters['session_id']),
                  api: cortex,
                  details: panel,
                  chats: chats,
                  sessionId: s.pathParameters['session_id'],
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/v1/chats/:session_id/outputs/:output_id',
            builder: (c, s) => uuidPage(
              s,
              ['session_id', 'output_id'],
              () => screenPage(
                c,
                (l) => l.output,
                () => ChatScreen(
                  key: ValueKey(s.pathParameters['session_id']),
                  api: cortex,
                  details: panel,
                  chats: chats,
                  sessionId: s.pathParameters['session_id'],
                ),
              ),
            ),
          ),
          for (final view in UsageView.values)
            GoRoute(
              path: view == UsageView.usage
                  ? '/v1/usage'
                  : '/v1/usage/${view.name}',
              builder: (c, _) => screenPage(
                c,
                (l) => viewTitle(l, view),
                () => UsageScreen(
                  controller: usage,
                  view: view,
                  reportsTemplates: reportsTemplates,
                ),
              ),
            ),
          GoRoute(
            path: '/v1/remote',
            builder: (c, _) => screenPage(
              c,
              (l) => l.remoteSessionsTitle,
              () => RemoteSessionsScreen(
                controller: remote,
                transcribeVoice: cortex.transcribeVoice,
              ),
            ),
          ),
        ],
      ),
    ],
  );
  syncUserEvents();
  return router;
}

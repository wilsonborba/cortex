import 'dart:async';

import 'presentation/frontend/widgets/common/connection_banner.dart';
import 'presentation/frontend/widgets/common/states.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'dal/remote/auth_api_adapter.dart';
import 'dal/remote/legal_api_adapter.dart';
import 'domain/services/auth_service.dart';
import 'domain/services/session_controller.dart';
import 'domain/services/session_service.dart';
import 'dal/local/legal_consent_store.dart';
import 'dal/local/native_session_store.dart';
import 'l10n/generated/app_localizations.dart';
import 'presentation/frontend/preferences.dart';
import 'presentation/frontend/router.dart';
import 'presentation/frontend/theme/theme.dart';
import 'core/utils/platform.dart';

class CortexApp extends StatefulWidget {
  const CortexApp({
    super.key,
    this.session,
    this.auth,
    this.initialLocation,
    this.nativePlatformForTesting,
    this.nativeSessionStoreForTesting,
    this.authApiAdapterForTesting,
    this.legalApiForTesting,
    this.routerScreenForTesting,
  });
  final SessionController? session;
  final AuthService? auth;
  final String? initialLocation;

  /// Allows the production app wiring to be exercised at the OS boundary.
  /// It accepts only a real supported OS label; unknown values stay unsupported.
  @visibleForTesting
  final String? Function()? nativePlatformForTesting;

  @visibleForTesting
  final NativeSessionStore? nativeSessionStoreForTesting;

  @visibleForTesting
  final AuthApiAdapter? authApiAdapterForTesting;

  @visibleForTesting
  final LegalApiAdapter? legalApiForTesting;

  @visibleForTesting
  final Widget Function(BuildContext, String)? routerScreenForTesting;

  @override
  State<CortexApp> createState() => _CortexAppState();
}

class _CortexAppState extends State<CortexApp> {
  late final String? _nativePlatform = widget.nativePlatformForTesting == null
      ? nativeAppPlatform
      : nativeAppPlatformForOperatingSystem(
          widget.nativePlatformForTesting!.call(),
        );
  late final NativeSessionStore _nativeSessionStore =
      widget.nativeSessionStoreForTesting ?? const NativeSessionStore();
  late final LegalConsentStore _legalConsentStore = LegalConsentStore(
    nativeStore: _nativeSessionStore,
  );
  late final SessionService _sessionService = SessionService(
    isNative: _nativePlatform != null,
    sessionStore: _nativeSessionStore,
  );
  late final SessionController _session =
      widget.session ?? SessionController(service: _sessionService);
  late final AuthService _auth =
      widget.auth ??
      AuthService(
        widget.authApiAdapterForTesting ??
            AuthApiAdapter(
              sessionStore: _nativeSessionStore,
              nativePlatform: () => _nativePlatform,
            ),
        session: _sessionService,
      );
  GoRouter? _router;
  late final _preferences = Preferences(
    nativeStore: _nativePlatform != null ? _nativeSessionStore : null,
  );
  VoidCallback? _routeListener;

  static bool _isRestorableNativeRoute(String? route) {
    if (route == null || route.trim().isEmpty) return false;
    final path = Uri.tryParse(route.trim())?.path ?? '';
    if (path == '/v1/chats/temporary') return false;
    return isProtected(path);
  }

  @override
  void initState() {
    super.initState();
    // Capture the browser route before the asynchronous session check.
    final browserUri = Uri.base;
    final defaultInitialLocation =
        widget.initialLocation ??
        (kIsWeb
            ? '${browserUri.path}${browserUri.hasQuery ? '?${browserUri.query}' : ''}'
            : _nativePlatform != null
            ? '/v1/entry'
            : WidgetsBinding.instance.platformDispatcher.defaultRouteName);
    // The first redirect needs the real session state.
    Future<void>(() async {
      if (_nativePlatform != null) {
        unawaited(_preferences.loadNative().catchError((_) {}));
      }
      await _session.refresh().catchError((_) {});
      String? restoredRoute;
      if (_nativePlatform != null &&
          _session.signedIn &&
          widget.initialLocation == null) {
        try {
          final saved = await _nativeSessionStore
              .readLastNativeRoute()
              .timeout(const Duration(seconds: 2));
          if (_isRestorableNativeRoute(saved)) {
            restoredRoute = saved;
          }
        } catch (_) {
          // Never stall app startup if OS storage is unavailable.
        }
      }
      if (!mounted) return;
      final builtRouter = buildRouter(
        session: _session,
        auth: _auth,
        initialLocation: restoredRoute ?? defaultInitialLocation,
        isNativeApp: _nativePlatform != null,
        screen: widget.routerScreenForTesting,
        enableLegalAcceptance: true,
        legalApi: widget.legalApiForTesting,
        legalConsentStore: _legalConsentStore,
        onSignedOut: _nativePlatform != null
            ? _nativeSessionStore.clearLastNativeRoute
            : null,
      );
      if (_nativePlatform != null) {
        void onRouteChanged() {
          if (!_session.signedIn) return;
          final delegateUri = builtRouter.routerDelegate.currentConfiguration.uri;
          final uri = delegateUri.path.isNotEmpty
              ? delegateUri
              : builtRouter.routeInformationProvider.value.uri;
          final loc = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
          if (_isRestorableNativeRoute(loc)) {
            _nativeSessionStore.writeLastNativeRoute(loc);
          }
        }
        _routeListener = onRouteChanged;
        builtRouter.routeInformationProvider.addListener(onRouteChanged);
        builtRouter.routerDelegate.addListener(onRouteChanged);
      }
      setState(() {
        _router = builtRouter;
      });
    });
  }

  @override
  void dispose() {
    if (_router != null && _routeListener != null) {
      _router!.routeInformationProvider.removeListener(_routeListener!);
      _router!.routerDelegate.removeListener(_routeListener!);
    }
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const delegates = [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];
    final router = _router;
    if (router == null) {
      return MaterialApp(
        theme: cortexTheme(Brightness.light),
        darkTheme: cortexTheme(Brightness.dark),
        localizationsDelegates: delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Center(child: SkeletonBox(width: 240))),
        builder: (context, child) => ConnectionBanner(child: child!),
      );
    }
    return PreferencesScope(
      preferences: _preferences,
      child: ListenableBuilder(
        listenable: _preferences,
        builder: (_, _) => MaterialApp.router(
          restorationScopeId: 'asodya_cortex',
          title: 'Cortex',
          builder: (context, child) => ConnectionBanner(child: child!),
          routerConfig: router,
          locale: _preferences.locale,
          themeMode: _preferences.theme,
          theme: cortexTheme(Brightness.light),
          darkTheme: cortexTheme(Brightness.dark),
          localizationsDelegates: delegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
  }
}

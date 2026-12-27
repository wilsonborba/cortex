import 'dart:async';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/logs.dart';
import '../../../core/settings.dart';
import '../../../dal/local/desktop_installation.dart';
import '../../../dal/local/legal_consent_store.dart';
import '../../../dal/remote/auth_api_adapter.dart';
import '../../../domain/services/auth_service.dart';
import '../../../domain/services/session_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/tokens.dart';
import '../widgets/common/desktop_update_dialog.dart';
import '../widgets/common/surfaces.dart';

/// Native entry and 3-step onboarding with mandatory legal consent gate (`AS3.NATIVE.01`).
///
/// Flow:
/// - If a pending browser handoff exists, resumes the match-code finish flow.
/// - If pre-login legal consent (`domain.legal::anon_acknowledged`) is already
///   saved, opens directly on the branded Sign-In screen.
/// - Otherwise presents 3 steps (Steps 1 and 2 skippable via Skip) ending on
///   Step 3 where Privacy Policy and Terms of Service must be accepted before
///   continuing to Sign In.
class NativeEntryPage extends StatefulWidget {
  const NativeEntryPage({
    super.key,
    required this.auth,
    required this.session,
    this.consentStore,
  });

  final AuthService auth;
  final SessionController session;
  final LegalConsentStore? consentStore;

  @override
  State<NativeEntryPage> createState() => _NativeEntryPageState();
}

class _NativeEntryPageState extends State<NativeEntryPage>
    with WidgetsBindingObserver {
  late final LegalConsentStore _consentStore =
      widget.consentStore ?? const LegalConsentStore();

  NativeLoginAttempt? _attempt;
  bool _busy = false;
  bool _restoring = true;
  bool _restoreFailed = false;
  bool _storageUnavailable = false;
  String? _message;

  bool _legalAcknowledged = false;
  int _onboardingStep = 0;
  bool _acceptedTerms = false;
  bool _acceptedPrivacy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restore();
    if (widget.session.signedIn) _openChats();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _attempt != null && !_busy) {
      _checkStatus();
    }
  }

  Future<void> _restore() async {
    if (mounted) {
      setState(() {
        _restoring = true;
        _restoreFailed = false;
        _storageUnavailable = false;
        _message = null;
      });
    }
    try {
      final acknowledged = await _consentStore.isAcknowledged();
      final pending = await widget.auth.restoreNativeLogin();
      if (mounted) {
        setState(() {
          _legalAcknowledged = acknowledged || pending != null;
          _attempt = pending;
          _restoring = false;
        });
        if (pending != null) _checkStatus();
      }
    } catch (error) {
      AppLogger.warning(
        'Native sign-in storage/restore failed (${error.runtimeType})',
      );
      if (mounted) {
        setState(() {
          _restoreFailed = true;
          _storageUnavailable = error is PlatformException;
          _message = _storageUnavailable
              ? AppLocalizations.of(context).nativeStorageUnavailable
              : AppLocalizations.of(context).nativeRestoreUnavailable;
          _restoring = false;
        });
      }
    }
  }

  Future<void> _start() async {
    if (!_legalAcknowledged) {
      if (!_acceptedTerms || !_acceptedPrivacy) return;
      await _consentStore.savePreLoginAcceptance();
      if (mounted) {
        setState(() => _legalAcknowledged = true);
      }
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final attempt = await widget.auth.startNativeLogin();
      if (mounted) setState(() => _attempt = attempt);
    } catch (error) {
      AppLogger.warning('Native login start failed (${error.runtimeType})');
      if (mounted) {
        setState(
          () => _message = AppLocalizations.of(context).nativeLoginStartError,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkStatus() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final status = await widget.auth.checkNativeLogin();
      if (!mounted) return;
      setState(() {
        _message = status == 'done'
            ? AppLocalizations.of(context).nativeBrowserOpened
            : status == 'cancelled'
            ? AppLocalizations.of(context).nativeLoginCancelled
            : null;
      });
    } on NativeHandoffException catch (error) {
      await _handleHandoffError(error);
    } catch (_) {
      if (mounted) {
        setState(
          () => _message = AppLocalizations.of(context).nativeLoginError,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final location = await widget.auth.finishNativeLogin();
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            location == null
                ? l.nativeLoggedIn
                : l.nativeLoggedInFrom(location),
          ),
        ),
      );
      await widget.session.refresh();
      _openChats();
    } on NativeHandoffException catch (error) {
      await _handleHandoffError(error);
    } catch (_) {
      if (mounted) {
        setState(
          () => _message = AppLocalizations.of(context).nativeLoginError,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.auth.cancelNativeLogin();
      if (mounted) {
        setState(() {
          _attempt = null;
          _message = AppLocalizations.of(context).nativeLoginCancelled;
        });
      }
    } on NativeHandoffException catch (error) {
      await _handleHandoffError(error);
    } catch (_) {
      if (mounted) {
        setState(
          () => _message = AppLocalizations.of(context).nativeLoginError,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _localizedError(String code) {
    final l = AppLocalizations.of(context);
    return switch (code) {
      'HANDOFF_NOT_FINISHED' => l.nativeLoginNotFinished,
      'HANDOFF_EXPIRED' => l.nativeLoginExpired,
      'LOGIN_REFUSED_NETWORK' => l.nativeLoginRefused,
      'HANDOFF_CANCELLED' => l.nativeLoginCancelled,
      'HANDOFF_USED' => l.nativeLoginUsed,
      'TIMEOUT' => l.nativeLoginError,
      _ => l.nativeLoginError,
    };
  }

  Future<void> _handleHandoffError(NativeHandoffException error) async {
    if (const {
      'HANDOFF_EXPIRED',
      'HANDOFF_CANCELLED',
      'HANDOFF_USED',
      'LOGIN_REFUSED_NETWORK',
    }.contains(error.code)) {
      await widget.auth.discardNativeLogin();
      if (mounted) {
        setState(() {
          _attempt = null;
          _message = _localizedError(error.code);
        });
      }
    } else if (mounted) {
      setState(() => _message = _localizedError(error.code));
    }
  }

  void _openChats() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go('/v1/chats');
    });
  }

  Future<void> _openUrl(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Widget _buildOnboarding(BuildContext context, AppLocalizations l, Palette p) {
    final canSignIn =
        _acceptedTerms &&
        _acceptedPrivacy &&
        !_busy &&
        !_restoring &&
        !_restoreFailed;
    final brightness = Theme.of(context).brightness;
    final iconRef = AsodyaCyber3dCatalog.resolveIconById(
      AsodyaCyber3dIconId.shield,
      brightness: brightness,
    );

    return Column(
      key: const Key('native-onboarding'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              l.onboardingStepLabel(_onboardingStep + 1, 3),
              key: const Key('onboarding-step-label'),
              style: TextStyles.caption1Strong.copyWith(color: p.muted),
            ),
            const Spacer(),
            if (_onboardingStep < 2)
              TextButton(
                key: const Key('onboarding-skip'),
                onPressed: () => setState(() => _onboardingStep = 2),
                child: Text(l.onboardingSkip),
              ),
          ],
        ),
        const SizedBox(height: Space.s8),
        Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: Space.s6),
              Expanded(
                child: Container(
                  height: 3,
                  color: i <= _onboardingStep ? p.brandForeground1 : p.divider,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: Space.s24),
        if (_onboardingStep == 0) ...[
          const Center(
            child: AsodyaFloatingAvatar(
              castMember: AsodyaCastMember.robot,
              pose: AsodyaCastPose.welcome,
              height: 176,
            ),
          ),
          const SizedBox(height: Space.s20),
          Text(
            l.nativeWelcomeTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: Space.s8),
          Text(
            l.nativeWelcomeBody,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: Space.s24),
          FilledButton(
            key: const Key('onboarding-next'),
            onPressed: () => setState(() => _onboardingStep = 1),
            child: Text(l.onboardingNext),
          ),
        ] else if (_onboardingStep == 1) ...[
          Center(
            child: SizedBox(
              width: 96,
              height: 96,
              child: Image.asset(
                iconRef.assetPath,
                package: iconRef.packageName,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ),
          const SizedBox(height: Space.s20),
          Text(
            l.onboardingFeaturesTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: Space.s8),
          Text(
            l.onboardingFeaturesBody,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: Space.s24),
          Row(
            children: [
              OutlinedButton(
                key: const Key('onboarding-back'),
                onPressed: () => setState(() => _onboardingStep = 0),
                child: Text(l.onboardingBack),
              ),
              const SizedBox(width: Space.s12),
              Expanded(
                child: FilledButton(
                  key: const Key('onboarding-next'),
                  onPressed: () => setState(() => _onboardingStep = 2),
                  child: Text(l.onboardingNext),
                ),
              ),
            ],
          ),
        ] else ...[
          Text(
            l.onboardingLegalTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: Space.s8),
          Text(
            l.onboardingLegalBody,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: Space.s20),
          AppCard(
            accentEdge: AsodyaAccentEdge.left,
            accentColor: p.brandPurple,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppCheckbox(
                        key: const Key('onboarding-terms-checkbox'),
                        value: _acceptedTerms,
                        onChanged: (v) =>
                            setState(() => _acceptedTerms = v),
                        label: l.onboardingAcceptTerms,
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('onboarding-read-terms'),
                      onPressed: () =>
                          unawaited(_openUrl(AppSettings.asodyaTermsUrl)),
                      icon: const AppIcon(
                        AppIcons.externalLink,
                        size: IconSizes.small,
                      ),
                      label: Text(l.legalRead),
                    ),
                  ],
                ),
                const Divider(),
                Row(
                  children: [
                    Expanded(
                      child: AppCheckbox(
                        key: const Key('onboarding-privacy-checkbox'),
                        value: _acceptedPrivacy,
                        onChanged: (v) =>
                            setState(() => _acceptedPrivacy = v),
                        label: l.onboardingAcceptPrivacy,
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('onboarding-read-privacy'),
                      onPressed: () =>
                          unawaited(_openUrl(AppSettings.asodyaPrivacyUrl)),
                      icon: const AppIcon(
                        AppIcons.externalLink,
                        size: IconSizes.small,
                      ),
                      label: Text(l.legalRead),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.s24),
          Row(
            children: [
              OutlinedButton(
                key: const Key('onboarding-back'),
                onPressed: () => setState(() => _onboardingStep = 1),
                child: Text(l.onboardingBack),
              ),
              const SizedBox(width: Space.s12),
              Expanded(
                child: FilledButton(
                  key: const Key('native-sign-in-button'),
                  onPressed: canSignIn ? _start : null,
                  child: Text(l.nativeSignIn),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AsodyaSpacing.dialogMaxWidth,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(Space.s24),
              children: [
                Row(
                  children: [
                    const AsodyaLogo(
                      AsodyaAppId.cortex,
                      size: 40,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(width: Space.s12),
                    Text(
                      'Cortex',
                      style: TextStyles.title3.copyWith(color: p.text),
                    ),
                  ],
                ),
                const SizedBox(height: Space.s24),
                if (_attempt case final attempt?) ...[
                  Text(
                    l.nativeWelcomeTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: Space.s12),
                  Text(
                    l.nativeWelcomeBody,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: Space.s24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(Space.s20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l.nativeMatchCode,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: Space.s12),
                          SelectableText(
                            attempt.matchCode,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineLarge
                                ?.copyWith(
                                  letterSpacing: 8,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: Space.s12),
                          Text(
                            l.nativeBrowserOpened,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.s16),
                  FilledButton(
                    onPressed: _busy ? null : _finish,
                    child: Text(
                      _busy ? l.nativeLoginChecking : l.nativeFinishLogin,
                    ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _cancel,
                    child: Text(l.nativeCancelLogin),
                  ),
                ] else if (!_legalAcknowledged &&
                    !_restoring &&
                    !_restoreFailed) ...[
                  _buildOnboarding(context, l, p),
                ] else ...[
                  Text(
                    l.nativeWelcomeTitle,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: Space.s12),
                  Text(
                    l.nativeWelcomeBody,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: Space.s28),
                  FilledButton(
                    key: const Key('native-sign-in-button'),
                    onPressed: _busy || _restoring || _restoreFailed
                        ? null
                        : _start,
                    child: Text(l.nativeSignIn),
                  ),
                ],
                if (desktopPlatform != null)
                  TextButton(
                    key: const Key('desktop-check-updates'),
                    onPressed: () =>
                        showDesktopUpdateDialog(context, desktopPlatform!),
                    child: Text(l.desktopUpdateCheck),
                  ),
                if (_restoreFailed) ...[
                  TextButton(
                    key: const Key('native-restore-retry'),
                    onPressed: _restoring || _busy ? null : _restore,
                    child: Text(l.nativeRestoreRetry),
                  ),
                  if (!_storageUnavailable)
                    TextButton(
                      key: const Key('native-restore-discard'),
                      onPressed: _restoring || _busy
                          ? null
                          : () async {
                              setState(() => _busy = true);
                              try {
                                await widget.auth.discardNativeLogin();
                                await _restore();
                              } catch (error) {
                                if (mounted) {
                                  setState(() {
                                    _restoreFailed = true;
                                    _storageUnavailable =
                                        error is PlatformException;
                                    _message = _storageUnavailable
                                        ? l.nativeStorageUnavailable
                                        : l.nativeRestoreUnavailable;
                                  });
                                }
                              } finally {
                                if (mounted) setState(() => _busy = false);
                              }
                            },
                      child: Text(l.nativeRestoreDiscard),
                    ),
                ],
                if (_message != null) ...[
                  const SizedBox(height: Space.s12),
                  Text(_message!, style: TextStyle(color: colors.error)),
                ],
                const SizedBox(height: Space.s24),
                Center(
                  child: AsodyaVersionLabel(
                    version: AppSettings.appVersion,
                    deployedAt: AppSettings.deployedAt,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

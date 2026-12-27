import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';
import '../../theme/tokens.dart';
import 'buttons.dart';

export 'progress.dart' show SkeletonBox, AppSpinner, AppProgressBar;

AsodyaVisualState _visualStateForIcon(AsodyaIconData icon) {
  if (icon == AppIcons.error || icon == AppIcons.securityBlock) {
    return AsodyaVisualState.error;
  }
  if (icon == AppIcons.offline) {
    return AsodyaVisualState.offline;
  }
  if (icon == AppIcons.notFound || icon == AppIcons.search) {
    return AsodyaVisualState.emptySearch;
  }
  if (icon == AppIcons.chats) {
    return AsodyaVisualState.welcome;
  }
  if (icon == AppIcons.memory || icon == AppIcons.folder) {
    return AsodyaVisualState.emptyProjects;
  }
  if (icon == AppIcons.usage) {
    return AsodyaVisualState.analytics;
  }
  if (icon == AppIcons.settings) {
    return AsodyaVisualState.settings;
  }
  if (icon == AppIcons.file || icon == AppIcons.document) {
    return AsodyaVisualState.documents;
  }
  return AsodyaVisualState.emptyTasks;
}

AsodyaCastMember _techCastForState(AsodyaVisualState state) {
  return switch (state) {
    AsodyaVisualState.welcome ||
    AsodyaVisualState.emptyProjects ||
    AsodyaVisualState.security => AsodyaCastMember.robot,
    AsodyaVisualState.analytics ||
    AsodyaVisualState.documents => AsodyaCastMember.teenager,
    AsodyaVisualState.emptySearch => AsodyaCastMember.robotDog,
    AsodyaVisualState.notifications => AsodyaCastMember.drone,
    AsodyaVisualState.emptyTasks ||
    AsodyaVisualState.emptyTickets ||
    AsodyaVisualState.error ||
    AsodyaVisualState.offline ||
    AsodyaVisualState.success ||
    AsodyaVisualState.thinking ||
    AsodyaVisualState.loading ||
    AsodyaVisualState.settings => AsodyaCastMember.droid,
  };
}

/// Asodya v3 adaptive empty state powered by [AsodyaEmptyState].
///
/// Renders 1 theme-paired sculptural Cyberpunk 3D icon in compact containers
/// (`< 520px`) and 1 transparent floating futuristic tech 3D cast character
/// with an angled ground shadow in medium-to-large containers (`>= 520px`),
/// with clean Spectrum 2 vector fallback when `minimal3dMode` is active.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = AppIcons.empty,
    this.visualState,
    this.castMember,
    this.size = AsodyaStateSize.auto,
    this.action,
  });

  final String title;
  final String? message;
  final AsodyaIconData icon;
  final AsodyaVisualState? visualState;
  final AsodyaCastMember? castMember;
  final AsodyaStateSize size;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final resolvedState = visualState ?? _visualStateForIcon(icon);
    final resolvedCastMember =
        castMember ?? _techCastForState(resolvedState);
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveSize =
            size == AsodyaStateSize.auto &&
                constraints.hasBoundedHeight &&
                constraints.maxHeight < 300
            ? AsodyaStateSize.compact
            : size;
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.s16),
            child: AsodyaEmptyState(
              state: resolvedState,
              castMember: resolvedCastMember,
              title: title,
              body: message,
              size: effectiveSize,
              iconSize:
                  constraints.hasBoundedHeight && constraints.maxHeight < 240
                  ? 56.0
                  : 76.0,
              avatarHeight: 184.0,
              padding: const EdgeInsets.symmetric(
                horizontal: Space.s16,
                vertical: Space.s12,
              ),
              primaryAction: action,
              fallbackIcon: Container(
                width: Space.s48,
                height: Space.s48,
                decoration: BoxDecoration(
                  color: p.tagBackground,
                  borderRadius: BorderRadius.circular(Radii.dialog),
                  border: Border.all(color: p.stroke),
                ),
                alignment: Alignment.center,
                child: AppIcon(
                  AppIcons.large(icon),
                  size: IconSizes.large,
                  color: p.text2,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Error state with Retry powered by Cyber 3D error visual.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => EmptyState(
    title: message,
    icon: AppIcons.error,
    visualState: AsodyaVisualState.error,
    action: AppButton(
      label: retryLabel,
      onPressed: onRetry,
      icon: AppIcons.retry,
    ),
  );
}

/// Semantic message bar intents (10% semantic palette).
enum NoticeKind { info, warning, error, success }

/// Asodya v3 semantic message bar with soft pastel rest fill, AAA ink,
/// and asymmetric left `0px` accent stripe (`AS3.RULE.02`).
class MessageBar extends StatelessWidget {
  const MessageBar({
    super.key,
    required this.message,
    this.kind = NoticeKind.info,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final NoticeKind kind;
  final AsodyaIconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final ext = AsodyaThemeExtension.of(context);
    final (background, border, foreground, accent, glyph) = switch (kind) {
      NoticeKind.info => (
        p.infoBackground,
        p.infoBorder,
        p.infoForeground,
        ext.colors.semantic.info.accent,
        AppIcons.info,
      ),
      NoticeKind.warning => (
        p.warningBackground,
        p.warningBorder,
        p.warningForeground,
        ext.colors.semantic.warning.accent,
        AppIcons.warning,
      ),
      NoticeKind.error => (
        p.dangerBackground,
        p.dangerBorder,
        p.dangerForeground,
        ext.colors.semantic.danger.accent,
        AppIcons.error,
      ),
      NoticeKind.success => (
        p.successBackground,
        p.successBorder,
        p.successForeground,
        ext.colors.semantic.success.accent,
        AppIcons.copied,
      ),
    };
    final radius = AsodyaRadius.forAccentEdge(
      AsodyaAccentEdge.left,
      baseRadius: Radii.control,
    );
    return Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
          borderRadius: radius,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.s12 + AsodyaRadius.accentStripeThickness,
                  Space.s8,
                  Space.s12,
                  Space.s8,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    AppIcon(
                      icon ?? glyph,
                      size: IconSizes.small,
                      color: foreground,
                    ),
                    const SizedBox(width: Space.s8),
                    Expanded(
                      child: Text(
                        message,
                        style: TextStyles.body1.copyWith(color: p.text),
                      ),
                    ),
                    if (actionLabel != null) ...[
                      const SizedBox(width: Space.s8),
                      AppButton(
                        label: actionLabel!,
                        onPressed: onAction,
                        kind: ButtonKind.subtle,
                        size: ButtonSize.small,
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                width: AsodyaRadius.accentStripeThickness,
                child: ColoredBox(color: accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Offline message bar at the top of the content.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Space.s8),
    child: MessageBar(
      message: message,
      kind: NoticeKind.warning,
      icon: AppIcons.offline,
    ),
  );
}

/// Inline status notice line.
class NoticeLine extends StatelessWidget {
  const NoticeLine({
    super.key,
    required this.message,
    this.kind = NoticeKind.info,
  });
  final String message;
  final NoticeKind kind;
  @override
  Widget build(BuildContext context) =>
      MessageBar(message: message, kind: kind);
}

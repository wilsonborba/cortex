import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';
import '../../theme/tokens.dart';
import 'buttons.dart';
import 'states.dart' show NoticeKind;

const toastWidth = Space.menuMaxWidth;
const toastTimeout = Duration(seconds: 7);

/// Shows an Asodya v3 floating toast notification.
void showToast(
  BuildContext context, {
  required String message,
  String? title,
  NoticeKind kind = NoticeKind.info,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final width = MediaQuery.sizeOf(context).width;
  final compact = SizeClass.of(width) == SizeClass.compact;
  messenger.hideCurrentSnackBar();
  late final ScaffoldFeatureController<SnackBar, SnackBarClosedReason> shown;
  shown = messenger.showSnackBar(
    SnackBar(
      duration: const Duration(days: 1),
      clipBehavior: Clip.none,
      padding: const EdgeInsets.all(Space.s12),
      margin: compact
          ? const EdgeInsets.all(Space.s16)
          : EdgeInsets.only(
              left: math.max(Space.s16, width - Space.s16 - toastWidth),
              right: Space.s16,
              bottom: Space.s16,
            ),
      content: Toast(
        message: message,
        title: title,
        kind: kind,
        actionLabel: actionLabel,
        onAction: onAction == null
            ? null
            : () {
                shown.close();
                onAction();
              },
        onTimeout: () => shown.close(),
      ),
    ),
  );
}

/// Toast content widget.
class Toast extends StatefulWidget {
  const Toast({
    super.key,
    required this.message,
    this.title,
    this.kind = NoticeKind.info,
    this.actionLabel,
    this.onAction,
    this.onTimeout,
  });
  final String message;
  final String? title;
  final NoticeKind kind;
  final String? actionLabel;
  final VoidCallback? onAction, onTimeout;
  @override
  State<Toast> createState() => _ToastState();
}

class _ToastState extends State<Toast> {
  Timer? timer;
  bool get timed => widget.actionLabel == null && widget.onTimeout != null;

  void start() {
    timer?.cancel();
    if (timed) timer = Timer(toastTimeout, () => widget.onTimeout?.call());
  }

  @override
  void initState() {
    super.initState();
    start();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final (icon, color) = switch (widget.kind) {
      NoticeKind.info => (AppIcons.info, p.infoForeground),
      NoticeKind.success => (AppIcons.success, p.successForeground),
      NoticeKind.warning => (AppIcons.warning, p.warningForeground),
      NoticeKind.error => (AppIcons.error, p.dangerForeground),
    };
    return MouseRegion(
      onEnter: (_) => timer?.cancel(),
      onExit: (_) => start(),
      child: Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppIcon(icon, size: IconSizes.action, color: color),
            const SizedBox(width: Space.s8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.title != null)
                    Text(
                      widget.title!,
                      style: TextStyles.body1Strong.copyWith(color: p.text),
                    ),
                  Text(
                    widget.message,
                    style: TextStyles.body1.copyWith(color: p.text),
                  ),
                ],
              ),
            ),
            if (widget.actionLabel != null) ...[
              const SizedBox(width: Space.s8),
              AppButton(
                label: widget.actionLabel!,
                onPressed: widget.onAction,
                kind: ButtonKind.subtle,
                size: ButtonSize.small,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

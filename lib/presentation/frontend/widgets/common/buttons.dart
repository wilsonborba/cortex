import 'package:flutter/material.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';
import '../../theme/tokens.dart';
import 'progress.dart';

/// Asodya v3 button appearances for [AppButton].
enum ButtonKind {
  primary,
  secondary,
  subtle,
  transparent,
  destructive;

  ButtonAppearance get appearance => switch (this) {
    primary => ButtonAppearance.primary,
    secondary => ButtonAppearance.secondary,
    subtle => ButtonAppearance.subtle,
    transparent => ButtonAppearance.transparent,
    destructive => ButtonAppearance.destructive,
  };
}

/// Asodya v3 button preserving fixed intrinsic proportions (`AS3.RULE.01`).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = ButtonKind.secondary,
    this.icon,
    this.busy = false,
    this.size,
    this.statesController,
  });
  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.size,
    this.statesController,
  }) : kind = ButtonKind.primary;
  const AppButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.size,
    this.statesController,
  }) : kind = ButtonKind.destructive;

  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final AsodyaIconData? icon;
  final bool busy;
  final ButtonSize? size;
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final s =
        size ?? ButtonSize.of(SizeClass.of(MediaQuery.sizeOf(context).width));
    final enabled = onPressed != null && !busy;
    final style = buttonStyle(p, kind.appearance, size: s);
    final glyph = icon == null
        ? null
        : s == ButtonSize.large
        ? AppIcons.large(icon!)
        : icon!;
    final labelRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (glyph != null) ...[
          AppIcon(glyph, size: s.icon),
          SizedBox(width: s.gap),
        ],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
    final child = Stack(
      alignment: Alignment.center,
      children: [
        Opacity(opacity: busy ? 0 : 1, child: labelRow),
        if (busy) const AppSpinner(),
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: FilledButton(
        style: style,
        statesController: statesController,
        onPressed: enabled ? onPressed : null,
        child: child,
      ),
    );
  }
}

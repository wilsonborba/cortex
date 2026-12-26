import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'tokens.dart';

/// Asodya v3 Material theme for Cortex (Obsidian Dark and crisp Light).
///
/// Registers [AsodyaThemeExtension], [AsodyaMotionTheme], [AsodyaCyber3dTheme],
/// [Palette], and [FoundationTokens]. Uses calm bordered L1/L2 surfaces,
/// clean full-outline inputs, and ergonomic keyboard focus rings (`F11`).
ThemeData cortexTheme(
  Brightness brightness, {
  bool minimal3dMode = false,
  bool reducedMotion = false,
}) {
  final p = Palette.of(brightness);
  final b = brightness;
  final dark = b == Brightness.dark;
  final asodyaTokens = dark ? AsodyaColors.darkTokens : AsodyaColors.lightTokens;
  final asodyaMotion = AsodyaMotionTheme.standard(
    minimal3dMode: minimal3dMode,
    reducedMotion: reducedMotion,
  );
  final asodyaExtension = AsodyaThemeExtension(
    colors: asodyaTokens,
    minimal3dMode: minimal3dMode,
    motion: asodyaMotion,
  );
  final cyber3dTheme = AsodyaCyber3dTheme(minimal3dMode: minimal3dMode);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.brandBackground,
    onPrimary: p.onBrand,
    secondary: p.brandCyan,
    onSecondary: dark ? AsodyaColors.darkCanvas : AsodyaColors.ceramicWhite,
    tertiary: p.brandGreen,
    onTertiary: dark ? AsodyaColors.darkCanvas : AsodyaColors.ceramicWhite,
    error: p.dangerForeground,
    onError: p.onDanger,
    surface: p.surface,
    onSurface: p.text,
    onSurfaceVariant: p.muted,
    surfaceContainerLowest: p.background,
    surfaceContainerLow: p.surface,
    surfaceContainer: p.surface,
    surfaceContainerHigh: p.raised,
    surfaceContainerHighest: p.subtleHover,
    outline: p.stroke,
    outlineVariant: p.divider,
    shadow: Shadows.key(b),
    scrim: p.overlay,
  );

  final text = TextTheme(
    displayLarge: TextStyles.display,
    headlineLarge: TextStyles.largeTitle,
    headlineMedium: TextStyles.title3,
    titleLarge: TextStyles.subtitle1,
    titleMedium: TextStyles.subtitle2,
    bodyLarge: TextStyles.body2,
    bodyMedium: TextStyles.body1,
    labelLarge: TextStyles.body1Strong,
    labelMedium: TextStyles.caption1,
    bodySmall: TextStyles.caption1,
  ).apply(bodyColor: p.text, displayColor: p.text);

  final restingInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.control),
    borderSide: BorderSide(color: p.stroke),
  );
  final focusedInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.control),
    borderSide: BorderSide(color: p.focusOuter, width: Strokes.thick),
  );
  final errorInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.control),
    borderSide: BorderSide(color: p.dangerBorder),
  );
  final focusedErrorInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.control),
    borderSide: BorderSide(color: p.dangerSolid, width: Strokes.thick),
  );
  final disabledInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(Radii.control),
    borderSide: BorderSide(color: p.disabledStroke),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: [
      asodyaExtension,
      asodyaMotion,
      cyber3dTheme,
      p,
      const FoundationTokens(),
    ],
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.brandForeground1,
      selectionColor: p.brandBackground.withValues(alpha: 0.25),
      selectionHandleColor: p.brandForeground1,
    ),
    fontFamily: TextStyles.family,
    fontFamilyFallback: TextStyles.fallback,
    textTheme: text,
    iconTheme: IconThemeData(size: IconSizes.action, color: p.text),
    scaffoldBackgroundColor: p.background,
    canvasColor: p.background,
    cardColor: p.surface,
    shadowColor: Shadows.key(b),
    splashFactory: NoSplash.splashFactory,
    hoverColor: p.subtleHover,
    highlightColor: p.subtlePressed,
    focusColor: Colors.transparent,
    splashColor: Colors.transparent,
    dividerTheme: DividerThemeData(
      color: p.divider,
      thickness: Strokes.thin,
      space: Strokes.thin,
    ),
    // Asodya v3 card: bordered L1 surface, 8px radius, zero elevation clutter.
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.dialog),
        side: BorderSide(color: p.stroke),
      ),
    ),
    // Asodya v3 full-outline input with ergonomic focus ring (`F11`).
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      isDense: true,
      border: restingInputBorder,
      enabledBorder: restingInputBorder,
      focusedBorder: focusedInputBorder,
      errorBorder: errorInputBorder,
      focusedErrorBorder: focusedErrorInputBorder,
      disabledBorder: disabledInputBorder,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      labelStyle: TextStyles.body1.copyWith(color: p.text),
      floatingLabelStyle: TextStyles.body1.copyWith(color: p.text),
      hintStyle: TextStyles.body1.copyWith(color: p.muted),
      helperStyle: TextStyles.caption1.copyWith(color: p.muted),
      errorStyle: TextStyles.caption1.copyWith(color: p.dangerForeground),
      prefixIconColor: p.muted,
      suffixIconColor: p.muted,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.s12,
        vertical: Space.s8,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: buttonStyle(p, ButtonAppearance.primary),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: buttonStyle(p, ButtonAppearance.secondary),
    ),
    textButtonTheme: TextButtonThemeData(
      style: buttonStyle(p, ButtonAppearance.subtle),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: buttonStyle(p, ButtonAppearance.subtle).copyWith(
        minimumSize: const WidgetStatePropertyAll(
          Size.square(IconSizes.buttonMedium),
        ),
        fixedSize: const WidgetStatePropertyAll(
          Size.square(IconSizes.buttonMedium),
        ),
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      ),
    ),
    menuTheme: MenuThemeData(style: menuStyle(p, b)),
    menuButtonTheme: MenuButtonThemeData(style: menuItemStyle(p)),
    popupMenuTheme: PopupMenuThemeData(
      color: p.raised,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shadowColor: Colors.transparent,
      menuPadding: const EdgeInsets.all(Space.s4),
      textStyle: TextStyles.body1.copyWith(color: p.text),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyles.body1.copyWith(color: p.text),
      ),
      shape: ShadowedBorder(
        borderRadius: BorderRadius.circular(Radii.dialog),
        side: BorderSide(color: p.stroke),
        shadows: Shadows.shadow16(b),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      barrierColor: p.overlay,
      insetPadding: const EdgeInsets.all(Space.s16),
      constraints: const BoxConstraints(maxWidth: Space.dialogMaxWidth),
      titleTextStyle: TextStyles.subtitle1.copyWith(color: p.text),
      contentTextStyle: TextStyles.body1.copyWith(color: p.text),
      actionsPadding: const EdgeInsets.all(Space.s24),
      shape: ShadowedBorder(
        borderRadius: BorderRadius.circular(Radii.modal),
        side: BorderSide(color: p.stroke),
        shadows: Shadows.shadow64(b),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      elevation: 0,
      modalBarrierColor: p.overlay,
      dragHandleColor: p.strokeAccessible,
      shape: ShadowedBorder(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Radii.sheet),
        ),
        side: BorderSide(color: p.stroke),
        shadows: Shadows.shadow64(b),
      ),
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrimColor: p.overlay,
      shape: ShadowedBorder(
        side: BorderSide(color: p.divider),
        shadows: Shadows.shadow64(b),
      ),
      endShape: ShadowedBorder(
        side: BorderSide(color: p.divider),
        shadows: Shadows.shadow64(b),
      ),
    ),
    listTileTheme: ListTileThemeData(
      minTileHeight: Controls.height(SizeClass.compact),
      minVerticalPadding: 0,
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.s12),
      horizontalTitleGap: Space.s8,
      iconColor: p.text2,
      textColor: p.text,
      selectedColor: p.text,
      selectedTileColor: p.selected,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.control),
      ),
      titleTextStyle: TextStyles.body1.copyWith(color: p.text),
      subtitleTextStyle: TextStyles.caption1.copyWith(color: p.muted),
      leadingAndTrailingTextStyle: TextStyles.caption1.copyWith(color: p.muted),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: Space.s12),
      textColor: p.text,
      collapsedTextColor: p.text,
      iconColor: p.text2,
      collapsedIconColor: p.text2,
      expansionAnimationStyle: const AnimationStyle(
        duration: MotionDurations.normal,
        curve: MotionCurves.decelerateMid,
        reverseDuration: MotionDurations.faster,
        reverseCurve: MotionCurves.accelerateMid,
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: p.surface,
      indicatorColor: p.selected,
      selectedIconTheme: IconThemeData(
        color: p.text,
        size: IconSizes.navigation,
      ),
      unselectedIconTheme: IconThemeData(
        color: p.text2,
        size: IconSizes.navigation,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      indicatorColor: p.selected,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? p.text : p.text2,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyles.caption1.copyWith(
          color: states.contains(WidgetState.selected) ? p.text : p.text2,
        ),
      ),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? p.disabledBackground
            : s.contains(WidgetState.selected)
            ? p.brandBackground
            : Colors.transparent,
      ),
      checkColor: WidgetStatePropertyAll(p.onBrand),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.small),
      ),
      side: WidgetStateBorderSide.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? BorderSide.none
            : BorderSide(
                color: s.contains(WidgetState.disabled)
                    ? p.disabledStroke
                    : p.strokeAccessible,
              ),
      ),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? p.brandBackground
            : Colors.transparent,
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.onBrand : p.muted,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? Colors.transparent
            : p.strokeAccessible,
      ),
      trackOutlineWidth: const WidgetStatePropertyAll(Strokes.thin),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(0, Controls.height(SizeClass.medium)),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: Space.s12),
        ),
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? p.selected
              : s.contains(WidgetState.pressed)
              ? p.subtlePressed
              : s.contains(WidgetState.hovered)
              ? p.subtleHover
              : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? p.disabledText : p.text,
        ),
        iconColor: WidgetStatePropertyAll(p.text),
        iconSize: const WidgetStatePropertyAll(IconSizes.action),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        textStyle: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? TextStyles.body1Strong
              : TextStyles.body1,
        ),
        side: WidgetStateProperty.resolveWith(
          (s) => keyboardFocus(s)
              ? BorderSide(color: p.focusOuter, width: Controls.focusRing)
              : BorderSide(color: p.stroke),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Radii.control),
          ),
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.tagBackground,
      selectedColor: p.selected,
      disabledColor: p.disabledBackground,
      checkmarkColor: p.text,
      showCheckmark: false,
      labelStyle: TextStyles.caption1.copyWith(color: p.text),
      secondaryLabelStyle: TextStyles.caption1.copyWith(color: p.text),
      padding: const EdgeInsets.symmetric(horizontal: Space.s8),
      labelPadding: EdgeInsets.zero,
      iconTheme: IconThemeData(color: p.text, size: IconSizes.chip),
      deleteIconColor: p.text2,
      elevation: 0,
      pressElevation: 0,
      shadowColor: Colors.transparent,
      selectedShadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      side: WidgetStateBorderSide.resolveWith(
        (s) => keyboardFocus(s)
            ? BorderSide(color: p.focusOuter, width: Controls.focusRing)
            : BorderSide(color: p.stroke),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.small),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.raised,
      contentTextStyle: TextStyles.body1.copyWith(color: p.text),
      actionTextColor: p.brandForeground1,
      closeIconColor: p.text2,
      elevation: 0,
      insetPadding: const EdgeInsets.all(Space.s16),
      shape: ShadowedBorder(
        borderRadius: BorderRadius.circular(Radii.dialog),
        side: BorderSide(color: p.stroke),
        shadows: Shadows.shadow8(b),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 350),
      verticalOffset: Controls.height(SizeClass.medium) / 2 + Space.s4,
      textStyle: TextStyles.caption1.copyWith(
        color: dark ? AsodyaColors.lightInkPrimary : AsodyaColors.darkInkPrimary,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: Space.s10,
        vertical: Space.s6,
      ),
      constraints: const BoxConstraints(maxWidth: Space.tooltipMaxWidth),
      decoration: BoxDecoration(
        color: dark ? AsodyaColors.lightSurfaceL1 : AsodyaColors.obsidianSurface,
        borderRadius: BorderRadius.circular(Radii.small),
        border: Border.all(
          color: dark ? AsodyaColors.lightBorder : AsodyaColors.darkBorder,
        ),
        boxShadow: Shadows.shadow8(b),
      ),
    ),
    scrollbarTheme: ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(p.strokeAccessible),
      radius: const Radius.circular(Radii.circular),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.brandForeground1,
      linearTrackColor: p.divider,
      circularTrackColor: p.divider,
      linearMinHeight: Strokes.thick,
      borderRadius: BorderRadius.circular(Radii.circular),
      strokeCap: Strokes.cap,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadePageTransitionsBuilder(),
        TargetPlatform.linux: FadePageTransitionsBuilder(),
        TargetPlatform.macOS: FadePageTransitionsBuilder(),
        TargetPlatform.windows: FadePageTransitionsBuilder(),
        TargetPlatform.iOS: FadePageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadePageTransitionsBuilder(),
      },
    ),
  );
}

/// Fast fade page transition respecting Reduce Motion.
class FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadePageTransitionsBuilder();

  @override
  Duration get transitionDuration => MotionDurations.fast;

  @override
  Duration get reverseTransitionDuration => MotionDurations.fast;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => MediaQuery.maybeDisableAnimationsOf(context) == true
      ? child
      : FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: MotionCurves.decelerateMid,
            reverseCurve: MotionCurves.accelerateMid,
          ),
          child: child,
        );
}

/// Outlined surface border painting calm external shadows outside the shape.
class ShadowedBorder extends OutlinedBorder {
  const ShadowedBorder({
    super.side,
    this.borderRadius = BorderRadius.zero,
    this.shadows = const [],
  });
  final BorderRadiusGeometry borderRadius;
  final List<BoxShadow> shadows;

  RoundedRectangleBorder get _shape =>
      RoundedRectangleBorder(side: side, borderRadius: borderRadius);

  @override
  EdgeInsetsGeometry get dimensions => _shape.dimensions;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (shadows.isNotEmpty) {
      final outer = getOuterPath(rect, textDirection: textDirection);
      var reach = 0.0;
      for (final s in shadows) {
        reach = [
          reach,
          s.blurRadius * 2 + s.offset.distance,
        ].reduce((a, b) => a > b ? a : b);
      }
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(rect.inflate(reach))
            ..addPath(outer, Offset.zero),
        );
      for (final s in shadows) {
        canvas.drawPath(outer.shift(s.offset), s.toPaint());
      }
      canvas.restore();
    }
    _shape.paint(canvas, rect, textDirection: textDirection);
  }

  @override
  ShadowedBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
    List<BoxShadow>? shadows,
  }) => ShadowedBorder(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    shadows: shadows ?? this.shadows,
  );

  @override
  ShapeBorder scale(double t) => ShadowedBorder(
    side: side.scale(t),
    borderRadius: borderRadius * t,
    shadows: BoxShadow.lerpList(null, shadows, t) ?? const [],
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is ShadowedBorder
      ? ShadowedBorder(
          side: BorderSide.lerp(a.side, side, t),
          borderRadius: BorderRadiusGeometry.lerp(
            a.borderRadius,
            borderRadius,
            t,
          )!,
          shadows: BoxShadow.lerpList(a.shadows, shadows, t) ?? const [],
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is ShadowedBorder
      ? ShadowedBorder(
          side: BorderSide.lerp(side, b.side, t),
          borderRadius: BorderRadiusGeometry.lerp(
            borderRadius,
            b.borderRadius,
            t,
          )!,
          shadows: BoxShadow.lerpList(shadows, b.shadows, t) ?? const [],
        )
      : super.lerpTo(b, t);

  @override
  bool operator ==(Object other) =>
      other is ShadowedBorder &&
      other.side == side &&
      other.borderRadius == borderRadius &&
      listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(side, borderRadius, Object.hashAll(shadows));
}

/// Button visual roles for Cortex buttons.
enum ButtonAppearance { primary, secondary, subtle, transparent, destructive }

/// Button dimensions preserving fixed intrinsic proportions (`AS3.RULE.01`).
enum ButtonSize {
  small(24, EdgeInsets.symmetric(horizontal: 8, vertical: 3), 64, 16),
  medium(32, EdgeInsets.symmetric(horizontal: 12, vertical: 5), 96, 20),
  large(40, EdgeInsets.symmetric(horizontal: 16, vertical: 8), 96, 24);

  const ButtonSize(this.height, this.padding, this.minWidth, this.icon);
  final double height, minWidth, icon;
  final EdgeInsets padding;

  static ButtonSize of(SizeClass size) =>
      size == SizeClass.compact ? large : medium;
  double get radius => Radii.control;
  double get gap => Space.s6;
}

/// True when the control has keyboard focus.
bool keyboardFocus(Set<WidgetState> states) =>
    states.contains(WidgetState.focused) &&
    FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

/// Ergonomic focus ring colors when [states] has keyboard focus, else null.
(Color, Color)? keyboardRing(Palette p, Set<WidgetState> states) =>
    keyboardFocus(states) ? (p.focusOuter, p.focusInner) : null;

/// Builds a canonical Asodya v3 [ButtonStyle] for [appearance] and [size].
ButtonStyle buttonStyle(
  Palette p,
  ButtonAppearance appearance, {
  ButtonSize size = ButtonSize.medium,
}) {
  final primary = appearance == ButtonAppearance.primary;
  final destructive = appearance == ButtonAppearance.destructive;

  Color background(Set<WidgetState> s) {
    final disabled = s.contains(WidgetState.disabled);
    final pressed = s.contains(WidgetState.pressed);
    final hovered = s.contains(WidgetState.hovered);
    return switch (appearance) {
      _
          when disabled &&
              appearance != ButtonAppearance.subtle &&
              appearance != ButtonAppearance.transparent =>
        p.disabledBackground,
      ButtonAppearance.primary =>
        pressed
            ? p.brandBackgroundPressed
            : hovered
            ? p.brandBackgroundHover
            : p.brandBackground,
      ButtonAppearance.destructive =>
        pressed || hovered ? AsodyaColors.dangerSolidHover : p.dangerSolid,
      ButtonAppearance.secondary =>
        pressed
            ? p.subtlePressed
            : hovered
            ? p.subtleHover
            : p.surface,
      ButtonAppearance.subtle =>
        disabled
            ? Colors.transparent
            : pressed
            ? p.subtlePressed
            : hovered
            ? p.subtleHover
            : Colors.transparent,
      ButtonAppearance.transparent => Colors.transparent,
    };
  }

  Color foreground(Set<WidgetState> s) {
    if (s.contains(WidgetState.disabled)) return p.disabledText;
    if (primary) return p.onBrand;
    if (destructive) return p.onDanger;
    if (appearance == ButtonAppearance.transparent) {
      return s.contains(WidgetState.hovered) || s.contains(WidgetState.pressed)
          ? p.text
          : p.text2;
    }
    return p.text;
  }

  BorderSide side(Set<WidgetState> s) {
    if (appearance != ButtonAppearance.secondary) return BorderSide.none;
    if (s.contains(WidgetState.disabled)) {
      return BorderSide(color: p.disabledStroke);
    }
    return BorderSide(
      color: s.contains(WidgetState.hovered) || s.contains(WidgetState.pressed)
          ? p.strokeHover
          : p.stroke,
    );
  }

  return ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(size.minWidth, size.height)),
    padding: WidgetStatePropertyAll(size.padding),
    iconSize: WidgetStatePropertyAll(size.icon),
    textStyle: WidgetStatePropertyAll(
      size == ButtonSize.small
          ? TextStyles.caption1Strong
          : TextStyles.body1Strong,
    ),
    elevation: const WidgetStatePropertyAll(0),
    shadowColor: const WidgetStatePropertyAll(Colors.transparent),
    surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
    overlayColor: const WidgetStatePropertyAll(Colors.transparent),
    splashFactory: NoSplash.splashFactory,
    animationDuration: MotionDurations.faster,
    visualDensity: VisualDensity.standard,
    tapTargetSize: size == ButtonSize.small
        ? MaterialTapTargetSize.shrinkWrap
        : null,
    backgroundColor: WidgetStateProperty.resolveWith(background),
    foregroundColor: WidgetStateProperty.resolveWith(foreground),
    iconColor: WidgetStateProperty.resolveWith(foreground),
    side: WidgetStateProperty.resolveWith(side),
    shape: WidgetStateProperty.resolveWith(
      (s) => ControlBorder(
        side: side(s),
        radius: size.radius,
        ring: keyboardRing(p, s),
      ),
    ),
  );
}

/// Asodya v3 popover menu surface.
MenuStyle menuStyle(Palette p, Brightness b) => MenuStyle(
  backgroundColor: WidgetStatePropertyAll(p.raised),
  surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
  elevation: const WidgetStatePropertyAll(0),
  shadowColor: const WidgetStatePropertyAll(Colors.transparent),
  padding: const WidgetStatePropertyAll(EdgeInsets.all(Space.s4)),
  minimumSize: const WidgetStatePropertyAll(Size(Space.menuMinWidth, 0)),
  maximumSize: const WidgetStatePropertyAll(
    Size(Space.menuMaxWidth, double.infinity),
  ),
  shape: WidgetStatePropertyAll(
    ShadowedBorder(
      borderRadius: BorderRadius.circular(Radii.dialog),
      side: BorderSide(color: p.stroke),
      shadows: Shadows.shadow16(b),
    ),
  ),
);

/// Asodya v3 popover menu row style.
ButtonStyle menuItemStyle(Palette p) => ButtonStyle(
  minimumSize: WidgetStatePropertyAll(
    Size(0, Controls.height(SizeClass.medium)),
  ),
  maximumSize: const WidgetStatePropertyAll(
    Size(Space.menuMaxWidth - 2 * Space.s4, double.infinity),
  ),
  padding: const WidgetStatePropertyAll(
    EdgeInsets.symmetric(horizontal: Space.s8, vertical: Space.s6),
  ),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  textStyle: WidgetStatePropertyAll(TextStyles.body1),
  iconSize: const WidgetStatePropertyAll(IconSizes.action),
  foregroundColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.disabled) ? p.disabledText : p.text,
  ),
  iconColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.disabled) ? p.disabledText : p.text,
  ),
  backgroundColor: WidgetStateProperty.resolveWith(
    (s) => s.contains(WidgetState.pressed)
        ? p.subtlePressed
        : s.contains(WidgetState.hovered) || s.contains(WidgetState.focused)
        ? p.subtleHover
        : Colors.transparent,
  ),
  overlayColor: const WidgetStatePropertyAll(Colors.transparent),
  splashFactory: NoSplash.splashFactory,
  shape: WidgetStateProperty.resolveWith(
    (s) => ControlBorder(ring: keyboardRing(p, s)),
  ),
);

/// Rounded control border with an ergonomic keyboard focus ring (`F11`).
class ControlBorder extends OutlinedBorder {
  const ControlBorder({super.side, this.radius = Radii.control, this.ring});
  final double radius;
  final (Color, Color)? ring;

  RoundedRectangleBorder get _shape => RoundedRectangleBorder(
    side: side,
    borderRadius: BorderRadius.circular(radius),
  );

  @override
  EdgeInsetsGeometry get dimensions => _shape.dimensions;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _shape.getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    _shape.paint(canvas, rect, textDirection: textDirection);
    final colors = ring;
    if (colors == null) return;
    FocusRingPainter(
      outer: colors.$1,
      inner: colors.$2,
      radius: radius,
    ).paint(canvas.._save(rect), rect.size);
    canvas.restore();
  }

  @override
  ControlBorder copyWith({BorderSide? side}) =>
      ControlBorder(side: side ?? this.side, radius: radius, ring: ring);

  @override
  ShapeBorder scale(double t) =>
      ControlBorder(side: side.scale(t), radius: radius * t, ring: ring);

  @override
  bool operator ==(Object other) =>
      other is ControlBorder &&
      other.side == side &&
      other.radius == radius &&
      other.ring == ring;

  @override
  int get hashCode => Object.hash(side, radius, ring);
}

extension on Canvas {
  void _save(Rect rect) {
    save();
    translate(rect.left, rect.top);
  }
}

/// Paints an Asodya v3 full-outline input frame with ergonomic focus border.
void paintAsodyaFieldFrame(
  Canvas canvas,
  Rect rect,
  BorderSide resting,
  Color focus,
  double focusProgress,
  double radius,
) {
  final t = focusProgress.clamp(0.0, 1.0);
  final strokeWidth = resting.width + (Strokes.thick - resting.width) * t;
  final color = Color.lerp(resting.color, focus, t)!;
  final rrect = RRect.fromRectAndRadius(
    rect.deflate(strokeWidth / 2),
    Radius.circular(radius),
  );
  canvas.drawRRect(
    rrect,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth,
  );
}

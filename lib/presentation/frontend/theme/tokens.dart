import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';

/// Asodya v3 foundation palette for Cortex built directly on [AsodyaColors].
///
/// Follows the 85/10/5 color distribution budget:
/// - 85% neutral Obsidian dark / crisp light surfaces and ink
/// - 10% semantic status tones (soft pastel fills at rest, AAA ink)
/// - 5% Asodya brand accents: Purple, Green, Cyan, Obsidian Black, Ceramic White
///   (zero Orange brand color; Orange exists strictly in semantic warning).
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.background,
    required this.surface,
    required this.raised,
    required this.subtleHover,
    required this.subtlePressed,
    required this.selected,
    required this.tagBackground,
    required this.disabledBackground,
    required this.stroke,
    required this.strokeHover,
    required this.divider,
    required this.strokeAccessible,
    required this.disabledStroke,
    required this.text,
    required this.text2,
    required this.muted,
    required this.disabledText,
    required this.focusOuter,
    required this.focusInner,
    required this.overlay,
    required this.brandBackground,
    required this.brandBackgroundHover,
    required this.brandBackgroundPressed,
    required this.brandBackgroundSelected,
    required this.brandForeground1,
    required this.brandStroke1,
    required this.brandBackground2,
    required this.brandPurple,
    required this.brandGreen,
    required this.brandCyan,
    required this.onBrand,
    required this.infoBackground,
    required this.infoForeground,
    required this.infoBorder,
    required this.dangerBackground,
    required this.dangerForeground,
    required this.dangerBorder,
    required this.dangerSolid,
    required this.onDanger,
    required this.warningBackground,
    required this.warningForeground,
    required this.warningBorder,
    required this.successBackground,
    required this.successForeground,
    required this.successBorder,
  });

  final Color background;
  final Color surface;
  final Color raised;
  final Color subtleHover;
  final Color subtlePressed;
  final Color selected;
  final Color tagBackground;
  final Color disabledBackground;
  final Color stroke;
  final Color strokeHover;
  final Color divider;
  final Color strokeAccessible;
  final Color disabledStroke;
  final Color text;
  final Color text2;
  final Color muted;
  final Color disabledText;
  final Color focusOuter;
  final Color focusInner;
  final Color overlay;
  final Color brandBackground;
  final Color brandBackgroundHover;
  final Color brandBackgroundPressed;
  final Color brandBackgroundSelected;
  final Color brandForeground1;
  final Color brandStroke1;
  final Color brandBackground2;
  final Color brandPurple;
  final Color brandGreen;
  final Color brandCyan;
  final Color onBrand;
  final Color infoBackground;
  final Color infoForeground;
  final Color infoBorder;
  final Color dangerBackground;
  final Color dangerForeground;
  final Color dangerBorder;
  final Color dangerSolid;
  final Color onDanger;
  final Color warningBackground;
  final Color warningForeground;
  final Color warningBorder;
  final Color successBackground;
  final Color successForeground;
  final Color successBorder;

  /// Canonical Asodya v3 Light palette (crisp ceramic surfaces, Purple/Emerald/Cyan).
  static const light = Palette(
    background: AsodyaColors.lightCanvas,
    surface: AsodyaColors.lightSurfaceL1,
    raised: AsodyaColors.lightSurfaceL1,
    subtleHover: AsodyaColors.lightSurfaceL2,
    subtlePressed: AsodyaColors.lightSurfaceL2Hover,
    selected: Color(0xFFE8ECF5),
    tagBackground: AsodyaColors.lightSurfaceL2,
    disabledBackground: Color(0xFFEAEEF5),
    stroke: AsodyaColors.lightBorder,
    strokeHover: Color(0xFFB8C2D6),
    divider: AsodyaColors.lightBorder,
    strokeAccessible: Color(0xFF64748B),
    disabledStroke: AsodyaColors.lightBorder,
    text: AsodyaColors.lightInkPrimary,
    text2: Color(0xFF334155),
    muted: AsodyaColors.lightInkMuted,
    disabledText: Color(0xFF94A3B8),
    focusOuter: AsodyaColors.brandPurpleLight,
    focusInner: AsodyaColors.ceramicWhite,
    overlay: Color.fromRGBO(13, 15, 20, 0.45),
    brandBackground: AsodyaColors.brandPurpleLight,
    brandBackgroundHover: AsodyaColors.brandPurpleLightHover,
    brandBackgroundPressed: Color(0xFF5B21B6),
    brandBackgroundSelected: Color(0xFF6D28D9),
    brandForeground1: AsodyaColors.brandPurpleLight,
    brandStroke1: AsodyaColors.brandPurpleLight,
    brandBackground2: Color(0xFFF3ECFF),
    brandPurple: AsodyaColors.brandPurpleLight,
    brandGreen: AsodyaColors.brandGreenLight,
    brandCyan: AsodyaColors.brandCyanLight,
    onBrand: AsodyaColors.ceramicWhite,
    infoBackground: Color(0xFFE0F2FE),
    infoForeground: Color(0xFF0C4A6E),
    infoBorder: Color(0xFF7DD3FC),
    dangerBackground: Color(0xFFFEE2E2),
    dangerForeground: Color(0xFF991B1B),
    dangerBorder: Color(0xFFFCA5A5),
    dangerSolid: AsodyaColors.dangerSolid,
    onDanger: AsodyaColors.ceramicWhite,
    warningBackground: Color(0xFFFFEDD5),
    warningForeground: Color(0xFF9A3412),
    warningBorder: Color(0xFFFDBA74),
    successBackground: Color(0xFFE6F4EA),
    successForeground: Color(0xFF14532D),
    successBorder: Color(0xFF86EFAC),
  );

  /// Canonical Asodya v3 Dark palette (Obsidian surfaces, Purple/Green/Cyan).
  static const dark = Palette(
    background: AsodyaColors.darkCanvas,
    surface: AsodyaColors.darkSurfaceL1,
    raised: AsodyaColors.darkSurfaceL2,
    subtleHover: AsodyaColors.darkSurfaceL2Hover,
    subtlePressed: AsodyaColors.darkBorder,
    selected: Color(0xFF222634),
    tagBackground: Color(0xFF181B24),
    disabledBackground: AsodyaColors.darkSurfaceL1,
    stroke: AsodyaColors.darkBorder,
    strokeHover: Color(0xFF3E455C),
    divider: AsodyaColors.darkBorder,
    strokeAccessible: Color(0xFF8E97AD),
    disabledStroke: Color(0xFF232735),
    text: AsodyaColors.darkInkPrimary,
    text2: Color(0xFFD4DAE8),
    muted: AsodyaColors.darkInkMuted,
    disabledText: Color(0xFF5D657A),
    focusOuter: AsodyaColors.brandCyanDark,
    focusInner: AsodyaColors.darkCanvas,
    overlay: Color.fromRGBO(11, 12, 16, 0.65),
    brandBackground: AsodyaColors.brandPurpleLight,
    brandBackgroundHover: AsodyaColors.brandPurpleLightHover,
    brandBackgroundPressed: Color(0xFF5B21B6),
    brandBackgroundSelected: AsodyaColors.brandPurpleDark,
    brandForeground1: AsodyaColors.brandPurpleDarkHover,
    brandStroke1: AsodyaColors.brandPurpleDarkHover,
    brandBackground2: Color(0xFF1E1933),
    brandPurple: AsodyaColors.brandPurpleDark,
    brandGreen: AsodyaColors.brandGreenDark,
    brandCyan: AsodyaColors.brandCyanDark,
    onBrand: AsodyaColors.ceramicWhite,
    infoBackground: Color(0xFF112638),
    infoForeground: Color(0xFFBAE6FD),
    infoBorder: Color(0xFF1E4E6D),
    dangerBackground: Color(0xFF331419),
    dangerForeground: Color(0xFFFECDD3),
    dangerBorder: Color(0xFF7A2433),
    dangerSolid: AsodyaColors.dangerSolid,
    onDanger: AsodyaColors.ceramicWhite,
    warningBackground: Color(0xFF301E0E),
    warningForeground: Color(0xFFFED7AA),
    warningBorder: Color(0xFF7A4414),
    successBackground: Color(0xFF132A12),
    successForeground: Color(0xFFC7F9A6),
    successBorder: Color(0xFF295C1F),
  );

  static Palette from(BuildContext context) =>
      Theme.of(context).extension<Palette>() ??
      of(Theme.of(context).brightness);

  static Palette of(Brightness b) => b == Brightness.dark ? dark : light;

  @override
  Palette copyWith({
    Color? background,
    Color? surface,
    Color? raised,
    Color? subtleHover,
    Color? subtlePressed,
    Color? selected,
    Color? tagBackground,
    Color? disabledBackground,
    Color? stroke,
    Color? strokeHover,
    Color? divider,
    Color? strokeAccessible,
    Color? disabledStroke,
    Color? text,
    Color? text2,
    Color? muted,
    Color? disabledText,
    Color? focusOuter,
    Color? focusInner,
    Color? overlay,
    Color? brandBackground,
    Color? brandBackgroundHover,
    Color? brandBackgroundPressed,
    Color? brandBackgroundSelected,
    Color? brandForeground1,
    Color? brandStroke1,
    Color? brandBackground2,
    Color? brandPurple,
    Color? brandGreen,
    Color? brandCyan,
    Color? onBrand,
    Color? infoBackground,
    Color? infoForeground,
    Color? infoBorder,
    Color? dangerBackground,
    Color? dangerForeground,
    Color? dangerBorder,
    Color? dangerSolid,
    Color? onDanger,
    Color? warningBackground,
    Color? warningForeground,
    Color? warningBorder,
    Color? successBackground,
    Color? successForeground,
    Color? successBorder,
  }) => Palette(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    subtleHover: subtleHover ?? this.subtleHover,
    subtlePressed: subtlePressed ?? this.subtlePressed,
    selected: selected ?? this.selected,
    tagBackground: tagBackground ?? this.tagBackground,
    disabledBackground: disabledBackground ?? this.disabledBackground,
    stroke: stroke ?? this.stroke,
    strokeHover: strokeHover ?? this.strokeHover,
    divider: divider ?? this.divider,
    strokeAccessible: strokeAccessible ?? this.strokeAccessible,
    disabledStroke: disabledStroke ?? this.disabledStroke,
    text: text ?? this.text,
    text2: text2 ?? this.text2,
    muted: muted ?? this.muted,
    disabledText: disabledText ?? this.disabledText,
    focusOuter: focusOuter ?? this.focusOuter,
    focusInner: focusInner ?? this.focusInner,
    overlay: overlay ?? this.overlay,
    brandBackground: brandBackground ?? this.brandBackground,
    brandBackgroundHover: brandBackgroundHover ?? this.brandBackgroundHover,
    brandBackgroundPressed:
        brandBackgroundPressed ?? this.brandBackgroundPressed,
    brandBackgroundSelected:
        brandBackgroundSelected ?? this.brandBackgroundSelected,
    brandForeground1: brandForeground1 ?? this.brandForeground1,
    brandStroke1: brandStroke1 ?? this.brandStroke1,
    brandBackground2: brandBackground2 ?? this.brandBackground2,
    brandPurple: brandPurple ?? this.brandPurple,
    brandGreen: brandGreen ?? this.brandGreen,
    brandCyan: brandCyan ?? this.brandCyan,
    onBrand: onBrand ?? this.onBrand,
    infoBackground: infoBackground ?? this.infoBackground,
    infoForeground: infoForeground ?? this.infoForeground,
    infoBorder: infoBorder ?? this.infoBorder,
    dangerBackground: dangerBackground ?? this.dangerBackground,
    dangerForeground: dangerForeground ?? this.dangerForeground,
    dangerBorder: dangerBorder ?? this.dangerBorder,
    dangerSolid: dangerSolid ?? this.dangerSolid,
    onDanger: onDanger ?? this.onDanger,
    warningBackground: warningBackground ?? this.warningBackground,
    warningForeground: warningForeground ?? this.warningForeground,
    warningBorder: warningBorder ?? this.warningBorder,
    successBackground: successBackground ?? this.successBackground,
    successForeground: successForeground ?? this.successForeground,
    successBorder: successBorder ?? this.successBorder,
  );

  @override
  Palette lerp(covariant Palette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      raised: mix(raised, other.raised),
      subtleHover: mix(subtleHover, other.subtleHover),
      subtlePressed: mix(subtlePressed, other.subtlePressed),
      selected: mix(selected, other.selected),
      tagBackground: mix(tagBackground, other.tagBackground),
      disabledBackground: mix(disabledBackground, other.disabledBackground),
      stroke: mix(stroke, other.stroke),
      strokeHover: mix(strokeHover, other.strokeHover),
      divider: mix(divider, other.divider),
      strokeAccessible: mix(strokeAccessible, other.strokeAccessible),
      disabledStroke: mix(disabledStroke, other.disabledStroke),
      text: mix(text, other.text),
      text2: mix(text2, other.text2),
      muted: mix(muted, other.muted),
      disabledText: mix(disabledText, other.disabledText),
      focusOuter: mix(focusOuter, other.focusOuter),
      focusInner: mix(focusInner, other.focusInner),
      overlay: mix(overlay, other.overlay),
      brandBackground: mix(brandBackground, other.brandBackground),
      brandBackgroundHover: mix(
        brandBackgroundHover,
        other.brandBackgroundHover,
      ),
      brandBackgroundPressed: mix(
        brandBackgroundPressed,
        other.brandBackgroundPressed,
      ),
      brandBackgroundSelected: mix(
        brandBackgroundSelected,
        other.brandBackgroundSelected,
      ),
      brandForeground1: mix(brandForeground1, other.brandForeground1),
      brandStroke1: mix(brandStroke1, other.brandStroke1),
      brandBackground2: mix(brandBackground2, other.brandBackground2),
      brandPurple: mix(brandPurple, other.brandPurple),
      brandGreen: mix(brandGreen, other.brandGreen),
      brandCyan: mix(brandCyan, other.brandCyan),
      onBrand: mix(onBrand, other.onBrand),
      infoBackground: mix(infoBackground, other.infoBackground),
      infoForeground: mix(infoForeground, other.infoForeground),
      infoBorder: mix(infoBorder, other.infoBorder),
      dangerBackground: mix(dangerBackground, other.dangerBackground),
      dangerForeground: mix(dangerForeground, other.dangerForeground),
      dangerBorder: mix(dangerBorder, other.dangerBorder),
      dangerSolid: mix(dangerSolid, other.dangerSolid),
      onDanger: mix(onDanger, other.onDanger),
      warningBackground: mix(warningBackground, other.warningBackground),
      warningForeground: mix(warningForeground, other.warningForeground),
      warningBorder: mix(warningBorder, other.warningBorder),
      successBackground: mix(successBackground, other.successBackground),
      successForeground: mix(successForeground, other.successForeground),
      successBorder: mix(successBorder, other.successBorder),
    );
  }
}

/// Answer inspection colors preserving Cortex Next-Token Selection (`AI03`).
///
/// Dark mode: Fluorescent Green range with Electric Purple grid.
/// Light mode: Electric Purple range with Forest Emerald grid.
abstract final class InspectionTones {
  static const _darkGrid = AsodyaColors.brandPurpleDarkHover;
  static const _lightGrid = AsodyaColors.brandGreenLight;

  /// Range color: radar polygon, needle, selected marks, links.
  static Color range(Palette p) =>
      p.background == AsodyaColors.darkCanvas ? p.brandGreen : p.brandPurple;

  /// Text on a filled [range] mark.
  static Color onRange(Palette p) => p.background == AsodyaColors.darkCanvas
      ? AsodyaColors.darkCanvas
      : AsodyaColors.ceramicWhite;

  /// Soft grid color: radar rings and spokes, fork marks.
  static Color grid(Brightness b) =>
      b == Brightness.dark ? _darkGrid : _lightGrid;

  /// Certainty grade: grid color at 40 percent or lower, range at 100.
  static Color grade(Palette p, Brightness b, double certainty) =>
      Color.lerp(grid(b), range(p), ((certainty - 0.4) / 0.6).clamp(0.0, 1.0))!;

  /// Rail bars: soft tint so levels stay readable without visual overload.
  static Color soft(Palette p, Brightness b, double certainty) =>
      Color.lerp(p.background, grade(p, b, certainty), 0.42)!;

  /// Text after the cursor: subtle readable ghost text.
  static Color ghost(Palette p) => Color.lerp(p.background, p.text, 0.13)!;

  /// Link highlight behind earlier words.
  static Color linkFill(Palette p) => range(p).withValues(alpha: 0.24);
  static Color linkStroke(Palette p) => range(p).withValues(alpha: 0.45);
}

/// Asodya v3 spacing ramp (base 4 px) and fixed intrinsic proportion guards.
abstract final class Space {
  static const s2 = 2.0, s4 = 4.0, s6 = 6.0, s8 = 8.0, s10 = 10.0;
  static const s12 = 12.0, s16 = 16.0, s20 = 20.0, s24 = 24.0, s28 = 28.0;
  static const s32 = 32.0, s36 = 36.0, s40 = 40.0, s48 = 48.0, s52 = 52.0;
  static const s56 = 56.0;
  static const section = s56;
  static const contentMaxWidth = AsodyaSpacing.contentMaxWidth;
  static const sidebarWidth = 260.0;
  static const railWidth = 48.0;
  static const detailsWidth = 320.0;
  static const personaFormWidth = AsodyaSpacing.formMaxWidth;
  static const chatColumnWidth = 768.0;

  /// Left space for the answer inspection rail at wide widths.
  static const inspectionGutter = 176.0;
  static const userBubbleFraction = 0.8;
  static const menuMinWidth = 138.0;
  static const menuMaxWidth = 300.0;
  static const tooltipMaxWidth = 240.0;
  static const dialogMaxWidth = AsodyaSpacing.dialogMaxWidth;
  static const topicInputWidth = 160.0;
  static const readingMaxChars = 68;
}

/// Engineering diagram dark obsidian canvas in both themes.
abstract final class DiagramPalette {
  static const canvas = AsodyaColors.darkSurfaceL1;
}

/// Asodya v3 corner radii (`4px` tags, `6px` controls, `8px` cards, `12px` modals).
abstract final class Radii {
  /// Tags and small badges (`4px`).
  static const small = AsodyaRadius.tag;

  /// Buttons, inputs, menu items, menus, tooltips, toasts, nav items (`6px`).
  static const control = AsodyaRadius.control;

  /// Large buttons (`6px`).
  static const large = AsodyaRadius.control;

  /// Cards, composer, user message bubbles (`8px`).
  static const dialog = AsodyaRadius.card;

  /// Modals, dialogs, bottom sheets (`12px`).
  static const modal = AsodyaRadius.modal;

  /// Top corners of bottom sheets (`12px`).
  static const sheet = AsodyaRadius.modal;

  /// Avatars, switch track, progress bar ends, pulsing dot.
  static const circular = 10000.0;
}

/// Stroke widths: borders 1, focus ring 2, accent stripe 3, nav indicator 3.
abstract final class Strokes {
  static const thin = 1.0, thick = 2.0, thicker = 3.0, thickest = 4.0;
  static const navIndicator = thicker;
  static const cap = StrokeCap.round;
}

/// Calm neutral surface shadows (zero glow clutter on Dark Mode; subtle lift on Light).
abstract final class Shadows {
  static const _lightAmbient = Color.fromRGBO(13, 15, 20, 0.05);
  static const _lightKey = Color.fromRGBO(13, 15, 20, 0.08);
  static const _darkAmbient = Color.fromRGBO(0, 0, 0, 0.22);
  static const _darkKey = Color.fromRGBO(0, 0, 0, 0.32);

  static Color ambient(Brightness b) =>
      b == Brightness.dark ? _darkAmbient : _lightAmbient;
  static Color key(Brightness b) => b == Brightness.dark ? _darkKey : _lightKey;

  static List<BoxShadow> _level(
    Brightness b,
    double ambientBlur,
    double keyBlur,
    double keyY,
  ) => [
    BoxShadow(color: ambient(b), blurRadius: ambientBlur),
    BoxShadow(color: key(b), blurRadius: keyBlur, offset: Offset(0, keyY)),
  ];

  static List<BoxShadow> shadow2(Brightness b) =>
      b == Brightness.dark ? const [] : _level(b, 2, 3, 1);
  static List<BoxShadow> shadow4(Brightness b) =>
      b == Brightness.dark ? const [] : _level(b, 2, 6, 2);
  static List<BoxShadow> shadow8(Brightness b) => _level(b, 3, 10, 4);
  static List<BoxShadow> shadow16(Brightness b) => _level(b, 4, 16, 8);
  static List<BoxShadow> shadow28(Brightness b) => _level(b, 6, 24, 12);
  static List<BoxShadow> shadow64(Brightness b) => _level(b, 8, 36, 18);
}

/// Size classes by width: compact < 600, medium 600 to 1023, expanded >= 1024.
enum SizeClass {
  compact(4),
  medium(6),
  expanded(12);

  const SizeClass(this.columns);
  final int columns;
  static SizeClass of(double width) => width < AsodyaSpacing.tabletMinWidth
      ? compact
      : width < AsodyaSpacing.desktopMinWidth
      ? medium
      : expanded;
}

abstract final class IconSizes {
  static const navigation = 20.0;
  static const action = 20.0;
  static const chip = 16.0;
  static const small = 16.0;
  static const large = 24.0;
  static const buttonSmall = 24.0, buttonMedium = 32.0, buttonLarge = 40.0;
}

abstract final class Controls {
  static const composerMaxLines = 8;
  static const budgetWarningFraction = 0.8;
  static double height(SizeClass size) => size == SizeClass.compact ? 40 : 32;
  static const smallHeight = 24.0;
  static const minTouch = 44.0;
  static const border = Strokes.thin;
  static const tagDensity = VisualDensity(
    vertical: VisualDensity.minimumDensity,
  );
  static const focusRing = Strokes.thick;
}

/// Motion durations (ms).
abstract final class MotionDurations {
  static const ultraFast = Duration(milliseconds: 50);
  static const faster = Duration(milliseconds: 100);
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 200);
  static const gentle = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 300);
  static const slower = Duration(milliseconds: 400);
  static const ultraSlow = Duration(milliseconds: 500);
}

/// Named wait and demo intervals.
abstract final class WaitTimes {
  static const indicator = Duration(seconds: 1);
  static const spinner = Duration(seconds: 3);
  static const pulse = Duration(seconds: 1);
  static const copied = Duration(seconds: 2);
  static const demoStage = Duration(milliseconds: 1200);
  static const demoStep = Duration(milliseconds: 450);
}

abstract final class MotionCurves {
  static const decelerateMid = Cubic(0, 0, 0, 1);
  static const accelerateMid = Cubic(1, 0, 1, 1);
  static const easyEase = Cubic(0.33, 0, 0.67, 1);
  static const linear = Curves.linear;
}

/// Foundation geometry and motion tokens available through the active theme.
@immutable
class FoundationTokens extends ThemeExtension<FoundationTokens> {
  const FoundationTokens({
    this.controlRadius = Radii.control,
    this.groupRadius = Radii.dialog,
    this.composerRadius = Radii.dialog,
    this.dialogRadius = Radii.modal,
    this.hover = MotionDurations.faster,
    this.menu = MotionDurations.normal,
    this.menuExit = MotionDurations.faster,
    this.panel = MotionDurations.slow,
    this.dialog = MotionDurations.gentle,
    this.page = MotionDurations.fast,
  });

  final double controlRadius, groupRadius, composerRadius, dialogRadius;
  final Duration hover, menu, menuExit, panel, dialog, page;

  static const hoverCurve = MotionCurves.easyEase;
  static const enterCurve = MotionCurves.decelerateMid;
  static const exitCurve = MotionCurves.accelerateMid;
  static FoundationTokens of(BuildContext context) =>
      Theme.of(context).extension<FoundationTokens>() ??
      const FoundationTokens();

  Duration duration(BuildContext context, Duration value) =>
      MediaQuery.maybeDisableAnimationsOf(context) == true
      ? Duration.zero
      : value;

  @override
  FoundationTokens copyWith({
    double? controlRadius,
    double? groupRadius,
    double? composerRadius,
    double? dialogRadius,
    Duration? hover,
    Duration? menu,
    Duration? menuExit,
    Duration? panel,
    Duration? dialog,
    Duration? page,
  }) => FoundationTokens(
    controlRadius: controlRadius ?? this.controlRadius,
    groupRadius: groupRadius ?? this.groupRadius,
    composerRadius: composerRadius ?? this.composerRadius,
    dialogRadius: dialogRadius ?? this.dialogRadius,
    hover: hover ?? this.hover,
    menu: menu ?? this.menu,
    menuExit: menuExit ?? this.menuExit,
    panel: panel ?? this.panel,
    dialog: dialog ?? this.dialog,
    page: page ?? this.page,
  );

  @override
  FoundationTokens lerp(covariant FoundationTokens? other, double t) {
    if (other == null) return this;
    double mix(double a, double b) => a + (b - a) * t;
    Duration time(Duration a, Duration b) => Duration(
      microseconds: mix(
        a.inMicroseconds.toDouble(),
        b.inMicroseconds.toDouble(),
      ).round(),
    );
    return FoundationTokens(
      controlRadius: mix(controlRadius, other.controlRadius),
      groupRadius: mix(groupRadius, other.groupRadius),
      composerRadius: mix(composerRadius, other.composerRadius),
      dialogRadius: mix(dialogRadius, other.dialogRadius),
      hover: time(hover, other.hover),
      menu: time(menu, other.menu),
      menuExit: time(menuExit, other.menuExit),
      panel: time(panel, other.panel),
      dialog: time(dialog, other.dialog),
      page: time(page, other.page),
    );
  }
}

/// Active theme durations respecting Reduce Motion.
abstract final class Motion {
  static Duration _pick(
    BuildContext context,
    Duration Function(FoundationTokens) value,
  ) {
    final tokens = FoundationTokens.of(context);
    return tokens.duration(context, value(tokens));
  }

  static Duration of(BuildContext context) => _pick(context, (t) => t.hover);
  static Duration menuOf(BuildContext context) => _pick(context, (t) => t.menu);
  static Duration menuExitOf(BuildContext context) =>
      _pick(context, (t) => t.menuExit);
  static Duration panelOf(BuildContext context) =>
      _pick(context, (t) => t.panel);
  static Duration dialogOf(BuildContext context) =>
      _pick(context, (t) => t.dialog);
  static Duration pageOf(BuildContext context) => _pick(context, (t) => t.page);
}

/// Asodya v3 typography ramp (`Ubuntu Sans`, `IBM Plex Sans Thai`, `Ubuntu Sans Mono`).
abstract final class TextStyles {
  static const family = AsodyaTypography.uiFontFamily;
  static const mono = AsodyaTypography.monoFontFamily;
  static const fallback = [AsodyaTypography.thaiFontFamily];
  static TextStyle _t(double size, double line, FontWeight weight) => TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: size,
    height: line / size,
    fontWeight: weight,
  );
  static const _regular = FontWeight.w400, _strong = FontWeight.w600;

  static final display = _t(68, 92, _strong);
  static final largeTitle = _t(40, 52, _strong);
  static final title1 = _t(32, 40, _strong);
  static final title2 = _t(28, 36, _strong);
  static final title3 = _t(24, 32, _strong);
  static final subtitle1 = _t(20, 28, _strong);
  static final subtitle2 = _t(16, 22, _strong);
  static final body2 = _t(16, 22, _regular);
  static final body1 = _t(14, 20, _regular);
  static final body1Strong = _t(14, 20, _strong);
  static final caption1 = _t(12, 16, _regular);
  static final caption1Strong = _t(12, 16, _strong);
  static final caption2 = _t(10, 14, _regular);
  static final code = _t(
    14,
    20,
    _regular,
  ).copyWith(fontFamily: mono, fontFamilyFallback: const []);
}

/// Layout-neutral ergonomic keyboard focus ring (`F11`).
class FoundationFocus extends StatefulWidget {
  const FoundationFocus({super.key, required this.child, this.radius});
  final Widget child;
  final double? radius;

  @override
  State<FoundationFocus> createState() => _FoundationFocusState();
}

class _FoundationFocusState extends State<FoundationFocus> {
  bool focused = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_modeChanged);
  }

  void _modeChanged(FocusHighlightMode mode) {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_modeChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final visible =
        focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Focus(
      skipTraversal: true,
      canRequestFocus: false,
      onFocusChange: (value) => setState(() => focused = value),
      child: CustomPaint(
        foregroundPainter: visible
            ? FocusRingPainter(
                outer: p.focusOuter,
                inner: p.focusInner,
                radius:
                    widget.radius ?? FoundationTokens.of(context).controlRadius,
              )
            : null,
        child: widget.child,
      ),
    );
  }
}

/// Paints the ergonomic keyboard focus ring inside the given bounds (`F11`).
class FocusRingPainter extends CustomPainter {
  const FocusRingPainter({
    required this.outer,
    required this.inner,
    required this.radius,
  });
  final Color outer, inner;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    const o = Controls.focusRing, i = Strokes.thin;
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(o / 2), Radius.circular(radius)),
      Paint()
        ..color = outer
        ..style = PaintingStyle.stroke
        ..strokeWidth = o,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(o + i / 2),
        Radius.circular((radius - o).clamp(0, radius)),
      ),
      Paint()
        ..color = inner
        ..style = PaintingStyle.stroke
        ..strokeWidth = i,
    );
  }

  @override
  bool shouldRepaint(FocusRingPainter old) =>
      old.outer != outer || old.inner != inner || old.radius != radius;
}

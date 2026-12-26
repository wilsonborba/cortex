import 'package:flutter/material.dart';
import '../../theme/app_icons.dart';
import '../../theme/tokens.dart';
import 'surfaces.dart';

/// One option of a [SegmentedSwitch]: short text or 16 px Spectrum 2 icon.
class SegmentOption<T> {
  const SegmentOption({
    required this.value,
    required this.tooltip,
    this.text,
    this.icon,
  });
  final T value;
  final String tooltip;
  final String? text;
  final AsodyaIconData? icon;
}

/// Asodya v3 segmented switch with `6px` outer radius and crisp selection fill.
class SegmentedSwitch<T> extends StatelessWidget {
  const SegmentedSwitch({
    super.key,
    required this.label,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final List<SegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) == true;
    return Semantics(
      container: true,
      label: label,
      child: Container(
        height: Space.s28,
        padding: const EdgeInsets.all(Space.s2),
        decoration: BoxDecoration(
          color: p.surface,
          border: Border.all(color: p.stroke, width: Strokes.thin),
          borderRadius: BorderRadius.circular(Radii.control),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final o in options)
              _Segment(
                option: o,
                selected: o.value == selected,
                duration: reduce ? Duration.zero : MotionDurations.fast,
                onTap: () => onChanged(o.value),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment<T> extends StatelessWidget {
  const _Segment({
    required this.option,
    required this.selected,
    required this.duration,
    required this.onTap,
  });
  final SegmentOption<T> option;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final color = selected ? p.onBrand : p.text2;
    return AppTooltip(
      message: option.tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        label: option.tooltip,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(Radii.small),
            hoverColor: selected ? Colors.transparent : p.subtleHover,
            splashFactory: NoSplash.splashFactory,
            child: AnimatedContainer(
              duration: duration,
              curve: MotionCurves.easyEase,
              padding: const EdgeInsets.symmetric(
                horizontal: Space.s10,
                vertical: Space.s4,
              ),
              decoration: BoxDecoration(
                color: selected ? p.brandBackground : Colors.transparent,
                borderRadius: BorderRadius.circular(Radii.small),
              ),
              child: option.icon != null
                  ? AppIcon(option.icon!, size: IconSizes.small, color: color)
                  : Text(
                      option.text ?? '',
                      style: TextStyles.caption1Strong.copyWith(color: color),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

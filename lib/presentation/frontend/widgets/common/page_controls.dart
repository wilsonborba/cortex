import 'package:flutter/material.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../theme/app_icons.dart';
import '../../theme/tokens.dart';
import 'buttons.dart';

/// Compact, accessible navigation for a server-bounded page.
class PageControls extends StatelessWidget {
  const PageControls({
    super.key,
    required this.keyPrefix,
    required this.page,
    required this.canPrevious,
    required this.canNext,
    required this.loading,
    required this.onPrevious,
    required this.onNext,
  });

  final String keyPrefix;
  final int page;
  final bool canPrevious, canNext, loading;
  final VoidCallback onPrevious, onNext;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final previous = AppButton(
      key: Key('$keyPrefix-previous'),
      label: l.pagePrevious,
      icon: AppIcons.back,
      onPressed: canPrevious && !loading ? onPrevious : null,
    );
    final next = AppButton(
      key: Key('$keyPrefix-next'),
      label: l.pageNext,
      icon: AppIcons.next,
      onPressed: canNext && !loading ? onNext : null,
    );
    Widget pageNumber(double maxWidth) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth.clamp(72.0, 180.0).toDouble(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.s4),
        child: Semantics(
          liveRegion: true,
          label: l.pageNumber(page),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading) ...[
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: Space.s4),
              ],
              Flexible(
                child: Text(
                  l.pageNumber(page),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 420) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                previous,
                Center(child: pageNumber(constraints.maxWidth)),
                next,
              ],
            );
          }
          return Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Space.s8,
            runSpacing: Space.s8,
            children: [previous, pageNumber(constraints.maxWidth), next],
          );
        },
      ),
    );
  }
}

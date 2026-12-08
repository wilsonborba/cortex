import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../dal/remote/legal_api_adapter.dart';
import '../../../domain/models/legal_acceptance.dart';
import '../../../domain/services/legal_acceptance_controller.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/tokens.dart';
import '../widgets/common/buttons.dart';

const _termsUrl = 'https://asodya.com/terms-of-service';
const _privacyUrl = 'https://asodya.com/privacy-policy';

class LegalAcceptancePanel extends StatefulWidget {
  const LegalAcceptancePanel({
    super.key,
    required this.location,
    required this.enabled,
    this.api,
    this.onMissingSession,
  });

  final String location;
  final bool enabled;
  final LegalApiAdapter? api;
  final Future<void> Function()? onMissingSession;

  @override
  State<LegalAcceptancePanel> createState() => _LegalAcceptancePanelState();
}

class _LegalAcceptancePanelState extends State<LegalAcceptancePanel>
    with WidgetsBindingObserver {
  late final controller = LegalAcceptanceController(
    api:
        widget.api ??
        LegalApiAdapter(onMissingSession: widget.onMissingSession),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.enabled) unawaited(controller.refresh());
  }

  @override
  void didUpdateWidget(LegalAcceptancePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled &&
        (!oldWidget.enabled || oldWidget.location != widget.location)) {
      unawaited(controller.refresh());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.enabled) {
      unawaited(controller.refresh());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  Future<void> _read(LegalDocumentType type) async {
    final uri = Uri.parse(
      type == LegalDocumentType.termsOfService ? _termsUrl : _privacyUrl,
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.loading && controller.status == null) {
          return _frame(
            context,
            Semantics(
              liveRegion: true,
              label: l.legalStatusChecking,
              child: const LinearProgressIndicator(minHeight: 2),
            ),
          );
        }
        if (controller.failed) {
          return _frame(
            context,
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.legalStatusUnavailable,
                    style: TextStyles.body1.copyWith(color: p.text),
                  ),
                ),
                AppButton(
                  label: l.legalRetry,
                  icon: AppIcons.retry,
                  onPressed: () => unawaited(controller.refresh()),
                ),
              ],
            ),
          );
        }
        final pending = controller.status?.pending.toList() ?? const [];
        if (pending.isEmpty && !controller.acceptFailed) {
          return const SizedBox.shrink();
        }
        return _frame(
          context,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                controller.acceptFailed
                    ? l.legalAcceptFailed
                    : l.legalAcceptancePrompt,
                style: TextStyles.body1Strong.copyWith(color: p.text),
              ),
              for (final document in pending) ...[
                const SizedBox(height: Space.s4),
                _documentActions(context, l, document),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _frame(BuildContext context, Widget child) {
    final p = Palette.from(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.s16,
            Space.s8,
            Space.s16,
            Space.s4,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: p.surface,
              border: Border(bottom: BorderSide(color: p.divider)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.s12,
                vertical: Space.s8,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  Widget _documentActions(
    BuildContext context,
    AppLocalizations l,
    LegalDocumentStatus document,
  ) {
    final name = document.type == LegalDocumentType.termsOfService
        ? l.legalTerms
        : l.legalPrivacy;
    final accepting = controller.accepting == document.type;
    final compact = MediaQuery.sizeOf(context).width < 600;
    final readLabel = l.legalReadDocument(name);
    final acceptLabel = l.legalAcceptDocument(name);
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.body1.copyWith(
                color: Palette.from(context).text,
              ),
            ),
          ),
          if (compact) ...[
            IconButton(
              key: Key('legal-read-${document.type.wireName}'),
              tooltip: readLabel,
              style: IconButton.styleFrom(
                fixedSize: const Size.square(40),
                minimumSize: const Size.square(40),
                padding: EdgeInsets.zero,
              ),
              onPressed: () => unawaited(_read(document.type)),
              icon: const Icon(AppIcons.externalLink),
            ),
            IconButton(
              key: Key('legal-accept-${document.type.wireName}'),
              tooltip: acceptLabel,
              style: IconButton.styleFrom(
                fixedSize: const Size.square(40),
                minimumSize: const Size.square(40),
                padding: EdgeInsets.zero,
              ),
              onPressed: controller.accepting == null
                  ? () => unawaited(controller.acceptDocument(document.type))
                  : null,
              icon: accepting
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(AppIcons.checkboxMark),
            ),
          ] else ...[
            TextButton.icon(
              key: Key('legal-read-${document.type.wireName}'),
              onPressed: () => unawaited(_read(document.type)),
              icon: const Icon(AppIcons.externalLink, size: IconSizes.small),
              label: Text(l.legalRead),
            ),
            const SizedBox(width: Space.s8),
            AppButton(
              key: Key('legal-accept-${document.type.wireName}'),
              label: l.legalAccept,
              busy: accepting,
              onPressed: controller.accepting == null
                  ? () => unawaited(controller.acceptDocument(document.type))
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

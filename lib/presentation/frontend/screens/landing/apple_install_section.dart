import 'dart:math' as math;
import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../theme/tokens.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/surfaces.dart';

class AppleInstallSection extends StatefulWidget {
  const AppleInstallSection({super.key, this.launch});
  final Future<bool> Function(Uri)? launch;
  @override
  State<AppleInstallSection> createState() => _AppleInstallSectionState();
}

class _AppleInstallSectionState extends State<AppleInstallSection> {
  Future<void> _manualOpen(Uri uri) async {
    var ok = false;
    try {
      ok =
          await (widget.launch?.call(uri) ??
              launchUrl(uri, mode: LaunchMode.externalApplication));
    } catch (_) {}
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).appleOpenFailed)),
      );
    }
  }

  Future<void> _download(String platform) => _manualOpen(
    Uri.parse(
      platform == 'macos'
          ? 'https://api.asodya.com/apps/cortex/v1/downloads/macos/development.zip'
          : 'https://api.asodya.com/apps/cortex/v1/downloads/ios/manual.ipa',
    ),
  );

  void _installGuide() {
    final l = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.appleManualGuideTitle),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l.appleManualGuideSteps),
                const SizedBox(height: Space.s16),
                Text(l.appleManualGuideExpiry),
                const SizedBox(height: Space.s16),
                TextButton(
                  onPressed: () => _manualOpen(
                    Uri.parse(
                      'https://faq.altstore.io/altstore-classic/how-to-install-altstore-macos',
                    ),
                  ),
                  child: Text(l.appleAltserverMac),
                ),
                TextButton(
                  onPressed: () => _manualOpen(
                    Uri.parse(
                      'https://faq.altstore.io/altstore-classic/how-to-install-altstore-windows',
                    ),
                  ),
                  child: Text(l.appleAltserverWindows),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final entries = [
      ('macos', 'macOS', l.appleDownloadMac),
      ('ios', l.appleIphone, l.appleDownloadIphone),
      ('ipados', l.appleIpad, l.appleDownloadIpad),
    ];
    return Column(
      key: const Key('apple-install-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.appleInstallTitle, style: TextStyles.title3),
        const SizedBox(height: Space.s8),
        Text(l.appleInstallDetail, style: TextStyles.body2),
        const SizedBox(height: Space.s16),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 600
                ? 2
                : 1;
            final width = math.min(
              (constraints.maxWidth - Space.s16 * (columns - 1)) / columns,
              380.0,
            );
            final p = Palette.from(context);
            return Wrap(
              spacing: Space.s16,
              runSpacing: Space.s16,
              children: [
                for (final entry in entries)
                  SizedBox(
                    width: width,
                    child: Semantics(
                      container: true,
                      explicitChildNodes: true,
                      label: entry.$2,
                      child: AppCard(
                        key: Key('apple-option-${entry.$1}'),
                        accentEdge: AsodyaAccentEdge.top,
                        accentColor: p.brandCyan,
                        radius: Radii.dialog,
                        padding: const EdgeInsets.all(Space.s24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(entry.$2, style: TextStyles.subtitle2),
                            const SizedBox(height: Space.s16),
                            Semantics(
                              container: true,
                              onTap: () => _download(entry.$1),
                              child: AppButton(
                                key: Key('apple-download-${entry.$1}'),
                                label: entry.$3,
                                onPressed: () => _download(entry.$1),
                              ),
                            ),
                            if (entry.$1 != 'macos')
                              Semantics(
                                container: true,
                                onTap: _installGuide,
                                child: TextButton(
                                  key: Key('apple-guide-${entry.$1}'),
                                  onPressed: _installGuide,
                                  child: Text(l.appleHowToInstall),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

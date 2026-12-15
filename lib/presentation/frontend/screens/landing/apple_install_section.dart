import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../dal/remote/apple_download_api.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../theme/tokens.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/surfaces.dart';

class AppleInstallSection extends StatefulWidget {
  const AppleInstallSection({super.key, this.loader, this.launch});
  final Future<AppleAvailability> Function(ApplePlatform)? loader;
  final Future<bool> Function(Uri)? launch;
  @override
  State<AppleInstallSection> createState() => _AppleInstallSectionState();
}

class _AppleInstallSectionState extends State<AppleInstallSection> {
  List<AppleAvailability>? _channels;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_busy) return;
    setState(() => _busy = true);
    final loader = widget.loader ?? const HttpAppleDownloadApi().fetch;
    final channels = await Future.wait(
      ApplePlatform.values.map((platform) async {
        try {
          return await loader(platform);
        } catch (_) {
          return AppleAvailability(platform: platform, error: true);
        }
      }),
    );
    if (mounted) {
      setState(() {
        _channels = channels;
        _busy = false;
      });
    }
  }

  Future<void> _open(AppleAvailability channel) async {
    final uri = channel.uri;
    if (!channel.available || uri == null) return;
    var ok = false;
    try {
      ok =
          await (widget.launch?.call(uri) ??
              launchUrl(uri, mode: LaunchMode.externalApplication));
    } catch (_) {
      ok = false;
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).appleOpenFailed)),
      );
    }
  }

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

  Widget _manualControls(String id, ApplePlatform platform) {
    final l = AppLocalizations.of(context);
    final ios = platform == ApplePlatform.ios;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          ios ? l.appleManualIosStatus : l.appleMacDevelopmentStatus,
          style: TextStyles.body2,
        ),
        const SizedBox(height: Space.s8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            key: Key('apple-manual-$id'),
            label: ios ? l.appleManualIpa : l.appleMacDevelopmentDownload,
            onPressed: () => _manualOpen(
              Uri.parse(
                ios
                    ? 'https://api.asodya.com/apps/cortex/v1/downloads/ios/manual.ipa'
                    : 'https://api.asodya.com/apps/cortex/v1/downloads/macos/development.zip',
              ),
            ),
          ),
        ),
        if (ios)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: Key('apple-guide-$id'),
              onPressed: _installGuide,
              child: Text(l.appleHowToInstall),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final channels = {
      for (final channel in _channels ?? <AppleAvailability>[])
        channel.platform: channel,
    };
    final entries = [
      ('macos-arm64', ApplePlatform.macosArm64, l.appleSiliconMac),
      ('macos-x64', ApplePlatform.macosX64, l.appleIntelMac),
      ('ios', ApplePlatform.ios, l.appleIphone),
      ('ipados', ApplePlatform.ios, l.appleIpad),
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
            final width = constraints.maxWidth >= 720
                ? (constraints.maxWidth - Space.s16) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: Space.s16,
              runSpacing: Space.s16,
              children: [
                for (final entry in entries)
                  SizedBox(
                    width: width,
                    child: Semantics(
                      container: true,
                      label: entry.$3,
                      child: AppCard(
                        key: Key('apple-option-${entry.$1}'),
                        radius: Radii.dialog,
                        padding: const EdgeInsets.all(Space.s24),
                        child: Builder(
                          builder: (context) {
                            final channel =
                                channels[entry.$2] ??
                                AppleAvailability(platform: entry.$2);
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(entry.$3, style: TextStyles.subtitle2),
                                if (entry.$2 != ApplePlatform.ios) ...[
                                  const SizedBox(height: Space.s8),
                                  Text(
                                    l.appleMacGraphical,
                                    style: TextStyles.body2,
                                  ),
                                ],
                                const SizedBox(height: Space.s8),
                                _manualControls(entry.$1, entry.$2),
                                const SizedBox(height: Space.s16),
                                Text(
                                  l.appleOfficialChannel,
                                  style: TextStyles.subtitle2,
                                ),
                                const SizedBox(height: Space.s8),
                                Text(
                                  _channels == null
                                      ? l.appleChecking
                                      : channel.available
                                      ? '${channel.version}'
                                      : channel.error
                                      ? l.appleCheckFailed
                                      : l.appleOfficialUnavailable,
                                  style: TextStyles.body2,
                                ),
                                const SizedBox(height: Space.s16),
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: AppButton(
                                    key: Key('apple-download-${entry.$1}'),
                                    label: entry.$2 == ApplePlatform.ios
                                        ? (channel.distribution == 'testflight'
                                              ? l.appleTestflight
                                              : l.appleAppStore)
                                        : l.appleDownloadMac,
                                    onPressed: channel.available
                                        ? () => _open(channel)
                                        : null,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (_channels?.any((channel) => channel.error) ?? false) ...[
          const SizedBox(height: Space.s16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              key: const Key('apple-availability-retry'),
              label: l.retry,
              onPressed: _busy ? null : _load,
            ),
          ),
        ],
      ],
    );
  }
}

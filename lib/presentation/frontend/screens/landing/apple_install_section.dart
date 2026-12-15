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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppCard(
      key: const Key('apple-install-section'),
      radius: Radii.dialog,
      padding: const EdgeInsets.all(Space.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.appleInstallTitle, style: TextStyles.title3),
          const SizedBox(height: Space.s8),
          Text(l.appleInstallDetail, style: TextStyles.body2),
          const SizedBox(height: Space.s16),
          if (_channels == null) Text(l.appleChecking),
          if (_channels != null)
            for (final channel in _channels!) ...[
              Text(switch (channel.platform) {
                ApplePlatform.macosArm64 => l.appleSiliconMac,
                ApplePlatform.macosX64 => l.appleIntelMac,
                ApplePlatform.ios => l.applePhoneTablet,
              }, style: TextStyles.subtitle2),
              const SizedBox(height: Space.s8),
              Text(
                channel.available
                    ? '${channel.version}'
                    : channel.error
                    ? l.appleCheckFailed
                    : l.appleNotAvailable,
                style: TextStyles.body2,
              ),
              const SizedBox(height: Space.s8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppButton(
                  key: Key('apple-download-${channel.platform.path}'),
                  label: channel.platform == ApplePlatform.ios
                      ? (channel.distribution == 'testflight'
                            ? l.appleTestflight
                            : l.appleAppStore)
                      : l.appleDownloadMac,
                  onPressed: channel.available ? () => _open(channel) : null,
                ),
              ),
              const SizedBox(height: Space.s16),
            ],
          if (_channels?.any((channel) => channel.error) ?? false)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                key: const Key('apple-availability-retry'),
                label: l.retry,
                onPressed: _busy ? null : _load,
              ),
            ),
        ],
      ),
    );
  }
}

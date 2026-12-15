import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../dal/remote/android_download_api.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../theme/app_icons.dart';
import '../../theme/tokens.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/surfaces.dart';

const cliRepositoryUrl = 'https://github.com/wilsonborba/cortex_cli';
const cliReadmeUrl = '$cliRepositoryUrl#readme';
const cliReleasesUrl = '$cliRepositoryUrl/releases';
const cliWebInstallerUrl = 'https://cortex.asodya.com/install.sh';
const cliReleaseInstallCommand =
    'curl -fsSL https://cortex.asodya.com/install.sh | bash';
const cliSourceInstallCommand =
    'git clone https://github.com/wilsonborba/cortex_cli.git\n'
    'cd cortex_cli\n'
    'cargo install --locked --path .';

/// Source-build instructions while owner-published release assets are absent.
enum CliInstallPlatform { linux, macos, android }

const cliBinaryVersion = '0.13.2';
Uri cliBinaryDownload(CliInstallPlatform platform, {required bool arm64}) {
  final arch = arm64 ? 'arm64' : 'x64';
  return Uri.parse(
    'https://api.asodya.com/apps/cortex/v1/downloads/cli/${platform.name}-$arch/tar.gz',
  );
}

class CliInstallSection extends StatefulWidget {
  const CliInstallSection({super.key});

  @override
  State<CliInstallSection> createState() => _CliInstallSectionState();
}

class _CliInstallSectionState extends State<CliInstallSection> {
  CliInstallPlatform selected = CliInstallPlatform.linux;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    return AppCard(
      key: const Key('cli-install-section'),
      radius: Radii.dialog,
      padding: const EdgeInsets.all(Space.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.cliTitle, style: TextStyles.title3.copyWith(color: p.text)),
          const SizedBox(height: Space.s8),
          Text(l.cliIntro, style: TextStyles.body2.copyWith(color: p.text2)),
          const SizedBox(height: Space.s16),
          Wrap(
            spacing: Space.s8,
            runSpacing: Space.s8,
            children: [
              for (final platform in CliInstallPlatform.values)
                ChoiceChip(
                  key: Key('cli-platform-${platform.name}'),
                  label: Text(switch (platform) {
                    CliInstallPlatform.linux => 'Linux',
                    CliInstallPlatform.macos => 'macOS',
                    CliInstallPlatform.android => 'Android / Termux',
                  }),
                  selected: selected == platform,
                  onSelected: (_) => setState(() => selected = platform),
                ),
            ],
          ),
          const SizedBox(height: Space.s16),
          Text(
            '${l.cliBinaryDownloads} · v$cliBinaryVersion',
            style: TextStyles.subtitle1,
          ),
          const SizedBox(height: Space.s8),
          Wrap(
            spacing: Space.s8,
            runSpacing: Space.s8,
            children: [
              AppButton(
                key: const Key('cli-binary-arm64'),
                label: 'ARM64 (.tar.gz)',
                onPressed: () => launchUrl(
                  cliBinaryDownload(selected, arm64: true),
                  mode: LaunchMode.externalApplication,
                ),
              ),
              AppButton(
                key: const Key('cli-binary-x64'),
                label: 'x86_64 (.tar.gz)',
                onPressed: () => launchUrl(
                  cliBinaryDownload(selected, arm64: false),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.s24),
          Text(l.cliInstallTitle, style: TextStyles.subtitle1),
          const SizedBox(height: Space.s8),
          Text(l.cliInstallDetail, style: TextStyles.body2),
          TextButton(
            key: const Key('cli-web-installer-url'),
            style: TextButton.styleFrom(
              alignment: AlignmentDirectional.centerStart,
              padding: EdgeInsets.zero,
            ),
            onPressed: () => launchUrl(Uri.parse(cliWebInstallerUrl)),
            child: Text(cliWebInstallerUrl, softWrap: true),
          ),
          const SizedBox(height: Space.s12),
          CommandBox(
            command: cliReleaseInstallCommand,
            copyLabel: l.cliCopy,
            containerKey: 'cli-install-command',
            commandKey: 'cli-install-command-text',
            copyKey: 'cli-copy-command',
          ),
          const SizedBox(height: Space.s8),
          Text(
            l.cliReleaseStatus,
            style: TextStyles.body2.copyWith(color: p.muted),
          ),
          const SizedBox(height: Space.s16),
          Text(l.cliSignIn, style: TextStyles.body1),
          const SizedBox(height: Space.s8),
          Text(
            l.cliProviderNote,
            style: TextStyles.body2.copyWith(color: p.text2),
          ),
          const SizedBox(height: Space.s16),
          Wrap(
            spacing: Space.s8,
            runSpacing: Space.s8,
            children: [
              AppButton(
                key: const Key('cli-readme-link'),
                label: l.cliReadme,
                icon: AppIcons.externalLink,
                onPressed: () => launchUrl(Uri.parse(cliReadmeUrl)),
              ),
              AppButton(
                key: const Key('cli-releases-link'),
                label: l.cliReleases,
                icon: AppIcons.externalLink,
                onPressed: () => launchUrl(Uri.parse(cliReleasesUrl)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AndroidInstallSection extends StatefulWidget {
  const AndroidInstallSection({
    super.key,
    this.availabilityLoader,
    this.launchDownload,
  });

  static const androidHelpUrl =
      'https://support.google.com/android/answer/9457058?hl=en';

  final Future<AndroidDownloadAvailability> Function()? availabilityLoader;
  final Future<bool> Function(Uri uri)? launchDownload;

  @override
  State<AndroidInstallSection> createState() => _AndroidInstallSectionState();
}

/// Loads the Android release once per widget and starts its download.
mixin _AndroidAvailability<T extends StatefulWidget> on State<T> {
  Future<AndroidDownloadAvailability> Function()? get availabilityLoader;
  Future<bool> Function(Uri uri)? get launchDownload;

  AndroidDownloadAvailability _availability =
      const AndroidDownloadAvailability.unavailable();

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  void _reloadIfChanged(
    Future<AndroidDownloadAvailability> Function()? oldLoader,
  ) {
    if (availabilityLoader == oldLoader) return;
    _availability = const AndroidDownloadAvailability.unavailable();
    _loadAvailability();
  }

  Future<void> _loadAvailability() async {
    final loader =
        availabilityLoader ??
        () => const HttpAndroidDownloadApi().fetchAvailability();
    final result = await loader();
    if (!mounted) return;
    setState(() => _availability = result);
  }

  Future<void> _startDownload(Uri uri) async {
    final launcher =
        launchDownload ??
        (target) => launchUrl(target, mode: LaunchMode.externalApplication);
    await launcher(uri);
  }
}

class _AndroidInstallSectionState extends State<AndroidInstallSection>
    with _AndroidAvailability {
  @override
  Future<AndroidDownloadAvailability> Function()? get availabilityLoader =>
      widget.availabilityLoader;
  @override
  Future<bool> Function(Uri uri)? get launchDownload => widget.launchDownload;

  @override
  void didUpdateWidget(covariant AndroidInstallSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    _reloadIfChanged(oldWidget.availabilityLoader);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final downloadUri = _availability.available
        ? _availability.downloadUri
        : null;
    final statusParts = <String>[
      if (_availability.version != null && _availability.version!.isNotEmpty)
        'v${_availability.version}',
      if (_availability.filename != null && _availability.filename!.isNotEmpty)
        _availability.filename!,
    ];
    final statusText = downloadUri != null
        ? (statusParts.isNotEmpty ? statusParts.join(' · ') : l.androidDownload)
        : l.androidReleaseStatus;
    return AppCard(
      key: const Key('android-install-section'),
      radius: Radii.dialog,
      padding: const EdgeInsets.all(Space.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.androidInstallTitle,
            style: TextStyles.title3.copyWith(color: p.text),
          ),
          const SizedBox(height: Space.s8),
          Text(
            l.androidInstallDetail,
            style: TextStyles.body2.copyWith(color: p.text2),
          ),
          const SizedBox(height: Space.s12),
          Text(statusText, style: TextStyles.body2.copyWith(color: p.muted)),
          const SizedBox(height: Space.s16),
          Wrap(
            spacing: Space.s8,
            runSpacing: Space.s8,
            children: [
              AppButton(
                key: const Key('android-download'),
                label: l.androidDownload,
                icon: AppIcons.file,
                onPressed: downloadUri == null
                    ? null
                    : () => _startDownload(downloadUri),
              ),
              AppButton(
                key: const Key('android-install-help'),
                label: l.androidInstallHelp,
                icon: AppIcons.externalLink,
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(l.androidHelpTitle),
                    content: Text(l.androidHelpDetail),
                    actions: [
                      TextButton(
                        key: const Key('android-official-help-link'),
                        onPressed: () => launchUrl(
                          Uri.parse(AndroidInstallSection.androidHelpUrl),
                          mode: LaunchMode.externalApplication,
                        ),
                        child: Text(l.androidOfficialHelp),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: Text(l.close),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The landing hero actions (cortex 1.2): the copyable CLI install command
/// and the Android download, above the fold.
class HeroInstallActions extends StatefulWidget {
  const HeroInstallActions({
    super.key,
    this.availabilityLoader,
    this.launchDownload,
  });

  final Future<AndroidDownloadAvailability> Function()? availabilityLoader;
  final Future<bool> Function(Uri uri)? launchDownload;

  @override
  State<HeroInstallActions> createState() => _HeroInstallActionsState();
}

class _HeroInstallActionsState extends State<HeroInstallActions>
    with _AndroidAvailability {
  @override
  Future<AndroidDownloadAvailability> Function()? get availabilityLoader =>
      widget.availabilityLoader;
  @override
  Future<bool> Function(Uri uri)? get launchDownload => widget.launchDownload;

  @override
  void didUpdateWidget(covariant HeroInstallActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    _reloadIfChanged(oldWidget.availabilityLoader);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final downloadUri = _availability.available
        ? _availability.downloadUri
        : null;
    final version = _availability.version;
    return Column(
      key: const Key('hero-install'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.heroInstallCli, style: TextStyles.subtitle1),
        const SizedBox(height: Space.s8),
        CommandBox(
          command: cliReleaseInstallCommand,
          copyLabel: l.heroCopyCommand,
          containerKey: 'hero-install-command',
          commandKey: 'hero-install-command-text',
          copyKey: 'hero-copy-command',
        ),
        const SizedBox(height: Space.s12),
        Wrap(
          spacing: Space.s12,
          runSpacing: Space.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppButton(
              key: const Key('hero-android-download'),
              label: l.androidDownload,
              icon: AppIcons.file,
              onPressed: downloadUri == null
                  ? null
                  : () => _startDownload(downloadUri),
            ),
            Text(
              downloadUri == null
                  ? l.androidReleaseStatus
                  : version == null || version.isEmpty
                  ? ''
                  : 'v$version',
              key: const Key('hero-android-status'),
              style: TextStyles.caption1.copyWith(color: p.muted),
            ),
          ],
        ),
      ],
    );
  }
}

class CommandBox extends StatelessWidget {
  const CommandBox({
    super.key,
    required this.command,
    required this.copyLabel,
    this.containerKey = 'cli-install-command',
    this.commandKey = 'cli-install-command-text',
    this.copyKey = 'cli-copy-command',
  });

  final String command;
  final String copyLabel;
  final String containerKey;
  final String commandKey;
  final String copyKey;

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    return Container(
      key: Key(containerKey),
      padding: const EdgeInsetsDirectional.only(
        start: Space.s12,
        top: Space.s8,
        bottom: Space.s8,
        end: Space.s4,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.stroke),
        borderRadius: BorderRadius.circular(Radii.control),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SelectableText(
                command,
                key: Key(commandKey),
                style: TextStyles.caption1.copyWith(
                  color: p.text,
                  fontFamily: TextStyles.mono,
                ),
              ),
            ),
          ),
          const SizedBox(width: Space.s4),
          IconButton(
            key: Key(copyKey),
            tooltip: copyLabel,
            onPressed: () => Clipboard.setData(ClipboardData(text: command)),
            icon: const Icon(AppIcons.copy),
          ),
        ],
      ),
    );
  }
}

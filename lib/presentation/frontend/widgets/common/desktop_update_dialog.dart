import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../domain/models/desktop_release.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../handlers/desktop_update.dart';

Future<void> showDesktopUpdateDialog(
  BuildContext context,
  DesktopPlatform platform, {
  DesktopUpdateService service = const DesktopUpdateService(),
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _DesktopUpdateDialog(platform, service),
);

class _DesktopUpdateDialog extends StatefulWidget {
  const _DesktopUpdateDialog(this.platform, this.service);
  final DesktopPlatform platform;
  final DesktopUpdateService service;

  @override
  State<_DesktopUpdateDialog> createState() => _DesktopUpdateDialogState();
}

class _DesktopUpdateDialogState extends State<_DesktopUpdateDialog> {
  DesktopUpdateCheck? _result;
  bool _checking = true,
      _applying = false,
      _checkFailed = false,
      _applyFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_check());
  }

  Future<void> _check() async {
    try {
      final result = await widget.service.check(widget.platform);
      if (mounted) setState(() => _result = result);
    } catch (_) {
      if (mounted) setState(() => _checkFailed = true);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _apply() async {
    setState(() {
      _applying = true;
      _applyFailed = false;
    });
    try {
      await widget.service.apply(_result!);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() => _applyFailed = true);
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = _result;
    final available = result?.state == DesktopUpdateState.available;
    final status = _applying
        ? l.desktopUpdateWorking
        : _checking
        ? l.desktopUpdateChecking
        : _checkFailed
        ? l.desktopUpdateCheckFailed
        : switch (result?.state) {
            DesktopUpdateState.current => l.desktopUpdateCurrent,
            DesktopUpdateState.available => l.desktopUpdateAvailable(
              result!.release!.version.version,
            ),
            DesktopUpdateState.unknownVersion => l.desktopUpdateUnknown,
            _ => l.desktopUpdateUnavailable,
          };

    return PopScope(
      canPop: !_applying,
      child: AlertDialog(
        title: Text(l.desktopUpdateCheck),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(liveRegion: true, child: Text(status)),
              if (_checking || _applying) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
              if (available && !_applying) ...[
                const SizedBox(height: 12),
                Text(
                  result!.managed
                      ? l.desktopUpdateRestartHelp
                      : widget.platform == DesktopPlatform.macos
                      ? l.desktopUpdateMacHelp
                      : l.desktopUpdateLinuxHelp,
                ),
              ],
              if (_applyFailed) ...[
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(l.desktopUpdateApplyFailed),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _applying ? null : () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
          if (_checkFailed && !_checking)
            FilledButton(
              onPressed: () {
                setState(() {
                  _checking = true;
                  _checkFailed = false;
                });
                unawaited(_check());
              },
              child: Text(l.retry),
            ),
          if (available)
            FilledButton(
              onPressed: _applying ? null : _apply,
              child: Text(
                result!.managed
                    ? l.desktopUpdateInstall
                    : l.desktopUpdateDownload,
              ),
            ),
        ],
      ),
    );
  }
}

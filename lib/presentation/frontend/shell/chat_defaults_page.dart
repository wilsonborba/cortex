import 'package:flutter/material.dart';

import '../../../dal/remote/cortex_api.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../theme/tokens.dart';
import '../widgets/common/buttons.dart';
import '../widgets/common/segmented_switch.dart';
import '../widgets/common/surfaces.dart';
import 'settings_page.dart';

/// Settings > Chats (cortex 1.4): the account defaults that every new chat
/// starts with (`/me/settings`). A chat can override them in its Options menu.
class ChatDefaultsPage extends StatefulWidget {
  const ChatDefaultsPage({super.key, required this.api});
  final CortexApi api;

  @override
  State<ChatDefaultsPage> createState() => _ChatDefaultsPageState();
}

class _ChatDefaultsPageState extends State<ChatDefaultsPage> {
  Map<String, Object?>? _defaults;
  bool _loadFailed = false;
  bool _saveFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loadFailed = false);
    try {
      final defaults = await widget.api.meSettings();
      if (mounted) setState(() => _defaults = defaults);
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  /// Shows the change at once, saves it, and returns to the saved values when
  /// the API refuses it.
  Future<void> _save(Map<String, Object?> change) async {
    final before = _defaults;
    setState(() {
      _defaults = {...?before, ...change};
      _saveFailed = false;
    });
    try {
      final saved = await widget.api.patchMeSettings(change);
      if (mounted) setState(() => _defaults = saved);
    } catch (_) {
      if (mounted) {
        setState(() {
          _defaults = before;
          _saveFailed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final defaults = _defaults;
    final compact =
        SizeClass.of(MediaQuery.sizeOf(context).width) == SizeClass.compact;
    Widget body;
    if (defaults == null) {
      body = _loadFailed
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.chatDefaultsLoadFailed,
                  key: const Key('chat-defaults-load-failed'),
                  style: TextStyles.body1.copyWith(color: p.dangerForeground),
                ),
                const SizedBox(height: Space.s12),
                AppButton(
                  key: const Key('chat-defaults-retry'),
                  label: l.retry,
                  onPressed: _load,
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator());
    } else {
      final web = defaults['needs_web'] == true
          ? '${defaults['web_mode'] ?? 'fast'}'
          : 'off';
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.chatDefaultsTitle, style: TextStyles.subtitle1),
          const SizedBox(height: Space.s4),
          Text(
            l.chatDefaultsIntro,
            style: TextStyles.caption1.copyWith(color: p.muted),
          ),
          const SizedBox(height: Space.s12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                settingsField(
                  context,
                  l.effortLabel,
                  l.chatDefaultsEffortHint,
                  SegmentedSwitch<String>(
                    key: const Key('default-effort'),
                    label: l.effortLabel,
                    selected: '${defaults['effort'] ?? 'low'}',
                    onChanged: (v) => _save({'effort': v}),
                    options: [
                      for (final (v, t) in [
                        ('low', l.effortLow),
                        ('medium', l.effortMedium),
                        ('high', l.effortHigh),
                      ])
                        SegmentOption(value: v, text: t, tooltip: t),
                    ],
                  ),
                ),
                settingsField(
                  context,
                  l.memory,
                  l.chatDefaultsMemoryHint,
                  SegmentedSwitch<String>(
                    key: const Key('default-memory'),
                    label: l.memory,
                    selected: '${defaults['memory_scope'] ?? 'local'}',
                    onChanged: (v) => _save({'memory_scope': v}),
                    options: [
                      for (final (v, t) in [
                        ('off', l.memoryScopeOff),
                        ('local', l.memoryScopeLocal),
                        ('global', l.memoryScopeGlobal),
                      ])
                        SegmentOption(value: v, text: t, tooltip: t),
                    ],
                  ),
                ),
                settingsField(
                  context,
                  l.webLabel,
                  l.chatDefaultsWebHint,
                  SegmentedSwitch<String>(
                    key: const Key('default-web'),
                    label: l.webLabel,
                    selected: web,
                    onChanged: (v) => _save(
                      v == 'off'
                          ? {'needs_web': false}
                          : {'needs_web': true, 'web_mode': v},
                    ),
                    options: [
                      for (final (v, t) in [
                        ('off', l.webOff),
                        ('fast', l.webFast),
                        ('medium', l.webMedium),
                        ('deep', l.webDeep),
                      ])
                        SegmentOption(value: v, text: t, tooltip: t),
                    ],
                  ),
                ),
                settingsField(
                  context,
                  l.thinkingToggle,
                  l.chatDefaultsThinkingHint,
                  Switch(
                    key: const Key('default-thinking'),
                    value: defaults['thinking'] == true,
                    onChanged: (v) => _save({'thinking': v}),
                  ),
                ),
                settingsField(
                  context,
                  l.cliAutoUpdate,
                  l.chatDefaultsCliUpdateHint,
                  Switch(
                    key: const Key('default-cli-auto-update'),
                    value: defaults['cli_auto_update'] == true,
                    onChanged: (v) => _save({'cli_auto_update': v}),
                  ),
                ),
              ],
            ),
          ),
          if (_saveFailed) ...[
            const SizedBox(height: Space.s12),
            Semantics(
              liveRegion: true,
              child: Text(
                l.chatDefaultsSaveFailed,
                key: const Key('chat-defaults-save-failed'),
                style: TextStyles.caption1.copyWith(color: p.dangerForeground),
              ),
            ),
          ],
        ],
      );
    }
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        compact ? Space.s16 : Space.s8,
        0,
        compact ? Space.s16 : Space.s24,
        Space.s24,
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Space.personaFormWidth),
          child: body,
        ),
      ),
    );
  }
}

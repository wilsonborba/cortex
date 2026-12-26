import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/file_picker.dart';
import '../../../../domain/models/api.dart';
import '../../../../domain/models/voice.dart';
import '../../../../domain/models/remote_cli.dart';
import '../../../../domain/models/remote_cli_history.dart';
import '../../../../domain/services/remote_cli_controller.dart';
import '../../../../domain/services/voice_input_controller.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../handlers/process_messages.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';
import '../../theme/tokens.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/states.dart';
import '../../widgets/common/surfaces.dart';
import '../../widgets/voice_input.dart';

typedef RemoteFilePicker = Future<List<PickedFile>> Function();

class RemoteSessionsScreen extends StatefulWidget {
  const RemoteSessionsScreen({
    super.key,
    required this.controller,
    this.filePicker,
    this.transcribeVoice,
    this.voiceRecorder,
  });
  final RemoteCliController controller;
  final RemoteFilePicker? filePicker;
  final VoiceTranscriber? transcribeVoice;
  final VoiceRecorder? voiceRecorder;

  @override
  State<RemoteSessionsScreen> createState() => _RemoteSessionsScreenState();
}

class _RemoteSessionsScreenState extends State<RemoteSessionsScreen> {
  final prompt = _RemoteCommandTextController();
  int _selectedCommand = 0;
  final _promptFocus = FocusNode();
  final _turnScrollController = ScrollController();
  int _scrollInteractionGeneration = 0;
  bool selectingFiles = false;
  bool _sessionsCollapsed = false;
  bool _voiceBusy = false;
  int _voiceEpoch = 0;

  RemoteCliController get remote => widget.controller;

  @override
  void initState() {
    super.initState();
    remote.addListener(_changed);
    _promptFocus.onKeyEvent = (_, event) {
      if (event is! KeyDownEvent || prompt.value.composing.isValid) {
        return KeyEventResult.ignored;
      }
      final choices = _matchingCommands;
      if (choices.isEmpty) return KeyEventResult.ignored;
      final key = event.logicalKey;
      if (key == LogicalKeyboardKey.arrowDown ||
          key == LogicalKeyboardKey.arrowUp) {
        setState(
          () => _selectedCommand =
              (_selectedCommand +
                  (key == LogicalKeyboardKey.arrowDown ? 1 : -1)) %
              choices.length,
        );
        return KeyEventResult.handled;
      }
      if (key == LogicalKeyboardKey.tab || key == LogicalKeyboardKey.enter) {
        _selectCommand(choices[_selectedCommand.clamp(0, choices.length - 1)]);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    };
    _promptFocus.addListener(_promptFocusChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) remote.refreshSessions();
    });
  }

  @override
  void didUpdateWidget(RemoteSessionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    remote.removeListener(_changed);
    _promptFocus.removeListener(_promptFocusChanged);
    _promptFocus.dispose();
    _turnScrollController.dispose();
    prompt.dispose();
    super.dispose();
  }

  void _promptFocusChanged() {
    if (mounted) setState(() {});
  }

  void _changed() {
    final followTail = _nearLatest;
    if (!mounted) return;
    if (_voiceEpoch != remote.operationEpoch) {
      _voiceEpoch = remote.operationEpoch;
      _voiceBusy = false;
    }
    prompt.commands = remote.commands;
    setState(() {});
    if (followTail) _scrollToLatest();
  }

  bool get _nearLatest =>
      !_turnScrollController.hasClients ||
      _turnScrollController.position.maxScrollExtent -
              _turnScrollController.position.pixels <=
          96;

  void _scrollToLatest() {
    final interactionGeneration = _scrollInteractionGeneration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_turnScrollController.hasClients) return;
      if (_scrollInteractionGeneration != interactionGeneration) return;
      _turnScrollController.animateTo(
        _turnScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _deleteConversation(String chatId) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.deleteChatTitle,
      message: l.deleteChatMessage,
      confirm: l.delete,
      cancel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await remote.deleteConversation(chatId);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_deleteFailureText(l, error))));
    }
  }

  Future<void> _deleteSession(String sessionId) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.deleteChatTitle,
      message: l.deleteChatMessage,
      confirm: l.delete,
      cancel: l.cancel,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await remote.deleteSession(sessionId);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_deleteFailureText(l, error))));
    }
  }

  Future<void> _openSession(RemoteCliSession session) async {
    await remote.openSession(session);
    _scrollToLatest();
  }

  String _deleteFailureText(AppLocalizations l, Object error) {
    if (error is ApiError) return processMessage(l, error.number);
    if (error is RemoteCliFailure) {
      if (error.number != null) return processMessage(l, error.number);
      if (error.message.trim().isNotEmpty) return error.message.trim();
    }
    return l.deleteFailed;
  }

  List<RemoteCliCommand> get _matchingCommands {
    final value = prompt.text;
    if (!value.startsWith('/') || value.contains(RegExp(r'\s'))) {
      return const [];
    }
    // The CLI advertises /resume so that the phone knows it can resume a
    // chat by ID from the chat list. A bare /resume opens a terminal picker,
    // so the phone does not suggest it.
    return remote.commands
        .where(
          (command) =>
              command.remoteSafe &&
              command.name != '/resume' &&
              command.name.startsWith(value),
        )
        .toList();
  }

  void _selectCommand(RemoteCliCommand command) {
    final text = '${command.name} ';
    prompt.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _selectedCommand = 0;
    _promptFocus.requestFocus();
    setState(() {});
  }

  Widget _commandSuggestions(BuildContext context) {
    final choices = _matchingCommands;
    if (choices.isEmpty) return const SizedBox.shrink();
    final p = Palette.from(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 168),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: p.raised,
          border: Border.all(color: p.stroke),
          borderRadius: BorderRadius.circular(Radii.control),
        ),
        child: ListView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: choices.length,
          itemBuilder: (context, index) {
            final command = choices[index];
            return ListTile(
              dense: true,
              selected: index == _selectedCommand,
              selectedTileColor: p.selected,
              title: Text(
                command.name,
                style: TextStyles.body1Strong.copyWith(color: p.text),
              ),
              subtitle: Text(
                command.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => _selectCommand(command),
            );
          },
        ),
      ),
    );
  }

  String _errorText(AppLocalizations l) => remote.failure is ApiError
      ? processMessage(l, (remote.failure! as ApiError).number)
      : remote.failure is RemoteCliFailure &&
            (remote.failure! as RemoteCliFailure).expired
      ? l.remoteSessionExpired
      : l.remoteRequestFailed;

  static const double _widePaneThreshold = 720;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _widePaneThreshold;
        final active = remote.activeSession;
        final saved = remote.browsedConversation;
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                key: const Key('remote-session-sidebar'),
                width: _sessionsCollapsed ? 52 : 320,
                child: _sessionsCollapsed
                    ? Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(top: Space.s12),
                          child: IconButton(
                            key: const Key('remote-expand-sidebar'),
                            tooltip: AppLocalizations.of(context).expandSidebar,
                            onPressed: () =>
                                setState(() => _sessionsCollapsed = false),
                            icon: const AppIcon(AppIcons.menu),
                          ),
                        ),
                      )
                    : _sessionList(context, compact: true),
              ),
              VerticalDivider(width: 1, color: Palette.from(context).divider),
              Expanded(
                child: active != null
                    ? _sessionDetail(context, active, showBack: false)
                    : saved != null
                    ? _savedDetail(context, saved, showBack: false)
                    : _emptyDetail(context),
              ),
            ],
          );
        }
        return active != null
            ? _sessionDetail(context, active, showBack: true)
            : saved != null
            ? _savedDetail(context, saved, showBack: true)
            : _sessionList(context, compact: false);
      },
    );
  }

  Widget _sessionList(BuildContext context, {required bool compact}) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? Space.s16 : Space.s20,
            Space.s16,
            compact ? Space.s8 : Space.s20,
            Space.s12,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.remoteSessionsTitle,
                      style: TextStyles.subtitle1.copyWith(color: p.text),
                    ),
                    const SizedBox(height: Space.s4),
                    Text(
                      l.remoteSessionsDescription,
                      style: TextStyles.caption1.copyWith(color: p.muted),
                    ),
                  ],
                ),
              ),
              if (compact)
                IconButton(
                  key: const Key('remote-collapse-sidebar'),
                  tooltip: l.collapseSidebar,
                  onPressed: () => setState(() => _sessionsCollapsed = true),
                  icon: const AppIcon(AppIcons.menu),
                ),
              IconButton(
                tooltip: l.remoteRefresh,
                onPressed: remote.loadingSessions
                    ? null
                    : remote.refreshSessions,
                icon: const AppIcon(AppIcons.retry),
              ),
            ],
          ),
        ),
        if (remote.failure != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.s16),
            child: ErrorState(
              message: _errorText(l),
              retryLabel: l.retry,
              onRetry: remote.refreshSessions,
            ),
          ),
        if (remote.historyListFailure != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.s16),
            child: ErrorState(
              message: l.remoteHistoryFailed,
              retryLabel: l.retry,
              onRetry: remote.refreshSessions,
            ),
          ),
        if (remote.loadingSessions && remote.sessions.isEmpty)
          const Padding(
            padding: EdgeInsets.all(Space.s16),
            child: LinearProgressIndicator(),
          ),
        if (!remote.loadingSessions &&
            remote.sessions.isEmpty &&
            remote.conversations.isEmpty &&
            remote.historyListFailure == null &&
            remote.failure == null)
          Expanded(
            child: EmptyState(
              title: l.remoteNoSessionsTitle,
              message: l.remoteNoSessionsBody,
              icon: AppIcons.systemTheme,
            ),
          ),
        if (remote.sessions.isNotEmpty || remote.conversations.isNotEmpty)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Space.s12,
                0,
                Space.s12,
                Space.s16,
              ),
              children: [
                if (remote.sessions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(Space.s8),
                    child: Text(
                      l.remoteActiveSessions,
                      style: TextStyles.caption1.copyWith(color: p.muted),
                    ),
                  ),
                for (final session in remote.sessions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.s8),
                    child: _SessionTile(
                      session: session,
                      selected: remote.activeSession?.id == session.id,
                      onTap: () => _openSession(session),
                      onDelete: () {
                        final chatId = session.chatSessionId;
                        if (chatId != null) {
                          _deleteConversation(chatId);
                        } else {
                          _deleteSession(session.id);
                        }
                      },
                    ),
                  ),
                if (remote.conversations.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(Space.s8),
                    child: Text(
                      l.remoteHistoryTitle,
                      style: TextStyles.caption1.copyWith(color: p.muted),
                    ),
                  ),
                for (final chat in remote.conversations)
                  ListTile(
                    key: ValueKey('remote-history-${chat.id}'),
                    leading: const AppIcon(AppIcons.chats),
                    title: Text(
                      chat.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      DateFormat.yMMMd(
                        l.localeName,
                      ).add_Hm().format(chat.updatedAt.toLocal()),
                    ),
                    selected: remote.transcript?.chatId == chat.id,
                    trailing: IconButton(
                      key: Key('remote-delete-history-${chat.id}'),
                      tooltip: l.delete,
                      onPressed: () => _deleteConversation(chat.id),
                      icon: const AppIcon(AppIcons.delete),
                    ),
                    onTap: () => remote.openConversation(chat),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _emptyDetail(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (remote.conversations.isNotEmpty) {
      return EmptyState(
        title: l.remoteChooseConversation,
        message: l.remoteChooseConversationBody,
        icon: AppIcons.chats,
      );
    }
    final noSessionsAvailable =
        remote.sessions.isEmpty &&
        !remote.loadingSessions &&
        remote.failure == null;
    final hasSessions = remote.sessions.isNotEmpty;
    return EmptyState(
      title: noSessionsAvailable
          ? l.remoteNoSessionsTitle
          : hasSessions
          ? l.remoteSelectSessionTitle
          : l.remoteSessionsTitle,
      message: noSessionsAvailable
          ? l.remoteNoSessionsBody
          : hasSessions
          ? l.remoteSelectSessionBody
          : l.remoteSessionsDescription,
      icon: AppIcons.systemTheme,
    );
  }

  Widget _sessionDetail(
    BuildContext context,
    RemoteCliSession session, {
    required bool showBack,
  }) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.s16,
            Space.s12,
            Space.s16,
            Space.s8,
          ),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  tooltip: l.remoteBackToSessions,
                  onPressed: remote.closeSession,
                  icon: const AppIcon(AppIcons.back),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      remote.transcript?.conversation?.title ??
                          session.deviceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.subtitle1.copyWith(color: p.text),
                    ),
                    Text(
                      '${session.deviceName} · ${session.platform} · ${l.remoteLastSeen(DateFormat.yMMMd(l.localeName).add_Hm().format(session.lastSeen.toLocal()))}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.caption1.copyWith(color: p.muted),
                    ),
                    if (session.workspacePath != null &&
                        session.workspacePath!.trim().isNotEmpty)
                      Text(
                        session.workspacePath!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.caption1.copyWith(color: p.muted),
                      ),
                  ],
                ),
              ),
              _OnlineBadge(online: session.online),
              IconButton(
                key: const Key('remote-delete-conversation'),
                tooltip: l.delete,
                onPressed: () {
                  final chatId =
                      remote.transcript?.chatId ?? session.chatSessionId;
                  if (chatId != null) {
                    _deleteConversation(chatId);
                  } else {
                    _deleteSession(session.id);
                  }
                },
                icon: const AppIcon(AppIcons.delete),
              ),
            ],
          ),
        ),
        if (!session.online) _Notice(text: l.remoteOffline, warning: true),
        if (remote.reconnecting) _Notice(text: l.remoteReconnecting),
        if (remote.streamExpired)
          _Notice(text: l.remoteSessionExpired, warning: true),
        if (remote.failure != null && !remote.streamExpired)
          _Notice(text: _errorText(l), warning: true),
        if (remote.commandStatus != RemoteCliCommandStatus.none &&
            remote.commandStatus != RemoteCliCommandStatus.promptSent)
          _Notice(text: _commandStatusText(l, remote.commandStatus)),
        if (remote.resumeStatus != RemoteCliResumeStatus.none)
          _Notice(
            text: switch (remote.resumeStatus) {
              RemoteCliResumeStatus.pending => l.remoteResuming,
              RemoteCliResumeStatus.unsupported => l.remoteResumeUnsupported,
              RemoteCliResumeStatus.busy => l.remoteResumeBusy,
              _ => l.remoteRequestFailed,
            },
            warning: remote.resumeStatus != RemoteCliResumeStatus.pending,
          ),
        ..._historyNotices(context),
        if (remote.turns.isEmpty)
          Expanded(
            child: EmptyState(
              title: l.remoteNoEvents,
              icon: AppIcons.systemTheme,
            ),
          )
        else
          Expanded(
            child: NotificationListener<UserScrollNotification>(
              onNotification: (_) {
                _scrollInteractionGeneration++;
                return false;
              },
              child: ListView(
                key: const Key('remote-event-list'),
                controller: _turnScrollController,
                padding: const EdgeInsets.fromLTRB(
                  Space.s16,
                  Space.s8,
                  Space.s16,
                  Space.s16,
                ),
                children: [
                  if (remote.transcript?.hasOlder == true)
                    TextButton(
                      key: const Key('remote-history-older'),
                      onPressed: remote.transcript!.loadingOlder
                          ? null
                          : remote.transcript!.loadOlder,
                      child: Text(l.remoteHistoryOlder),
                    ),
                  for (final turn in remote.turns)
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: Space.chatColumnWidth,
                        ),
                        child: _TurnCard(
                          key: ValueKey('remote-turn-${turn.key}'),
                          turn: turn,
                          controller: remote,
                          sessionId: session.id,
                          epoch: remote.operationEpoch,
                          approvalRequests: remote.approvalRequests,
                          answeringApprovals: remote.answeringApprovals,
                          answerApproval: remote.answerApproval,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        _composer(context, session),
      ],
    );
  }

  List<Widget> _historyNotices(BuildContext context) {
    final l = AppLocalizations.of(context), history = remote.transcript;
    return [
      if (history?.loading == true) const LinearProgressIndicator(),
      if (history?.failure != null)
        ErrorState(
          message: l.remoteHistoryFailed,
          retryLabel: l.retry,
          onRetry: history!.refresh,
        ),
      if (history?.outputFailures.isNotEmpty == true)
        ErrorState(
          message: l.remoteTranscriptUnavailable,
          retryLabel: l.retry,
          onRetry: history!.refresh,
        ),
    ];
  }

  Widget _savedDetail(
    BuildContext context,
    RemoteCliConversation conversation, {
    required bool showBack,
  }) {
    final l = AppLocalizations.of(context), p = Palette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(Space.s12),
          child: Row(
            children: [
              if (showBack)
                IconButton(
                  tooltip: l.remoteBackToSessions,
                  onPressed: remote.closeSession,
                  icon: const AppIcon(AppIcons.back),
                ),
              Expanded(
                child: Text(
                  conversation.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.subtitle1.copyWith(color: p.text),
                ),
              ),
              if (remote.sessions.any((session) => session.online))
                IconButton(
                  key: const Key('remote-resume-device'),
                  tooltip: l.remoteResumeOnDevice,
                  onPressed: () => _chooseResumeDevice(conversation),
                  icon: const AppIcon(AppIcons.play),
                ),
              IconButton(
                key: const Key('remote-copy-resume'),
                tooltip: l.remoteCopyResumeCommand,
                onPressed: () => Clipboard.setData(
                  ClipboardData(text: 'cortex resume ${conversation.id}'),
                ),
                icon: const AppIcon(AppIcons.copy),
              ),
              IconButton(
                key: const Key('remote-delete-conversation'),
                tooltip: l.delete,
                onPressed: () => _deleteConversation(conversation.id),
                icon: const AppIcon(AppIcons.delete),
              ),
            ],
          ),
        ),
        _Notice(text: l.remoteHistoryReadOnly),
        ..._historyNotices(context),
        Expanded(
          child: ListView(
            controller: _turnScrollController,
            padding: const EdgeInsets.all(Space.s16),
            children: [
              if (remote.transcript?.hasOlder == true)
                TextButton(
                  key: const Key('remote-history-older'),
                  onPressed: remote.transcript!.loadingOlder
                      ? null
                      : remote.transcript!.loadOlder,
                  child: Text(l.remoteHistoryOlder),
                ),
              for (final turn in remote.turns)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: Space.chatColumnWidth,
                    ),
                    child: _TurnCard(
                      key: ValueKey('remote-turn-${turn.key}'),
                      turn: turn,
                      controller: remote,
                      sessionId: '',
                      epoch: remote.operationEpoch,
                      approvalRequests: const [],
                      answeringApprovals: const {},
                      answerApproval: remote.answerApproval,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _chooseResumeDevice(RemoteCliConversation conversation) async {
    final initiatingController = remote;
    final epoch = initiatingController.operationEpoch;
    final devices = initiatingController.sessions
        .where((session) => session.online)
        .toList();
    if (devices.isEmpty) return;
    final l = AppLocalizations.of(context);
    final selected = devices.length == 1
        ? devices.single
        : await showModalBottomSheet<RemoteCliSession>(
            context: context,
            showDragHandle: true,
            builder: (context) => SafeArea(
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * .5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(Space.s16),
                      child: Text(
                        l.remoteResumeOnDevice,
                        style: TextStyles.subtitle1,
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          for (final device in devices)
                            ListTile(
                              leading: const AppIcon(AppIcons.systemTheme),
                              title: Text(device.deviceName),
                              subtitle: Text(device.platform),
                              onTap: () => Navigator.pop(context, device),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
    if (!mounted ||
        selected == null ||
        !identical(widget.controller, initiatingController) ||
        initiatingController.operationEpoch != epoch ||
        initiatingController.browsedConversation?.id != conversation.id) {
      return;
    }
    await initiatingController.resumeOnDevice(conversation, selected);
  }

  String _commandStatusText(
    AppLocalizations l,
    RemoteCliCommandStatus status,
  ) => switch (status) {
    RemoteCliCommandStatus.none => '',
    RemoteCliCommandStatus.promptSent => l.remotePromptSent,
    RemoteCliCommandStatus.promptQueuedOffline => l.remotePromptQueued,
    RemoteCliCommandStatus.commandExpired => l.remoteCommandExpired,
    RemoteCliCommandStatus.cancelPending => l.remoteCancelPending,
    RemoteCliCommandStatus.cancelled => l.remoteCancelled,
    RemoteCliCommandStatus.turnFailed => l.remoteTurnFailed,
    RemoteCliCommandStatus.turnIncomplete => l.remoteTurnIncomplete,
    RemoteCliCommandStatus.turnNotActive => l.remoteTurnNotActive,
    RemoteCliCommandStatus.cancelStatusUnknown => l.remoteCancelStatusUnknown,
    RemoteCliCommandStatus.promptStatusUnknown => l.remotePromptStatusUnknown,
  };

  Widget _composer(BuildContext context, RemoteCliSession session) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final focusDuration = FoundationTokens.of(
      context,
    ).duration(context, MotionDurations.normal);
    final hasText = prompt.text.trim().isNotEmpty;
    final canSend =
        hasText &&
        !selectingFiles &&
        !_voiceBusy &&
        !remote.streamExpired &&
        remote.resumeStatus != RemoteCliResumeStatus.pending &&
        !remote.sendingPrompt &&
        !remote.promptAwaitingStart &&
        !remote.turnRunning;
    final canCancel = remote.turnRunning && !remote.cancelQueued;
    return Align(
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.s12,
          Space.s8,
          Space.s12,
          Space.s12,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Space.chatColumnWidth),
          child: Container(
            key: const Key('remote-composer-surface'),
            decoration: BoxDecoration(
              color: p.raised,
              borderRadius: BorderRadius.circular(Radii.dialog),
              border: Border.all(color: p.stroke, width: Controls.border),
              boxShadow: Shadows.shadow4(Theme.of(context).brightness),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                Radii.dialog - Controls.border,
              ),
              child: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.s12,
                      vertical: Space.s8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (remote.attachments.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: Space.s8),
                            child: Wrap(
                              spacing: Space.s8,
                              runSpacing: Space.s8,
                              children: [
                                for (final file in remote.attachments)
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 320,
                                    ),
                                    child: InputChip(
                                      avatar: const AppIcon(
                                        AppIcons.attach,
                                        size: IconSizes.action,
                                      ),
                                      label: Text(
                                        file.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      onDeleted: () =>
                                          remote.removeAttachment(file),
                                      deleteButtonTooltipMessage: l
                                          .remoteRemoveAttachment(file.name),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        TextField(
                          key: const Key('remote-prompt'),
                          controller: prompt,
                          focusNode: _promptFocus,
                          minLines: 1,
                          maxLines: Controls.composerMaxLines,
                          onChanged: (_) =>
                              setState(() => _selectedCommand = 0),
                          textInputAction: TextInputAction.newline,
                          style: TextStyles.body2.copyWith(color: p.text),
                          decoration: InputDecoration(
                            hintText: l.remotePromptHint,
                            hintStyle: TextStyles.body2.copyWith(
                              color: p.muted,
                            ),
                            filled: false,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: Space.s6,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                        ),
                        _commandSuggestions(context),
                        const SizedBox(height: Space.s4),
                        Row(
                          children: [
                            SizedBox(
                              width: 44,
                              height: 44,
                              child: IconButton(
                                tooltip: l.attach,
                                onPressed: selectingFiles ? null : _pickFiles,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints.tightFor(
                                  width: 44,
                                  height: 44,
                                ),
                                icon: selectingFiles
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const AppIcon(AppIcons.attach),
                              ),
                            ),
                            if (widget.transcribeVoice != null)
                              VoiceInput(
                                key: ValueKey(
                                  'voice-${session.id}-${remote.operationEpoch}',
                                ),
                                onBusyChanged: (busy) =>
                                    setState(() => _voiceBusy = busy),
                                enabled:
                                    !remote.streamExpired &&
                                    !remote.sendingPrompt &&
                                    !remote.turnRunning &&
                                    !remote.promptAwaitingStart,
                                transcribe: widget.transcribeVoice!,
                                recorder: widget.voiceRecorder,
                                onText: (recognized) {
                                  final draft = prompt.text;
                                  prompt.value = TextEditingValue(
                                    text: draft.isEmpty
                                        ? recognized
                                        : '$draft $recognized',
                                    selection: TextSelection.collapsed(
                                      offset: draft.isEmpty
                                          ? recognized.length
                                          : draft.length +
                                                1 +
                                                recognized.length,
                                    ),
                                  );
                                  setState(() {});
                                },
                              ),
                            const Spacer(),
                            SizedBox(
                              width: 44,
                              height: 44,
                              child: Tooltip(
                                message: remote.turnRunning
                                    ? l.remoteCancelTurn
                                    : l.remoteSendPrompt,
                                child: Semantics(
                                  button: true,
                                  enabled: canCancel || canSend,
                                  label: remote.turnRunning
                                      ? l.remoteCancelTurn
                                      : l.remoteSendPrompt,
                                  excludeSemantics: true,
                                  child: FilledButton(
                                    key: const Key('remote-send'),
                                    onPressed: canCancel
                                        ? remote.cancel
                                        : canSend
                                        ? () async {
                                            final value = prompt.text;
                                            final sessionId = session.id;
                                            final epoch = remote.operationEpoch;
                                            final sending = remote.sendPrompt(
                                              value,
                                            );
                                            _scrollToLatest();
                                            final sent = await sending;
                                            if (sent &&
                                                mounted &&
                                                prompt.text == value &&
                                                remote.isCurrentSession(
                                                  sessionId,
                                                  epoch,
                                                )) {
                                              prompt.clear();
                                              setState(() {});
                                            }
                                          }
                                        : null,
                                    style:
                                        buttonStyle(
                                          p,
                                          remote.turnRunning
                                              ? ButtonAppearance.secondary
                                              : ButtonAppearance.primary,
                                          size: ButtonSize.small,
                                        ).copyWith(
                                          minimumSize:
                                              const WidgetStatePropertyAll(
                                                Size.square(44),
                                              ),
                                          padding: const WidgetStatePropertyAll(
                                            EdgeInsets.zero,
                                          ),
                                        ),
                                    child:
                                        remote.sendingPrompt ||
                                            remote.promptAwaitingStart ||
                                            (remote.turnRunning &&
                                                remote.cancelQueued)
                                        ? const SizedBox.square(
                                            dimension: 18,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : AppIcon(
                                            remote.turnRunning
                                                ? AppIcons.stop
                                                : AppIcons.send,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Center(
                      child: AnimatedFractionallySizedBox(
                        key: const Key('remote-composer-focus-bar'),
                        duration: focusDuration,
                        curve: MotionCurves.decelerateMid,
                        widthFactor: _promptFocus.hasFocus ? 1 : 0,
                        child: Container(
                          height: Strokes.thick,
                          color: _promptFocus.hasFocus
                              ? p.brandStroke1
                              : Colors.transparent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickFiles() async {
    final selectedSession = remote.activeSession;
    if (selectedSession == null) return;
    final epoch = remote.operationEpoch;
    setState(() => selectingFiles = true);
    try {
      final selected = await (widget.filePicker ?? pickFiles)();
      for (final PickedFile file in selected) {
        if (!mounted || !remote.isCurrentSession(selectedSession.id, epoch)) {
          return;
        }
        await remote.attachFile(
          name: file.name,
          bytes: file.bytes,
          contentType: file.contentType,
        );
      }
    } catch (error) {
      if (mounted && remote.isCurrentSession(selectedSession.id, epoch)) {
        final l = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is AttachmentTooLargeException
                  ? l.process1031
                  : l.attachmentPickerError,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => selectingFiles = false);
    }
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.session,
    required this.selected,
    required this.onTap,
    required this.onDelete,
  });
  final RemoteCliSession session;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    return Material(
      color: selected ? p.selected : p.surface,
      borderRadius: BorderRadius.circular(Radii.control),
      child: InkWell(
        key: Key('remote-session-${session.id}'),
        borderRadius: BorderRadius.circular(Radii.control),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.s12),
          child: Row(
            children: [
              AppIcon(AppIcons.systemTheme, color: p.text2),
              const SizedBox(width: Space.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.deviceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.body1Strong.copyWith(color: p.text),
                    ),
                    Text(
                      session.platform,
                      style: TextStyles.caption1.copyWith(color: p.muted),
                    ),
                    if (session.workspacePath != null &&
                        session.workspacePath!.trim().isNotEmpty)
                      Text(
                        session.workspacePath!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.caption1.copyWith(color: p.muted),
                      ),
                    Text(
                      l.remoteLastSeen(
                        DateFormat.yMMMd(
                          l.localeName,
                        ).add_Hm().format(session.lastSeen.toLocal()),
                      ),
                      style: TextStyles.caption1.copyWith(color: p.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.s8),
              _OnlineBadge(online: session.online),
              IconButton(
                key: Key('remote-delete-session-${session.id}'),
                tooltip: l.delete,
                onPressed: onDelete,
                icon: const AppIcon(AppIcons.delete),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TurnCard extends StatelessWidget {
  const _TurnCard({
    super.key,
    required this.turn,
    required this.controller,
    required this.sessionId,
    required this.epoch,
    required this.approvalRequests,
    required this.answeringApprovals,
    required this.answerApproval,
  });

  final RemoteCliTurn turn;
  final RemoteCliController controller;
  final String sessionId;
  final int epoch;
  final List<RemoteCliEvent> approvalRequests;
  final Set<String> answeringApprovals;
  final Future<void> Function(String, {required bool approved}) answerApproval;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final approvals = approvalRequests
        .where((event) => turn.events.any((item) => item.id == event.id))
        .toList(growable: false);
    final status = turn.cancellationUnknown
        ? l.remoteTurnStatusUnknown
        : switch (turn.status) {
            RemoteCliTurnStatus.queued => l.remotePromptQueued,
            RemoteCliTurnStatus.awaitingResponse => l.remoteTurnWaiting,
            RemoteCliTurnStatus.running => l.remoteTurnRunning,
            RemoteCliTurnStatus.complete => l.remoteTurnComplete,
            RemoteCliTurnStatus.incomplete => l.remoteTurnIncomplete,
            RemoteCliTurnStatus.failed => l.remoteTurnFailed,
            RemoteCliTurnStatus.cancelled => l.remoteCancelled,
          };
    return Padding(
      key: Key('remote-turn-card-${turn.key}'),
      padding: const EdgeInsets.only(bottom: Space.s24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (turn.prompt.isNotEmpty) ...[
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: LayoutBuilder(
                builder: (context, constraints) => Container(
                  key: Key('remote-user-prompt-${turn.key}'),
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * Space.userBubbleFraction,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.s12,
                    vertical: Space.s8,
                  ),
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(Radii.dialog),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(
                        turn.prompt,
                        style: TextStyles.body2.copyWith(color: p.text),
                      ),
                      for (final file in turn.attachments)
                        TextButton.icon(
                          key: ValueKey('sent-file-${file.fileId}'),
                          onPressed: () async {
                            try {
                              final data = await controller.gateway.fileContent(
                                file.fileId,
                                maxBytes: 25 * 1024 * 1024,
                              );
                              if (!context.mounted ||
                                  controller.operationEpoch != epoch) {
                                return;
                              }
                              await saveAttachment(
                                file.name.isEmpty ? 'attachment' : file.name,
                                data.contentType,
                                data.bytes,
                              );
                            } catch (error) {
                              if (!context.mounted ||
                                  controller.operationEpoch != epoch) {
                                return;
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    error is ApiError
                                        ? processMessage(l, error.number)
                                        : l.remoteRequestFailed,
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const AppIcon(AppIcons.attach, size: 16),
                          label: Text(file.name.isEmpty ? l.attach : file.name),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: Space.s12),
          ],
          Row(
            children: [
              if (!turn.cancellationUnknown &&
                  (turn.status == RemoteCliTurnStatus.running ||
                      turn.status == RemoteCliTurnStatus.awaitingResponse))
                Padding(
                  padding: const EdgeInsets.only(right: Space.s8),
                  child: SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: p.muted,
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(right: Space.s8),
                  child: AppIcon(
                    turn.status == RemoteCliTurnStatus.failed ||
                            turn.cancellationUnknown
                        ? AppIcons.warning
                        : AppIcons.bot,
                    size: IconSizes.action,
                    color:
                        turn.status == RemoteCliTurnStatus.failed ||
                            turn.cancellationUnknown
                        ? p.warningForeground
                        : p.muted,
                  ),
                ),
              Flexible(
                child: Text(
                  status,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyles.caption1.copyWith(color: p.muted),
                ),
              ),
            ],
          ),
          for (final event in turn.events)
            if (event.kind == 'progress' &&
                event.payload['stage'] == 'cli_command_result_v1')
              SelectableText(
                RemoteCliCommandResult.parse(
                      event.payload['command_result'],
                    )?.text ??
                    _progressText(l, event),
                style: TextStyles.body2.copyWith(color: p.text),
              ),
          if (turn.events.any(
            (e) =>
                e.kind == 'progress' &&
                e.payload['stage'] != 'cli_command_result_v1',
          ))
            _WorkTrace(
              key: ValueKey('remote-work-${turn.key}'),
              turnKey: turn.key,
              running:
                  turn.status == RemoteCliTurnStatus.running ||
                  turn.status == RemoteCliTurnStatus.awaitingResponse,
              hasAnswer: turn.answer.isNotEmpty,
              steps: [
                for (final event in turn.events)
                  if (event.kind == 'progress' &&
                      event.payload['stage'] != 'cli_command_result_v1')
                    _progressText(l, event),
              ].where((line) => line.isNotEmpty).toList(),
            ),
          if (turn.answer.isNotEmpty) ...[
            const SizedBox(height: Space.s8),
            SelectableText(
              turn.answer,
              style: TextStyles.body2.copyWith(color: p.text),
            ),
          ],
          if (turn.status == RemoteCliTurnStatus.failed ||
              (turn.transcriptOutput?.errorNumber ?? turn.errorNumber) != null) ...[
            const SizedBox(height: Space.s8),
            _turnErrorBar(l),
          ],
          for (final event in turn.events.where(
            (event) => event.kind == 'artifact',
          ))
            _ArtifactPreview(
              key: ValueKey('remote-artifact-$sessionId-${event.id}'),
              event: event,
              controller: controller,
              sessionId: sessionId,
              epoch: epoch,
            ),
          for (final event in approvals)
            _ApprovalCard(
              event: event,
              busy: answeringApprovals.contains(
                '${event.payload['approval_id']}',
              ),
              onAnswer: (approved) => answerApproval(
                '${event.payload['approval_id']}',
                approved: approved,
              ),
            ),
        ],
      ),
    );
  }

  Widget _turnErrorBar(AppLocalizations l) {
    final output = turn.transcriptOutput;
    final failureNumber = output?.errorNumber ?? turn.errorNumber;
    final rawFailureMessage = (output?.errorMessage ?? turn.errorMessage ?? '')
        .trim();
    final localizedFailure = failureNumber != null
        ? processMessage(l, failureNumber)
        : rawFailureMessage.isNotEmpty
        ? rawFailureMessage
        : l.remoteRequestFailed;
    final showRawDetail =
        failureNumber != null &&
        rawFailureMessage.isNotEmpty &&
        rawFailureMessage != localizedFailure;
    return MessageBar(
      key: ValueKey('remote-turn-error-${turn.key}'),
      message: showRawDetail
          ? '$localizedFailure ($rawFailureMessage)'
          : localizedFailure,
      kind: NoticeKind.error,
    );
  }

  String _progressText(AppLocalizations l, RemoteCliEvent event) {
    final payload = event.payload;
    final message = payload['message'];
    if (message is String && message.isNotEmpty) return message;
    final status = payload['status'];
    if (status is String) {
      switch (status) {
        case 'command_received':
          return l.remoteProgressCommandReceived;
        case 'cancelled':
          return l.remoteProgressActionCancelled;
        case 'cancel_requested':
          return l.remoteProgressCancelRequested;
        case 'cancel_failed':
          return l.remoteProgressCancelFailed;
        case 'cancel_pending':
          return l.remoteProgressCancelPending;
      }
    }
    for (final key in ['stage', 'step', 'event']) {
      final value = payload[key];
      if (value is String && value.isNotEmpty) return value;
    }
    final notice = payload['notice_number'];
    if (notice is int) return l.remoteTurnProgressNotice(notice);
    return '';
  }
}

class _WorkTrace extends StatefulWidget {
  const _WorkTrace({
    super.key,
    required this.turnKey,
    required this.running,
    required this.hasAnswer,
    required this.steps,
  });

  final String turnKey;
  final bool running;
  final bool hasAnswer;
  final List<String> steps;

  @override
  State<_WorkTrace> createState() => _WorkTraceState();
}

class _WorkTraceState extends State<_WorkTrace> {
  bool? _manualExpanded;

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final expanded = _manualExpanded ?? (widget.running && !widget.hasAnswer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          key: Key('remote-work-toggle-${widget.turnKey}'),
          onPressed: () => setState(() => _manualExpanded = !expanded),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.s8,
              vertical: Space.s4,
            ),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: AppIcon(
            expanded ? AppIcons.collapse : AppIcons.expand,
            size: 16,
            color: p.muted,
          ),
          label: Text(
            '${expanded ? l.remoteHideWork : l.remoteShowWork} (${widget.steps.length})',
            style: TextStyles.caption1.copyWith(color: p.muted),
          ),
        ),
        if (expanded)
          for (final line in widget.steps)
            _EventLine(text: line, icon: AppIcons.activity),
      ],
    );
  }
}

class _ArtifactPreview extends StatefulWidget {
  const _ArtifactPreview({
    super.key,
    required this.event,
    required this.controller,
    required this.sessionId,
    required this.epoch,
  });

  final RemoteCliEvent event;
  final RemoteCliController controller;
  final String sessionId;
  final int epoch;

  @override
  State<_ArtifactPreview> createState() => _ArtifactPreviewState();
}

class _ArtifactPreviewState extends State<_ArtifactPreview> {
  bool _expanded = false;
  bool _loading = false;
  bool _unavailable = false;
  bool _tooLarge = false;
  bool _notImage = false;
  Object? _error;
  Uint8List? _bytes;

  String get _fileId => '${widget.event.payload['file_id'] ?? ''}';
  String get _name => '${widget.event.payload['name'] ?? ''}';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const AppIcon(AppIcons.file),
          title: Text(l.remoteArtifact(_name)),
          trailing: _fileId.isEmpty
              ? ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 180),
                  child: Text(
                    l.remoteArtifactMissingFile,
                    style: TextStyles.caption1.copyWith(color: p.muted),
                  ),
                )
              : MediaQuery.sizeOf(context).width < 600
              ? IconButton(
                  key: Key('remote-artifact-preview-$_fileId'),
                  tooltip: l.remoteArtifactPreview,
                  onPressed: _loading ? null : _togglePreview,
                  icon: AppIcon(_expanded ? AppIcons.collapse : AppIcons.expand),
                )
              : TextButton.icon(
                  key: Key('remote-artifact-preview-$_fileId'),
                  onPressed: _loading ? null : _togglePreview,
                  icon: AppIcon(_expanded ? AppIcons.collapse : AppIcons.expand),
                  label: Text(l.remoteArtifactPreview),
                ),
        ),
        if (_expanded)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.s8),
            child: _previewBody(context),
          ),
      ],
    );
  }

  Widget _previewBody(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_unavailable) return Text(l.remoteArtifactExpired);
    if (_tooLarge) return Text(l.remoteArtifactTooLarge);
    if (_notImage) return Text(l.remoteArtifactNotImage);
    if (_error != null) return Text(l.remoteRequestFailed);
    final bytes = _bytes;
    if (bytes == null) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.control),
            child: Image.memory(
              bytes,
              key: Key('remote-artifact-image-$_fileId'),
              height: 220,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Padding(
                padding: const EdgeInsets.all(Space.s12),
                child: Text(l.remoteArtifactNotImage),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: l.remoteArtifactExpand,
          onPressed: () => _showExpanded(context, bytes),
          icon: AppIcon(AppIcons.fit, color: p.text2),
        ),
      ],
    );
  }

  Future<void> _togglePreview() async {
    if (_expanded) {
      setState(() {
        _expanded = false;
        _bytes = null;
      });
      return;
    }
    setState(() => _expanded = true);
    if (_bytes != null || _loading || _unavailable || _notImage || _tooLarge) {
      return;
    }
    setState(() => _loading = true);
    try {
      final content = await widget.controller.artifactImage(
        _fileId,
        sessionId: widget.sessionId,
        epoch: widget.epoch,
      );
      if (!mounted) return;
      if (content == null) {
        setState(() => _unavailable = true);
        return;
      }
      final signature = _imageType(content.bytes);
      if (signature == null || signature != content.contentType) {
        setState(() => _notImage = true);
        return;
      }
      setState(() => _bytes = Uint8List.fromList(content.bytes));
    } catch (error) {
      if (!mounted) return;
      if (error is ApiError &&
          (error.status == 404 || error.status == 401 || error.status == 403)) {
        setState(() => _unavailable = true);
      } else if (error is ApiError && error.status == 413) {
        setState(() => _tooLarge = true);
      } else {
        setState(() => _error = error);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _imageType(List<int> bytes) {
    bool starts(List<int> prefix) =>
        bytes.length >= prefix.length &&
        List<int>.generate(prefix.length, (index) => bytes[index]).toString() ==
            prefix.toString();
    if (starts(const [137, 80, 78, 71, 13, 10, 26, 10])) return 'image/png';
    if (starts(const [255, 216, 255])) return 'image/jpeg';
    if (starts(const [71, 73, 70, 56, 55, 97]) ||
        starts(const [71, 73, 70, 56, 57, 97])) {
      return 'image/gif';
    }
    return bytes.length >= 12 &&
            String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
            String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP'
        ? 'image/webp'
        : null;
  }

  void _showExpanded(BuildContext context, Uint8List bytes) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(Space.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const AppIcon(AppIcons.close),
                ),
              ),
              Flexible(
                child: InteractiveViewer(
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Text(
                      AppLocalizations.of(context).remoteArtifactNotImage,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnlineBadge extends StatelessWidget {
  const _OnlineBadge({required this.online});
  final bool online;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final color = online ? p.successForeground : p.muted;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.s8,
        vertical: Space.s4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(Radii.circular),
      ),
      child: Text(
        online ? l.remoteOnline : l.remoteOffline,
        style: TextStyles.caption1Strong.copyWith(color: color),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, this.warning = false});
  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final color = warning ? p.warningForeground : p.text2;
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: Space.s16,
        vertical: Space.s4,
      ),
      padding: const EdgeInsets.all(Space.s8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(Radii.control),
      ),
      child: Text(text, style: TextStyles.caption1.copyWith(color: color)),
    );
  }
}

class _EventLine extends StatelessWidget {
  const _EventLine({required this.text, required this.icon});
  final String text;
  final AsodyaIconData icon;

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(icon, size: IconSizes.action, color: p.muted),
          const SizedBox(width: Space.s8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: TextStyles.caption1.copyWith(color: p.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApprovalCard extends StatelessWidget {
  const _ApprovalCard({
    required this.event,
    required this.busy,
    required this.onAnswer,
  });
  final RemoteCliEvent event;
  final bool busy;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final detail =
        event.payload['description'] ?? event.payload['action'] ?? '';
    return Card(
      margin: const EdgeInsets.only(top: Space.s8),
      color: p.surface,
      child: Padding(
        padding: const EdgeInsets.all(Space.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$detail'.isEmpty ? l.remoteApprovalDescription : '$detail',
              style: TextStyles.body2.copyWith(color: p.text),
            ),
            const SizedBox(height: Space.s8),
            Wrap(
              spacing: Space.s8,
              children: [
                AppButton.primary(
                  label: l.remoteApprove,
                  onPressed: busy ? null : () => onAnswer(true),
                ),
                AppButton(
                  label: l.remoteDeny,
                  kind: ButtonKind.secondary,
                  onPressed: busy ? null : () => onAnswer(false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Syntax color is presentation only. The connected CLI owns parsing/actions.
class _RemoteCommandTextController extends TextEditingController {
  List<RemoteCliCommand> _commands = const [];
  set commands(List<RemoteCliCommand> value) {
    if (identical(value, _commands)) return;
    _commands = value;
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final token = text.split(RegExp(r'\s')).first;
    if (!text.startsWith('/') ||
        value.composing.isValid ||
        !_commands.any(
          (command) => command.remoteSafe && command.name == token,
        )) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    return TextSpan(
      style: style,
      children: [
        TextSpan(
          text: token,
          style: TextStyle(color: Palette.from(context).successForeground),
        ),
        TextSpan(text: text.substring(token.length)),
      ],
    );
  }
}

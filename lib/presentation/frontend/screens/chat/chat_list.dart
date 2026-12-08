import 'package:flutter/rendering.dart';
import 'package:flutter/gestures.dart';
import '../../theme/app_icons.dart';
import '../../handlers/api_action.dart';
import '../../handlers/process_messages.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../domain/services/chat_list_controller.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../theme/tokens.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/states.dart';
import '../../widgets/common/surfaces.dart';
import '../../widgets/common/toast.dart';

String relativeTime(AppLocalizations l, String? iso, DateTime now) {
  final time = iso == null ? null : DateTime.tryParse(iso);
  if (time == null) return '';
  final d = now.difference(time.toLocal());
  if (d.inMinutes < 1) return l.justNow;
  if (d.inHours < 1) return l.minutesAgo(d.inMinutes);
  if (d.inDays < 1) return l.hoursAgo(d.inHours);
  return l.daysAgo(d.inDays);
}

enum _Action { pin, rename, delete }

/// Rows in the API order (31.1): title, relative time, running indicator;
/// pin, rename and delete in a context menu.
class ChatList extends StatefulWidget {
  const ChatList({
    super.key,
    required this.controller,
    required this.location,
    this.now,
  });
  final ChatListController controller;
  final String location;
  final DateTime Function()? now;
  @override
  State<ChatList> createState() => _ChatListState();
}

class _ChatListState extends State<ChatList> {
  ChatListController get list => widget.controller;

  @override
  void initState() {
    super.initState();
    list.addListener(_changed);
    list.refresh();
  }

  @override
  void didUpdateWidget(ChatList old) {
    super.didUpdateWidget(old);
    // A new path can mean a new, renamed or deleted chat. The refresh
    // notifies other screens, so it runs after this build, not inside it.
    if (old.location != widget.location) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) list.refresh();
      });
    }
  }

  @override
  void dispose() {
    list.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  Future<void> _act(_Action action, Map<String, dynamic> chat) async {
    final l = AppLocalizations.of(context);
    final id = '${chat['session_id']}';
    switch (action) {
      case _Action.pin:
        await runApiAction(context, () => list.togglePin(chat));
      case _Action.rename:
        final field = TextEditingController(text: '${chat['title']}');
        final ok = await showAppDialog<bool>(
          context,
          title: l.rename,
          content: (c) => AppInput(
            controller: field,
            autofocus: true,
            onSubmitted: (_) => Navigator.pop(c, true),
          ),
          actions: (c) => [
            AppButton.primary(
              label: l.save,
              onPressed: () => Navigator.pop(c, true),
            ),
            AppButton(
              label: l.cancel,
              onPressed: () => Navigator.pop(c, false),
            ),
          ],
        );
        if (ok == true && field.text.trim().isNotEmpty) {
          if (mounted) {
            await runApiAction(
              context,
              () => list.rename(id, field.text.trim()),
            );
          }
        }
      case _Action.delete:
        if (!mounted) return;
        if (!await showConfirmDialog(
          context,
          title: l.deleteChatTitle,
          message: l.deleteChatMessage,
          confirm: l.delete,
          cancel: l.cancel,
          destructive: true,
        )) {
          return;
        }
        await _delete(id);
    }
  }

  Future<void> _delete(String id) async {
    final l = AppLocalizations.of(context);
    final error = await list.delete(id);
    if (!mounted) return;
    if (error != null) {
      showToast(
        context,
        message: apiFailure(l, error),
        kind: NoticeKind.error,
        actionLabel: l.retry,
        onAction: () => _delete(id),
      );
    } else if (widget.location.startsWith('/v1/chats/$id')) {
      GoRouter.maybeOf(context)?.go('/v1/chats');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final now = (widget.now ?? DateTime.now)();
    if (list.error != null && list.chats.isEmpty) {
      return ErrorState(
        message: apiFailure(l, list.error),
        retryLabel: l.retry,
        onRetry: list.refresh,
      );
    }
    if (list.chats.isEmpty) {
      return list.loading
          ? const Center(child: SkeletonBox(width: 160))
          : EmptyState(title: l.noChatsYet, icon: AppIcons.chats);
    }
    // Pinned chats first under "Pinned", the others under "Recent" (#62).
    final pinned = [
      for (final c in list.chats)
        if (c['is_pinned'] == true) c,
    ];
    final recent = [
      for (final c in list.chats)
        if (c['is_pinned'] != true) c,
    ];
    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.s8,
        Space.s12,
        Space.s8,
        Space.s4,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: TextStyles.caption1Strong.copyWith(color: p.muted),
        ),
      ),
    );
    final entries = <Widget Function()>[
      if (list.error != null)
        () => Padding(
          padding: const EdgeInsets.all(Space.s12),
          child: ErrorState(
            message: apiFailure(l, list.error),
            retryLabel: l.retry,
            onRetry: list.refresh,
          ),
        ),
      if (pinned.isNotEmpty) () => header(l.pinnedChats),
      for (final c in pinned) () => _row(context, c, now),
      if (recent.isNotEmpty) () => header(l.recentChats),
      for (final c in recent) () => _row(context, c, now),
    ];
    return ListView.builder(
      key: const Key('chat-list'),
      itemCount: entries.length,
      itemBuilder: (_, i) => entries[i](),
    );
  }

  /// A nav sub item (#62): height 32, `body1`, one line with ellipsis. The
  /// time (or a 16 px spinner while the chat runs) is at the end; the "more"
  /// button (subtle 24) takes its place on hover or focus.
  Widget _row(BuildContext context, Map<String, dynamic> chat, DateTime now) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final id = '${chat['session_id']}';
    final selected = widget.location.startsWith('/v1/chats/$id');
    final running = list.running.contains(id);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s2),
      child: _HistoryRow(
        builder: (showActions) => FoundationFocus(
          child: Material(
            color: selected ? p.selected : Colors.transparent,
            borderRadius: BorderRadius.circular(Radii.control),
            child: InkWell(
              key: Key('chat-$id'),
              borderRadius: BorderRadius.circular(Radii.control),
              hoverColor: p.subtleHover,
              onTap: () => GoRouter.maybeOf(context)?.go('/v1/chats/$id'),
              child: Semantics(
                selected: selected,
                child: SizedBox(
                  height: Space.s32,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          left: Space.s10,
                          right: Space.s4,
                        ),
                        child: Row(
                          children: [
                            if (chat['is_pinned'] == true) ...[
                              Icon(
                                AppIcons.pinSelected,
                                size: IconSizes.chip,
                                color: p.muted,
                              ),
                              const SizedBox(width: Space.s4),
                            ],
                            Expanded(
                              child: Text(
                                '${chat['title']}',
                                key: Key('chat-title-$id'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    (selected
                                            ? TextStyles.body1Strong
                                            : TextStyles.body1)
                                        .copyWith(
                                          color: selected ? p.text : p.text2,
                                        ),
                              ),
                            ),
                            const SizedBox(width: Space.s4),
                            if (running)
                              AppSpinner(
                                key: Key('running-$id'),
                                label: l.running,
                              )
                            else
                              Text(
                                relativeTime(
                                  l,
                                  chat['updated_at'] as String?,
                                  now,
                                ),
                                style: TextStyles.caption1.copyWith(
                                  color: p.muted,
                                ),
                              ),
                            if (showActions) ...[
                              const SizedBox(width: Space.s4),
                              SizedBox.square(
                                dimension: Space.s24,
                                child: FoundationFocus(
                                  child: AppMenu<_Action>(
                                    key: Key('menu-$id'),
                                    tooltip: l.chatActions,
                                    buttonSize: Space.s24,
                                    icon: const Icon(
                                      AppIcons.more,
                                      size: IconSizes.small,
                                    ),
                                    onSelected: (a) => _act(a, chat),
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value: _Action.pin,
                                        child: Text(
                                          chat['is_pinned'] == true
                                              ? l.unpin
                                              : l.pin,
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: _Action.rename,
                                        child: Text(l.rename),
                                      ),
                                      PopupMenuItem(
                                        value: _Action.delete,
                                        child: Text(
                                          l.delete,
                                          style: TextStyle(
                                            color: p.dangerForeground,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        width: Strokes.navIndicator,
                        height: Space.s20,
                        decoration: BoxDecoration(
                          color: selected
                              ? p.brandForeground1
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(Radii.circular),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatefulWidget {
  const _HistoryRow({required this.builder});
  final Widget Function(bool showActions) builder;
  @override
  State<_HistoryRow> createState() => _HistoryRowState();
}

class _HistoryRowState extends State<_HistoryRow> {
  bool hovered = false, focused = false, touch = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() {
      hovered = true;
      touch = false;
    }),
    onExit: (_) => setState(() => hovered = false),
    child: Listener(
      onPointerDown: (event) {
        if (event.kind == PointerDeviceKind.touch) setState(() => touch = true);
      },
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (value) => setState(() => focused = value),
        child: widget.builder(
          hovered ||
              focused ||
              touch ||
              !RendererBinding.instance.mouseTracker.mouseIsConnected,
        ),
      ),
    ),
  );
}

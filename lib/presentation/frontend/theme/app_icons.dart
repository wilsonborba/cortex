import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/widgets.dart';

export 'package:asodya_ui/asodya_ui.dart' show AsodyaIconData;

/// Canonical Adobe Spectrum 2 workflow icon map for Cortex via `asodya_ui`.
///
/// Every icon renders through [AsodyaIcon] (`CustomPainter`) with zero
/// Microsoft Fluent font dependency and zero runtime asset I/O.
abstract final class AppIcons {
  static const AsodyaIconData chats = AsodyaIcons.chat;
  static const AsodyaIconData memory = AsodyaIcons.layers;
  static const AsodyaIconData personas = AsodyaIcons.peopleGroup;
  static const AsodyaIconData usage = AsodyaIcons.chartBar;
  static const AsodyaIconData newChat = AsodyaIcons.edit;
  static const AsodyaIconData temporaryChat = AsodyaIcons.eyeOff;
  static const AsodyaIconData account = AsodyaIcons.userAvatar;
  static const AsodyaIconData profile = AsodyaIcons.user;
  static const AsodyaIconData support = AsodyaIcons.support;
  static const AsodyaIconData settings = AsodyaIcons.settings;
  static const AsodyaIconData systemTheme = AsodyaIcons.deviceDesktop;
  static const AsodyaIconData lightTheme = AsodyaIcons.sun;
  static const AsodyaIconData darkTheme = AsodyaIcons.moon;
  static const AsodyaIconData language = AsodyaIcons.translate;
  static const AsodyaIconData logOut = AsodyaIcons.logout;
  static const AsodyaIconData search = AsodyaIcons.search;
  static const AsodyaIconData microphone = AsodyaIcons.microphone;
  static const AsodyaIconData attach = AsodyaIcons.attach;
  static const AsodyaIconData send = AsodyaIcons.send;
  static const AsodyaIconData stop = AsodyaIcons.closeCircle;
  static const AsodyaIconData copy = AsodyaIcons.copy;
  static const AsodyaIconData copied = AsodyaIcons.check;
  static const AsodyaIconData close = AsodyaIcons.close;
  static const AsodyaIconData more = AsodyaIcons.more;
  static const AsodyaIconData file = AsodyaIcons.document;
  static const AsodyaIconData tag = AsodyaIcons.tag;
  static const AsodyaIconData entity = AsodyaIcons.user;
  static const AsodyaIconData note = AsodyaIcons.note;
  static const AsodyaIconData bot = AsodyaIcons.spark;
  static const AsodyaIconData externalLink = AsodyaIcons.externalLink;
  static const AsodyaIconData pin = AsodyaIcons.pin;
  static const AsodyaIconData unpin = AsodyaIcons.pinOff;
  static const AsodyaIconData delete = AsodyaIcons.delete;
  static const AsodyaIconData retry = AsodyaIcons.refresh;
  static const AsodyaIconData rename = AsodyaIcons.edit;
  static const AsodyaIconData play = AsodyaIcons.play;
  static const AsodyaIconData pause = AsodyaIcons.pause;
  static const AsodyaIconData zoomIn = AsodyaIcons.zoomIn;
  static const AsodyaIconData zoomOut = AsodyaIcons.zoomOut;
  static const AsodyaIconData fit = AsodyaIcons.maximize;
  static const AsodyaIconData expand = AsodyaIcons.chevronDown;
  static const AsodyaIconData collapse = AsodyaIcons.chevronUp;
  static const AsodyaIconData warning = AsodyaIcons.warning;
  static const AsodyaIconData error = AsodyaIcons.error;
  static const AsodyaIconData branchFork = AsodyaIcons.share;
  static const AsodyaIconData info = AsodyaIcons.info;
  static const AsodyaIconData securityBlock = AsodyaIcons.shield;
  static const AsodyaIconData web = AsodyaIcons.globe;
  static const AsodyaIconData jumpToLatest = AsodyaIcons.chevronDown;
  static const AsodyaIconData add = AsodyaIcons.add;
  static const AsodyaIconData calendar = AsodyaIcons.calendar;
  static const AsodyaIconData menu = AsodyaIcons.menu;
  static const AsodyaIconData list = AsodyaIcons.list;
  static const AsodyaIconData folder = AsodyaIcons.folder;
  static const AsodyaIconData apps = AsodyaIcons.apps;
  static const AsodyaIconData back = AsodyaIcons.arrowLeft;
  static const AsodyaIconData next = AsodyaIcons.arrowRight;
  static const AsodyaIconData loading = AsodyaIcons.clock;
  static const AsodyaIconData offline = AsodyaIcons.cloudDisconnected;
  static const AsodyaIconData empty = AsodyaIcons.inbox;
  static const AsodyaIconData notFound = AsodyaIcons.search;
  static const AsodyaIconData login = AsodyaIcons.login;
  static const AsodyaIconData activity = AsodyaIcons.speed;
  static const AsodyaIconData active = AsodyaIcons.checkCircle;
  static const AsodyaIconData category = AsodyaIcons.grid;
  static const AsodyaIconData document = AsodyaIcons.file;
  static const AsodyaIconData success = AsodyaIcons.success;
  static const AsodyaIconData download = AsodyaIcons.download;
  static const AsodyaIconData terminal = AsodyaIcons.terminal;
  static const AsodyaIconData code = AsodyaIcons.code;
  static const AsodyaIconData overview = AsodyaIcons.dashboard;
  static const AsodyaIconData consent = AsodyaIcons.shield;
  static const AsodyaIconData checkboxMark = AsodyaIcons.check;

  // Selected semantic aliases mapped to Spectrum 2 vector icons.
  static const AsodyaIconData chatsSelected = AsodyaIcons.chat;
  static const AsodyaIconData memorySelected = AsodyaIcons.layers;
  static const AsodyaIconData personasSelected = AsodyaIcons.peopleGroup;
  static const AsodyaIconData usageSelected = AsodyaIcons.chartBar;
  static const AsodyaIconData settingsSelected = AsodyaIcons.settings;
  static const AsodyaIconData pinSelected = AsodyaIcons.pin;
  static const AsodyaIconData playSelected = AsodyaIcons.play;
  static const AsodyaIconData sendSelected = AsodyaIcons.send;
  static const AsodyaIconData stopSelected = AsodyaIcons.closeCircle;
  static const AsodyaIconData noteSelected = AsodyaIcons.note;

  /// Spectrum 2 vectors scale cleanly to any dimension without separate glyphs.
  static AsodyaIconData large(AsodyaIconData icon) => icon;

  /// Canonical icon set for automated design verification tests.
  static const List<AsodyaIconData> all = <AsodyaIconData>[
    chats,
    memory,
    personas,
    usage,
    newChat,
    temporaryChat,
    account,
    profile,
    support,
    settings,
    systemTheme,
    lightTheme,
    darkTheme,
    language,
    logOut,
    search,
    microphone,
    attach,
    send,
    stop,
    copy,
    copied,
    close,
    more,
    file,
    tag,
    entity,
    note,
    bot,
    externalLink,
    pin,
    unpin,
    delete,
    retry,
    rename,
    play,
    pause,
    zoomIn,
    zoomOut,
    fit,
    expand,
    collapse,
    warning,
    error,
    branchFork,
    info,
    securityBlock,
    web,
    jumpToLatest,
    add,
    calendar,
    menu,
    list,
    folder,
    apps,
    back,
    next,
    loading,
    offline,
    empty,
    notFound,
    login,
    activity,
    active,
    category,
    document,
    success,
    download,
    terminal,
    code,
    overview,
    consent,
    checkboxMark,
  ];
}

/// Renders an Adobe Spectrum 2 [AsodyaIconData] via [AsodyaIcon].
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final AsodyaIconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return AsodyaIcon(
      icon,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}

class AppSettings {
  AppSettings._();
  static const bool isDevelopment = bool.fromEnvironment('DEVELOPMENT_MODE');

  static const String _middleDot = '\u00B7';
  static const Duration _ictOffset = Duration(hours: 7);

  static final RegExp _forbiddenVersionPrefix = RegExp(
    r'^(release|version|deploy|deployed|updated|build)\b',
    caseSensitive: false,
  );

  /// Single-line version stamp passed by `scripts/build_version.sh` at release time.
  static const String buildVersion = String.fromEnvironment(
    'BUILD_VERSION',
    defaultValue: 'v2.13.0 \u00B7 2026-12-27 20:30:00 ICT',
  );

  /// Machine-readable release version string (Rule 29).
  static const String rawAppVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '2.13.0',
  );

  /// Machine-readable ICT deployment timestamp (Rule 29).
  static const String rawDeployedAtIso = String.fromEnvironment(
    'DEPLOYED_AT',
    defaultValue: '2026-12-27T20:30:00+07:00',
  );

  static final RegExp _rule29StampPattern = RegExp(
    r'^v?([^\s·]+)\s*\u00B7\s*(\d{4}-\d{2}-\d{2})\s+(\d{2}:\d{2}:\d{2})\s+ICT$',
  );

  /// Pure-Dart Rule 29 version normalization (strips optional leading `v`).
  static String normalizeVersion(String version) {
    final trimmed = version.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(version, 'version', 'Version must not be empty.');
    }
    if (trimmed.contains('\n') || trimmed.contains('\r')) {
      throw ArgumentError.value(
        version,
        'version',
        'Version must not contain line breaks.',
      );
    }
    if (_forbiddenVersionPrefix.hasMatch(trimmed)) {
      throw ArgumentError.value(
        version,
        'version',
        'Version must not include forbidden prefix labels.',
      );
    }
    final normalized = (trimmed.startsWith('v') || trimmed.startsWith('V'))
        ? trimmed.substring(1).trim()
        : trimmed;
    if (normalized.isEmpty) {
      throw ArgumentError.value(
        version,
        'version',
        'Version must contain a version number after the v prefix.',
      );
    }
    if (_forbiddenVersionPrefix.hasMatch(normalized)) {
      throw ArgumentError.value(
        version,
        'version',
        'Version must not include forbidden prefix labels.',
      );
    }
    return normalized;
  }

  /// Pure-Dart ICT (`UTC+07:00`) timestamp formatter: `YYYY-MM-DD HH:mm:ss ICT`.
  static String formatIctTimestamp(DateTime instant) {
    final ict = instant.toUtc().add(_ictOffset);
    final year = ict.year.toString().padLeft(4, '0');
    final month = ict.month.toString().padLeft(2, '0');
    final day = ict.day.toString().padLeft(2, '0');
    final hour = ict.hour.toString().padLeft(2, '0');
    final minute = ict.minute.toString().padLeft(2, '0');
    final second = ict.second.toString().padLeft(2, '0');
    return '$year-$month-$day $hour:$minute:$second ICT';
  }

  /// Parsed semantic version string for Rule 29 version display.
  static String get appVersion {
    final match = _rule29StampPattern.firstMatch(buildVersion.trim());
    if (match != null) return match.group(1)!;
    return rawAppVersion;
  }

  /// Parsed deployment [DateTime] for Rule 29 version display.
  static DateTime get deployedAt {
    final match = _rule29StampPattern.firstMatch(buildVersion.trim());
    if (match != null) {
      final parsed = DateTime.tryParse(
        '${match.group(2)}T${match.group(3)}+07:00',
      );
      if (parsed != null) return parsed;
    }
    return DateTime.parse(rawDeployedAtIso);
  }

  /// Canonical Rule 29 single-line label: `v{version} · YYYY-MM-DD HH:mm:ss ICT`.
  static String get formattedVersionLabel =>
      'v${normalizeVersion(appVersion)} $_middleDot ${formatIctTimestamp(deployedAt)}';

  static const String cortexApiBaseUrl =
      'https://api.asodya.com/apps/cortex/v1';
  static const String apiForAppsBaseUrl = 'https://api.asodya.com';
  static const String ssoAuthBaseUrl = 'https://auth.asodya.com';
  static const String ssoLoginRoute = '/login';
  static const String appContextQueryParam = 'app_context';
  static const String authExchangeTokenQueryParam = 'auth_exchange_token';
  static const String authSyncPath = '/sync';
  static const String appIdentifier = 'cortex';

  // Canonical centralized Asodya portal URLs (AS3.RULE.04, ASB.FINAL).
  static const String asodyaBaseUrl = 'https://asodya.com';
  static const String asodyaAboutUrl = 'https://asodya.com/about';
  static const String asodyaPrivacyUrl = 'https://asodya.com/privacy-policy';
  static const String asodyaTermsUrl = 'https://asodya.com/terms-of-service';
  static const String asodyaConsentUrl = 'https://asodya.com/consent';
  static const String asodyaSupportUrl = 'https://supports.asodya.com';
  static const String cortexSupportUrl =
      'https://supports.asodya.com?app=cortex';
  static const String asodyaProfileUrl = 'https://profile.asodya.com';
  static const String asodyaReportsUrl = 'https://reports.asodya.com';

  /// Shared cross-app user avatar URL (ASB.FINAL: `/user/avatar/v1/{user_uuid_id}`).
  static String userAvatarUrl(String userUuidId) =>
      '$apiForAppsBaseUrl/user/avatar/v1/${Uri.encodeComponent(userUuidId.trim())}';

  static const double compactBreakpoint = 600;
  static const double expandedBreakpoint = 1024;
  static const String appContextFernetKey =
      'mEt5jdm9aTbUYnjhQM_tY_CTQL-JvXe0u9VdKEM2KmY=';
}

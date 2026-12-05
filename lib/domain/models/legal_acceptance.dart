enum LegalDocumentType {
  termsOfService('terms_of_service'),
  privacyPolicy('privacy_policy');

  const LegalDocumentType(this.wireName);
  final String wireName;
}

class LegalDocumentStatus {
  const LegalDocumentStatus({
    required this.type,
    required this.accepted,
    required this.version,
    required this.acceptedAt,
    required this.currentVersion,
  });

  final LegalDocumentType type;
  final bool accepted;
  final String? version;
  final String? acceptedAt;
  final String currentVersion;

  bool get requiresAcceptance => !accepted || version != currentVersion;

  factory LegalDocumentStatus.fromJson(LegalDocumentType type, Object? value) {
    if (value is! Map ||
        value['accepted'] is! bool ||
        value['current_version'] is! String) {
      throw const FormatException('Invalid legal document status');
    }
    final version = value['version'];
    final acceptedAt = value['accepted_at'];
    if (version != null && version is! String) {
      throw const FormatException('Invalid legal document version');
    }
    if (acceptedAt != null && acceptedAt is! String) {
      throw const FormatException('Invalid legal acceptance timestamp');
    }
    return LegalDocumentStatus(
      type: type,
      accepted: value['accepted'] as bool,
      version: version as String?,
      acceptedAt: acceptedAt as String?,
      currentVersion: value['current_version'] as String,
    );
  }
}

class LegalAcceptanceStatus {
  const LegalAcceptanceStatus({required this.documents});
  final List<LegalDocumentStatus> documents;

  Iterable<LegalDocumentStatus> get pending =>
      documents.where((document) => document.requiresAcceptance);

  factory LegalAcceptanceStatus.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Invalid legal acceptance status');
    }
    return LegalAcceptanceStatus(
      documents: [
        for (final type in LegalDocumentType.values)
          LegalDocumentStatus.fromJson(type, value[type.wireName]),
      ],
    );
  }
}

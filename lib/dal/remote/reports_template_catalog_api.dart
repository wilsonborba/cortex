import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:reports_view/reports_view.dart' as reports;

import '../../core/settings.dart';

abstract interface class ReportsTemplateCatalog {
  Future<reports.VisualTemplate> groupedBar({required String language});
}

/// Reads the immutable public Reports template catalog. It never authors or
/// publishes template metadata and does not create a Reports dataset.
class ReportsTemplateCatalogApi implements ReportsTemplateCatalog {
  const ReportsTemplateCatalogApi({http.Client? client, String? baseUrl})
    : _client = client,
      _baseUrl = baseUrl ?? AppSettings.apiForAppsBaseUrl;

  final http.Client? _client;
  final String _baseUrl;

  @override
  Future<reports.VisualTemplate> groupedBar({required String language}) async {
    final uri = Uri.parse(
      '$_baseUrl/apps/reports/v1/templates',
    ).replace(queryParameters: {'kind': 'chart', 'lang': language});
    final response =
        await (_client?.get(
              uri,
              headers: const {'Accept': 'application/json'},
            ) ??
            http.get(uri, headers: const {'Accept': 'application/json'}));
    if (response.statusCode != 200) {
      throw FormatException(
        'Reports template catalog returned ${response.statusCode}',
      );
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map) {
      throw const FormatException(
        'Reports template catalog response is invalid',
      );
    }
    // Reports' public endpoint returns {"templates": [...]} directly. Its
    // envelope differs from Cortex telemetry's {"data": ...} responses.
    final templates = decoded['templates'];
    if (templates is! List || templates.any((item) => item is! Map)) {
      throw const FormatException('Reports template list is invalid');
    }
    final matches = templates
        .map(
          (item) => reports.VisualTemplate.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .where(
          (item) =>
              item.templateId == 'grouped_bar' &&
              item.version == 1 &&
              item.kind == 'chart' &&
              item.visual == 'grouped_bar',
        )
        .toList(growable: false);
    if (matches.length != 1) {
      throw const FormatException('Published grouped_bar v1 is unavailable');
    }
    final template = matches.single;
    final category = template.slots.where(
      (slot) => slot.slotName == 'category',
    );
    final value = template.slots.where((slot) => slot.slotName == 'value');
    final sort = template.options.where(
      (option) => option.optionName == 'sort',
    );
    if (category.length != 1 ||
        category.single.role != 'dimension' ||
        category.single.minCount != 1 ||
        category.single.maxCount != 1 ||
        !category.single.acceptedTypes.contains('string') ||
        value.length != 1 ||
        !{'measure', 'value'}.contains(value.single.role) ||
        value.single.minCount != 1 ||
        value.single.maxCount < 1 ||
        value.single.maxCount > 4 ||
        !{
          'integer',
          'float',
          'percent',
        }.every(value.single.acceptedTypes.contains) ||
        sort.length != 1 ||
        sort.single.valueType != 'enum' ||
        sort.single.defaultValue != 'none' ||
        !sort.single.allowedValues.contains('none')) {
      throw const FormatException(
        'Published grouped_bar v1 contract is invalid',
      );
    }
    return template;
  }
}

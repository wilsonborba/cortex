import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:reports_view/reports_view.dart' as reports;

import '../../../../domain/models/telemetry.dart';
import '../../../../domain/models/usage_stats_metric.dart';
import '../../theme/tokens.dart';

/// Builds the temporary in-memory renderer input for the existing telemetry
/// response. No Reports dataset, report, or catalog row is created.
class ReportsStatsAdapter {
  const ReportsStatsAdapter._();

  static reports.DatasetPage page({
    required List<GroupStats> rows,
    required UsageStatsMetric metric,
    required reports.VisualTemplate template,
    required String categoryLabel,
    required String metricLabel,
    required String Function(RunKind) kindLabel,
  }) {
    final descriptor = reports.DatasetDescriptor(
      datasetId: 'usage-stats-local',
      title: metricLabel,
      description: '',
      equation: null,
      fields: [
        reports.FieldInfo(
          name: 'kind',
          label: categoryLabel,
          type: 'string',
          role: 'dimension',
        ),
        reports.FieldInfo(
          name: 'value',
          label: metricLabel,
          type: metric.fieldType,
          role: 'measure',
          unit: metric.unit,
          decimals: metric.decimals,
          missingMeans: 'no_data',
        ),
      ],
      filters: const [],
      dataTier: 'real',
      canView: true,
      visibility: 'restricted',
    );
    final sort = template.options.where(
      (option) => option.optionName == 'sort',
    );
    return reports.DatasetPage(
      descriptor: descriptor,
      rows: [
        for (final row in rows)
          {'kind': kindLabel(row.kind), 'value': metric.valueFor(row)},
      ],
      offset: 0,
      limit: rows.length,
      totalRows: rows.length,
      visual: reports.CardVisualBinding(
        template: template.templateId,
        version: template.version,
        mapping: const {
          'category': ['kind'],
          'value': ['value'],
        },
        options: {if (sort.isNotEmpty) 'sort': sort.first.defaultValue},
      ),
    );
  }

  static bool hasCompleteValues(
    List<GroupStats> rows,
    UsageStatsMetric metric,
  ) => rows.every((row) => metric.valueFor(row) != null);

  static String valueRange(
    List<GroupStats> rows,
    UsageStatsMetric metric,
    String localeName,
  ) {
    final values = rows
        .map(metric.valueFor)
        .whereType<num>()
        .toList(growable: false);
    if (values.isEmpty) return '';
    final minimum = values.reduce((a, b) => a < b ? a : b);
    final maximum = values.reduce((a, b) => a > b ? a : b);
    final formatter = metric.decimals == null
        ? NumberFormat.decimalPattern(localeName)
        : NumberFormat.decimalPatternDigits(
            locale: localeName,
            decimalDigits: metric.decimals!,
          );
    return '${formatter.format(minimum)} - ${formatter.format(maximum)}';
  }

  /// Maps Asodya v3 Obsidian/Light tokens and Purple/Cyan/Green brand accents
  /// into `reports_view` with zero Orange brand color.
  static reports.ReportPalette palette(Palette palette) {
    final brandSeries = <Color>[
      palette.brandPurple,
      palette.brandCyan,
      palette.brandGreen,
    ];
    return reports.ReportPalette(
      canvas: palette.background,
      surface: palette.surface,
      surfaceAlt: palette.raised,
      border: palette.divider,
      textPrimary: palette.text,
      textMuted: palette.muted,
      accent: palette.brandPurple,
      onAccent: palette.onBrand,
      positive: palette.successForeground,
      warning: palette.warningForeground,
      negative: palette.dangerForeground,
      info: palette.infoForeground,
      caution: palette.warningForeground,
      series: List<Color>.generate(
        reports.ReportPalette.slots,
        (i) => brandSeries[i % brandSeries.length],
      ),
      other: palette.muted,
      highlight: palette.brandCyan,
    );
  }
}

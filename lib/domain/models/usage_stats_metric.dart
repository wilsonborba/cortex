import 'telemetry.dart';

/// The existing usage metrics in the order exposed by the selector.
/// Numeric normalization belongs with the telemetry domain, not the chart UI.
enum UsageStatsMetric {
  totalRuns('total_runs', 'integer', 'runs'),
  averageLatency('avg_latency_ms', 'float', 's'),
  averageInputTokens('avg_input_tokens', 'float', 'tokens'),
  averageOutputTokens('avg_output_tokens', 'float', 'tokens'),
  averageTotalTokens('avg_total_tokens', 'float', 'tokens'),
  successRate('success_rate', 'percent', '%', decimals: 1);

  const UsageStatsMetric(
    this.apiKey,
    this.fieldType,
    this.unit, {
    this.decimals,
  });

  final String apiKey;
  final String fieldType;
  final String unit;
  final int? decimals;

  /// Returns the displayed value or null when the producer did not provide a
  /// finite value. Missing telemetry is unknown and must not become zero.
  num? valueFor(GroupStats row) {
    final source = row.values[apiKey];
    if (source == null || !source.toDouble().isFinite) return null;
    if (this == UsageStatsMetric.totalRuns) {
      final value = source.toDouble();
      return value == value.truncateToDouble() ? value.toInt() : null;
    }
    final value = switch (this) {
      UsageStatsMetric.averageLatency => source / 1000,
      UsageStatsMetric.successRate => source * 100,
      _ => source,
    };
    return value.toDouble().isFinite ? value : null;
  }
}

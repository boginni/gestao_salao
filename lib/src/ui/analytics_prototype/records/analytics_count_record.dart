/// One row of a breakdown: what was counted, and how many.
class AnalyticsCountRecord {
  const AnalyticsCountRecord({required this.label, required this.count});

  final String label;

  final int count;
}

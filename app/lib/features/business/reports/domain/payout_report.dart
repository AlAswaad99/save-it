enum ReportFormat {
  pdf('application/pdf'),
  csv('text/csv');

  const ReportFormat(this.mime);
  final String mime;
}

class PayoutReport {
  PayoutReport.fromJson(Map<String, dynamic> json)
    : orders = json['orders'] as int,
      sales = json['sales'] as String,
      commission = json['commission'] as String,
      due = json['due'] as String,
      rows = (json['rows'] as List<dynamic>).reversed.map((raw) {
        final row = raw as Map<String, dynamic>;
        // Already in Dubai wall time. Only the calendar day is displayed.
        final date = (row['collected_at'] as String).substring(0, 10);
        return (
          day: DateTime.parse('${date}T00:00:00Z'),
          code: row['code'] as String,
          total: row['total'] as String,
        );
      }).toList();

  final int orders;
  final String sales;
  final String commission;
  final String due;
  final List<({DateTime day, String code, String total})> rows;
}

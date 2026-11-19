class AdvanceLimitStatus {
  final int employeeId;
  final String mode;
  final String period;
  final String periodLabel;
  final String date;
  final double baseSalary;
  final double? cap;
  final double used;
  final double remaining;
  final bool configured;
  final bool allowed;

  AdvanceLimitStatus({
    required this.employeeId,
    required this.mode,
    required this.period,
    required this.periodLabel,
    required this.date,
    required this.baseSalary,
    required this.cap,
    required this.used,
    required this.remaining,
    required this.configured,
    required this.allowed,
  });

  factory AdvanceLimitStatus.fromJson(Map<String, dynamic> j) {
    double? toD(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    return AdvanceLimitStatus(
      employeeId: (j['employee_id'] as num?)?.toInt() ?? 0,
      mode: (j['mode'] ?? 'percentage').toString(),
      period: (j['period'] ?? 'monthly').toString(),
      periodLabel: (j['period_label'] ?? '').toString(),
      date: (j['date'] ?? '').toString(),
      baseSalary: toD(j['base_salary']) ?? 0,
      cap: toD(j['cap']),
      used: toD(j['used']) ?? 0,
      remaining: toD(j['remaining']) ?? 0,
      configured: j['configured'] == true,
      allowed: j['allowed'] == true,
    );
  }
}

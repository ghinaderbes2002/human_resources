class ShiftAccessStatus {
  final bool allowed;
  final bool enforced;
  final bool requireCheckin;
  final String? workSystem;
  final int? shiftId;
  final String? shiftName;
  final bool? isWorkingDay;
  final bool hasCheckIn;
  final bool hasCheckOut;
  final String? checkInTime;
  final String? checkOutTime;
  final String? windowStart;
  final String? windowEnd;
  final String? windowStartTime;
  final String? windowEndTime;
  final String? checkedAt;
  final String message;
  final String reason;

  const ShiftAccessStatus({
    required this.allowed,
    required this.enforced,
    required this.message,
    required this.reason,
    this.requireCheckin = false,
    this.workSystem,
    this.shiftId,
    this.shiftName,
    this.isWorkingDay,
    this.hasCheckIn = false,
    this.hasCheckOut = false,
    this.checkInTime,
    this.checkOutTime,
    this.windowStart,
    this.windowEnd,
    this.windowStartTime,
    this.windowEndTime,
    this.checkedAt,
  });

  factory ShiftAccessStatus.allowedFallback([String message = 'الوصول مسموح']) {
    return ShiftAccessStatus(
      allowed: true,
      enforced: false,
      message: message,
      reason: 'fallback',
    );
  }

  String get title {
    switch (reason) {
      case 'no_checkin':
        return 'بانتظار بصمة الدخول';
      case 'checked_out':
        return 'تم تسجيل الخروج';
      default:
        return 'التطبيق غير متاح حالياً';
    }
  }

  factory ShiftAccessStatus.fromJson(Map<String, dynamic> j) {
    return ShiftAccessStatus(
      allowed: j['allowed'] == true,
      enforced: j['enforced'] == true,
      requireCheckin: j['require_checkin'] == true,
      workSystem: j['work_system']?.toString(),
      shiftId: j['shift_id'] is num ? (j['shift_id'] as num).toInt() : null,
      shiftName: j['shift_name']?.toString(),
      isWorkingDay: j['is_working_day'] is bool ? j['is_working_day'] as bool : null,
      hasCheckIn: j['has_check_in'] == true,
      hasCheckOut: j['has_check_out'] == true,
      checkInTime: j['check_in_time']?.toString(),
      checkOutTime: j['check_out_time']?.toString(),
      windowStart: j['window_start']?.toString(),
      windowEnd: j['window_end']?.toString(),
      windowStartTime: j['window_start_time']?.toString(),
      windowEndTime: j['window_end_time']?.toString(),
      checkedAt: j['checked_at']?.toString(),
      message: (j['message'] ?? '').toString(),
      reason: (j['reason'] ?? '').toString(),
    );
  }
}

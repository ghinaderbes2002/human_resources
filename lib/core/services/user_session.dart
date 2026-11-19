// user_session.dart
// معلومات المستخدم الحالي وصلاحياته (من بيانات تسجيل الدخول المحفوظة)
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ManagedScope {
  final int id;
  final String name;
  final String roleType;
  final bool isPrimary;

  const ManagedScope({
    required this.id,
    required this.name,
    this.roleType = 'head',
    this.isPrimary = false,
  });

  factory ManagedScope.fromJson(Map<String, dynamic> j) => ManagedScope(
        id: (j['id'] is int) ? j['id'] as int : int.tryParse('${j['id']}') ?? 0,
        name: (j['name'] ?? '').toString(),
        roleType: (j['role_type'] ?? 'head').toString(),
        isPrimary: j['is_primary'] == true,
      );
}

class UserSession {
  final int? userId;
  final String username;
  final String userType;
  final int? employeeId;
  final String? branchName;
  final String? departmentName;
  final List<ManagedScope> managedDepartments;
  final List<ManagedScope> managedBranches;
  /// صلاحية تسجيل بصمة يدوية من التطبيق (تحتاج موافقة المدير)
  final bool allowManualAttendance;

  UserSession({
    this.userId,
    required this.username,
    required this.userType,
    this.employeeId,
    this.branchName,
    this.departmentName,
    this.managedDepartments = const [],
    this.managedBranches = const [],
    this.allowManualAttendance = false,
  });

  static const managerTypes = [
    'branch_head',
    'branch_deputy',
    'department_head',
    'department_deputy',
  ];

  /// رئيس/نائب فرع أو قسم (أو المدير العام)
  bool get isManager =>
      managerTypes.contains(userType) || isSuperAdmin;

  bool get isSuperAdmin => userType == 'super_admin' || userType == 'dev';

  bool get isBranchRole =>
      userType == 'branch_head' || userType == 'branch_deputy';

  bool get isDepartmentRole =>
      userType == 'department_head' || userType == 'department_deputy';

  String get roleLabel {
    switch (userType) {
      case 'branch_head':
        return managedBranches.length > 1 ? 'رئيس فروع' : 'رئيس فرع';
      case 'branch_deputy':
        return managedBranches.length > 1 ? 'نائب رئيس فروع' : 'نائب رئيس فرع';
      case 'department_head':
        return managedDepartments.length > 1 ? 'رئيس أقسام' : 'رئيس قسم';
      case 'department_deputy':
        return managedDepartments.length > 1
            ? 'نائب رئيس أقسام'
            : 'نائب رئيس قسم';
      case 'super_admin':
      case 'dev':
        return 'مدير النظام';
      default:
        return 'موظف';
    }
  }

  /// اسم الفرع/القسم الذي يديره (يدعم أكثر من واحد)
  String? get scopeName {
    if (isBranchRole) {
      if (managedBranches.isNotEmpty) {
        return managedBranches.map((e) => e.name).join('، ');
      }
      return branchName;
    }
    if (isDepartmentRole) {
      if (managedDepartments.isNotEmpty) {
        return managedDepartments.map((e) => e.name).join('، ');
      }
      return departmentName;
    }
    return departmentName ?? branchName;
  }

  static List<ManagedScope> _parseScopes(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => ManagedScope.fromJson(Map<String, dynamic>.from(e)))
        .where((e) => e.id > 0 && e.name.isNotEmpty)
        .toList();
  }

  static Future<UserSession> load() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> user = {};
    try {
      final raw = prefs.getString('user');
      if (raw != null) user = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {}
    final allowManual = user['allow_manual_attendance'] == true ||
        user['allow_manual_attendance'] == 1 ||
        user['allow_manual_attendance']?.toString().toLowerCase() == 'true';
    return UserSession(
      userId: user['id'],
      username: user['username'] ?? '',
      userType: user['user_type'] ?? 'employee',
      employeeId: user['employee']?['id'] ?? prefs.getInt('employee_id'),
      branchName: user['branch']?['name'],
      departmentName: user['department']?['name'],
      managedDepartments: _parseScopes(user['managed_departments']),
      managedBranches: _parseScopes(user['managed_branches']),
      allowManualAttendance: allowManual,
    );
  }
}

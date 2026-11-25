// منطق شاشة «إدارة البصمات» للمدراء: قائمة pending وقبول/رفض
import 'package:get/get.dart';
import 'package:human_resources/core/classes/staterequest.dart';
import 'package:human_resources/core/services/manager/attendance_manager_service.dart';
import 'package:human_resources/model/manager/attendance_models.dart';

class AttendanceApprovalController extends GetxController {
  final AttendanceManagerService _service = AttendanceManagerService();

  Staterequest state = Staterequest.none;
  String errorMessage = '';
  final List<PendingAttendanceRecord> items = [];
  String search = '';
  bool busy = false;

  int _loadToken = 0;

  @override
  void onInit() {
    super.onInit();
    loadPending();
  }

  List<PendingAttendanceRecord> get visible {
    final q = search.trim().toLowerCase();
    if (q.isEmpty) return items;
    return items.where((a) {
      return a.employeeName.toLowerCase().contains(q) ||
          a.id.toString().contains(q) ||
          a.empId.toString().contains(q) ||
          (a.checkInReason ?? '').toLowerCase().contains(q) ||
          (a.checkOutReason ?? '').toLowerCase().contains(q);
    }).toList();
  }

  int get pendingCount => items.length;

  void setSearch(String q) {
    search = q;
    update();
  }

  Future<void> loadPending() async {
    final token = ++_loadToken;
    state = Staterequest.loading;
    errorMessage = '';
    update();

    final res = await _service.fetchPending();
    if (token != _loadToken) return;

    items.clear();
    if (res.ok) {
      items.addAll(res.data ?? const []);
      state = items.isEmpty ? Staterequest.empty : Staterequest.success;
    } else {
      errorMessage = res.message ?? 'فشل جلب البصمات قيد الانتظار';
      state = Staterequest.failure;
    }
    update();
  }

  Future<AttendanceResult<PendingAttendanceRecord>> approve(int id) =>
      _setStatus(id, 'approved');

  Future<AttendanceResult<PendingAttendanceRecord>> reject(int id) =>
      _setStatus(id, 'rejected');

  Future<AttendanceResult<PendingAttendanceRecord>> _setStatus(
    int id,
    String status,
  ) async {
    if (busy) {
      return const AttendanceResult(ok: false, message: 'جاري تنفيذ عملية أخرى');
    }
    busy = true;
    update();
    final res = await _service.updateStatus(id, status);
    if (res.ok) {
      items.removeWhere((e) => e.id == id);
      state = items.isEmpty ? Staterequest.empty : Staterequest.success;
    }
    busy = false;
    update();
    return res;
  }
}

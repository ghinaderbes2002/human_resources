import 'package:get/get.dart';
import 'package:human_resources/core/classes/staterequest.dart';
import 'package:human_resources/core/services/transaction_service.dart';
import 'package:human_resources/model/TransactionModel.dart';
import 'package:human_resources/model/advance_limit_status.dart';

class TransactionController extends GetxController {
  final TransactionService _service = TransactionService();
  List<TransactionModel> transactions = [];
  AdvanceLimitStatus? advanceLimitStatus;

  Staterequest staterequest = Staterequest.none;

  Future<void> loadAdvanceLimitStatus({int? employeeId, String? date}) async {
    final prefsEmployeeId = employeeId;
    if (prefsEmployeeId == null || prefsEmployeeId <= 0) {
      advanceLimitStatus = null;
      update();
      return;
    }
    advanceLimitStatus = await _service.getAdvanceLimitStatus(
      employeeId: prefsEmployeeId,
      date: date,
    );
    update();
  }

  // انشاء سلفة
  /// يرجع true عند النجاح، false عند الفشل (مع رسالة من الـ API إن وُجدت).
  Future<bool> createTransaction({
    required String transactionType,
    required int employeeId,
    required double amount,
    required String documentNumber,
    required String date,
    String? notes,
  }) async {
    staterequest = Staterequest.loading;
    update();

    staterequest = await _service.addTransaction(
      transactionType: transactionType,
      employeeId: employeeId,
      amount: amount,
      documentNumber: documentNumber,
      date: date,
      notes: notes,
    );

    update();

    if (staterequest == Staterequest.success) {
      Get.snackbar("تم", "تمت إضافة العملية بنجاح");
      return true;
    }

    Get.snackbar(
      "فشل",
      _service.lastErrorMessage ?? "لم تتم إضافة العملية",
    );
    return false;
  }

  // إنشاء إجازة (يومية أو ساعية)
  Future<void> createLeave({
    required String transactionType, // "daily_leave" أو "hourly_leave"
    required int employeeId,
    String? startDate,
    String? endDate,
    int? days,
    String? leaveDate,
    int? hours,
    String? startTime,
    String? endTime,
    String? reason,
  }) async {
    staterequest = Staterequest.loading;
    update();

    staterequest = await _service.addLeave(
      transactionType: transactionType,
      employeeId: employeeId,
      startDate: startDate,
      endDate: endDate,
      days: days,
      leaveDate: leaveDate,
      hours: hours,
      startTime: startTime,
      endTime: endTime,
      reason: reason,
    );

    update();

    if (staterequest == Staterequest.success) {
      Get.snackbar("تم", "تمت إضافة الإجازة بنجاح");
      Get.back();
    } else {
      Get.snackbar("فشل", "لم تتم إضافة الإجازة");
    }
  }

Future<void> fetchTransactions() async {
    staterequest = Staterequest.loading;
    update();

    transactions = await _service.getTransactions();

    staterequest = Staterequest.success;
    update();
  }


}

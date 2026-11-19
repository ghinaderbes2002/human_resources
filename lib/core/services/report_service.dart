// attendance_service.dart
import 'package:human_resources/core/classes/api_client.dart';
import 'package:human_resources/core/constant/App_link.dart';
import 'package:human_resources/model/EmployeeMonthlyReportModel.dart';
import '../classes/staterequest_result.dart';

class AttendanceService {
  final ApiClient apiClient = ApiClient();

  Future<StaterequestResult<EmployeeMonthlyReportModel>>
  getEmployeeMonthlyReport({
    required int employeeId,
    required String startDate,
    required String endDate,
    String? token,
  }) async {
    try {
      final url =
          '${ServerConfig().serverLink}/attendances/employee-monthly-report/$employeeId'
          '?startDate=$startDate&endDate=$endDate';

      final response = await apiClient.getData(
        url: url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      final data = response.data;
      if (response.statusCode == 200 &&
          data is Map<String, dynamic> &&
          data['data'] is Map<String, dynamic> &&
          data['data']['daily_records'] is List) {
        final report = EmployeeMonthlyReportModel.fromJson(data['data']);
        return StaterequestResult(isSuccess: true, data: report);
      }

      // رد بدون سجلات يومية (status = warning/error): اعرض رسالة الباك بدل خطأ التحويل
      return StaterequestResult(
        isSuccess: false,
        message: (data is Map && data['message'] is String)
            ? data['message']
            : "فشل جلب تقرير الحضور",
      );
    } catch (error) {
      return StaterequestResult(isSuccess: false, message: error.toString());
    }
  }
}

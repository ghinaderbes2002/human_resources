import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:human_resources/core/classes/api_client.dart';
import 'package:human_resources/core/constant/App_link.dart';
import 'package:human_resources/core/constant/App_routes.dart';
import 'package:human_resources/core/services/user_session.dart';
import 'package:human_resources/model/shift_access_status.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// خدمة فحص وصول الموظف للتطبيق حسب أوقات الوردية.
class ShiftAccessService with WidgetsBindingObserver {
  ShiftAccessService._();
  static final ShiftAccessService instance = ShiftAccessService._();

  final ApiClient _api = ApiClient();
  ShiftAccessStatus? lastStatus;
  bool _checking = false;
  bool _observerAttached = false;
  Timer? _timer;

  void start() {
    if (!_observerAttached) {
      WidgetsBinding.instance.addObserver(this);
      _observerAttached = true;
    }
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 2), (_) {
      enforce(silent: true);
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    if (_observerAttached) {
      WidgetsBinding.instance.removeObserver(this);
      _observerAttached = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      enforce(silent: true);
    }
  }

  Future<ShiftAccessStatus> fetchStatus({bool force = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    if (token.isEmpty) {
      lastStatus = ShiftAccessStatus.allowedFallback();
      return lastStatus!;
    }

    final session = await UserSession.load();
    if (session.isManager) {
      lastStatus = const ShiftAccessStatus(
        allowed: true,
        enforced: false,
        message: 'حساب إداري — قيد الوردية غير مفعّل',
        reason: 'manager_exempt',
      );
      return lastStatus!;
    }

    try {
      final url = '${ServerConfig().serverLink}/shifts/me/shift-access';
      final response = await _api.getData(
        url: url,
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200 && response.data is Map) {
        lastStatus = ShiftAccessStatus.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
        return lastStatus!;
      }
    } catch (e) {
      print('ShiftAccessService.fetchStatus error: $e');
    }

    // عند فشل الشبكة: لا نحظر الموظف حتى لا يُقفل بسبب انقطاع مؤقت
    lastStatus = ShiftAccessStatus.allowedFallback(
      'تعذر التحقق من الوردية — تم السماح مؤقتاً',
    );
    return lastStatus!;
  }

  /// يتحقق ويوجّه لشاشة الحظر أو الداشبورد حسب الحالة.
  /// يرجع true إذا مسموح بالبقاء في التطبيق.
  Future<bool> enforce({bool silent = false}) async {
    if (_checking) return lastStatus?.allowed ?? true;
    _checking = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final loggedIn = prefs.getBool('isLoggedIn') ?? false;
      if (!loggedIn) return true;

      final status = await fetchStatus(force: true);
      final route = Get.currentRoute;

      if (!status.allowed) {
        if (route != AppRoute.outsideShift && route != AppRoute.login) {
          Get.offAllNamed(AppRoute.outsideShift);
        }
        return false;
      }

      // أصبح مسموحاً وهو على شاشة الحظر → ارجع للداشبورد
      if (status.allowed && route == AppRoute.outsideShift) {
        Get.offAllNamed(AppRoute.dashboardPage);
      }
      return true;
    } finally {
      _checking = false;
    }
  }
}

import 'package:get/get.dart';
import 'package:human_resources/core/constant/App_routes.dart';
import 'package:human_resources/view/screen/DailyFingerprintPage.dart';
import 'package:human_resources/view/screen/DashboardPage.dart';
import 'package:human_resources/view/screen/MonthlyReportPage.dart';
import 'package:human_resources/view/screen/MyPerformancePage.dart';
import 'package:human_resources/view/screen/NotificationsPage.dart';
import 'package:human_resources/view/screen/OutsideShiftPage.dart';
import 'package:human_resources/view/screen/TransactionPage.dart';
import 'package:human_resources/view/screen/auth/login.dart';
import 'package:human_resources/view/screen/manager/attendance/AttendanceManagementPage.dart';
import 'package:human_resources/view/screen/manager/attendance/AttendanceStatusPage.dart';
import 'package:human_resources/view/screen/manager/employees/EmployeesManagementPage.dart';
import 'package:human_resources/view/screen/manager/transactions/TransactionsManagementPage.dart';
import 'package:human_resources/view/screen/profilePage.dart';

List<GetPage<dynamic>>? routes = [
  GetPage(name: AppRoute.login, page: () => const Login()),
  GetPage(name: AppRoute.outsideShift, page: () => const OutsideShiftPage()),
  GetPage(name: AppRoute.dashboardPage, page: () => const DashboardPage()),
  GetPage(name: AppRoute.monthlyReport, page: () => const MonthlyReportPage()),
  GetPage(
    name: AppRoute.transactionScreen,
    page: () => const TransactionScreen(),
  ),
  GetPage(
    name: AppRoute.dailyFingerprint,
    page: () => const DailyFingerprintPage(),
  ),
  GetPage(name: AppRoute.myPerformance, page: () => const MyPerformancePage()),
  GetPage(name: AppRoute.notifications, page: () => const NotificationsPage()),
  GetPage(name: AppRoute.profile, page: () => const Profilepage()),

  // شاشات الإدارة
  GetPage(
    name: AppRoute.attendanceManagement,
    page: () => const AttendanceManagementPage(),
  ),
  GetPage(
    name: AppRoute.attendanceStatus,
    page: () => const AttendanceStatusPage(),
  ),
  GetPage(
    name: AppRoute.employeesManagement,
    page: () => const EmployeesManagementPage(),
  ),
  GetPage(
    name: AppRoute.transactionsManagement,
    page: () => const TransactionsManagementPage(),
  ),
];

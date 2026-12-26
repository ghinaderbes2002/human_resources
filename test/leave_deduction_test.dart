import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:human_resources/controller/manager/transaction_manager_controller.dart';
import 'package:human_resources/core/services/manager/transaction_manager_service.dart';
import 'package:human_resources/model/manager/transaction_models.dart';
import 'package:human_resources/view/screen/manager/transactions/transaction_widgets.dart';

/// متحكم بلا شبكة: يسجل ما كان سيُرسل للخادم
class _FakeController extends TransactionManagerController {
  _FakeController(this.attendance);
  final bool attendance;
  final List<double?> sent = [];

  @override
  Future<bool> needsLeaveDeduction(String type) async => attendance && type.endsWith('_leave');

  @override
  Future<TxResult<bool>> approve(int id, {String? notes, double? deductionDays}) async {
    sent.add(deductionDays);
    return Completer<TxResult<bool>>().future; // يكفينا ما أُرسل: لا رد ولا إشعار
  }
}

void main() {
  Future<_FakeController> open(WidgetTester tester,
      {bool attendance = true, String type = 'daily_leave', Map details = const {}}) async {
    tester.view.physicalSize = const Size(360, 640); // شاشة موبايل صغيرة
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ctrl = _FakeController(attendance);
    await tester.pumpWidget(GetMaterialApp(
      home: Scaffold(
        body: TextButton(
          onPressed: () =>
              txApproveFlow(ctrl, 1, type: type, details: TxDetails.fromJson(details)),
          child: const Text('open'),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return ctrl;
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(ElevatedButton, 'موافقة'));
    await tester.pumpAndSettle();
  }

  testWidgets('لا موافقة على إجازة قبل تحديد الخصم', (tester) async {
    final ctrl = await open(tester);
    await submit(tester);
    expect(find.text('حدد خصم الإجازة'), findsOneWidget);
    expect(ctrl.sent, isEmpty);

    await tester.tap(find.text('يوم بيومين (خصم يومين عن كل يوم)'));
    await tester.pumpAndSettle();
    await submit(tester);
    expect(ctrl.sent, [2]);
  });

  testWidgets('المجانية تُرسل صفراً صريحاً', (tester) async {
    final ctrl = await open(tester, type: 'hourly_leave');
    expect(find.text('الإجازة الساعية تُخصم بنسبة ساعاتها من يوم الدوام'), findsOneWidget);
    await tester.tap(find.text('مجانية (بلا خصم)'));
    await submit(tester);
    expect(ctrl.sent, [0]);
  });

  testWidgets('رقم آخر: يرفض الخطأ ويقبل الأرقام العربية', (tester) async {
    final ctrl = await open(tester);
    await tester.tap(find.text('رقم آخر'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '11');
    await submit(tester);
    expect(find.text('اكتب رقماً بين 0 و 10'), findsOneWidget);
    expect(ctrl.sent, isEmpty);

    await tester.enterText(find.byType(TextField).first, '١٫٥');
    await submit(tester);
    expect(ctrl.sent, [1.5]);
  });

  testWidgets('يبدأ بما حدده الموافق السابق', (tester) async {
    final ctrl = await open(tester, details: {'deduction_days': 1.0});
    await submit(tester);
    expect(ctrl.sent, [1]);
  });

  testWidgets('لا يظهر الخصم لغير الإجازات أو لمن لا يحسب الراتب من الدوام', (tester) async {
    for (final (attendance, type) in [(true, 'advance'), (false, 'daily_leave')]) {
      final ctrl = await open(tester, attendance: attendance, type: type);
      expect(find.text('الخصم من الراتب *'), findsNothing);
      await submit(tester);
      expect(ctrl.sent, [null]);
    }
  });

  test('الخصم يظهر بالتفاصيل فقط بعد تحديده', () {
    String? shown(Map j, String type) => Map.fromEntries(TxDetails.fromJson(j).fields(type))['الخصم من الراتب'];
    expect(shown({}, 'daily_leave'), isNull);
    expect(shown({'deduction_days': 0.0}, 'daily_leave'), 'مجانية');
    expect(shown({'deduction_days': 2}, 'hourly_leave'), 'يوم بيومين');
    expect(shown({'deduction_days': 1.5}, 'daily_leave'), '1.5 يوم راتب');
  });
}

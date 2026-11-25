// شاشة «إدارة البصمات» للمدراء — مطابقة لصفحة الويب /employees/attendance-status
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:human_resources/controller/manager/attendance_approval_controller.dart';
import 'package:human_resources/core/classes/staterequest.dart';
import 'package:human_resources/model/manager/attendance_models.dart';
import 'package:human_resources/view/widget/manager/manager_widgets.dart';

class AttendanceStatusPage extends StatefulWidget {
  const AttendanceStatusPage({super.key});

  @override
  State<AttendanceStatusPage> createState() => _AttendanceStatusPageState();
}

class _AttendanceStatusPageState extends State<AttendanceStatusPage> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Get.put(AttendanceApprovalController());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    if (Get.isRegistered<AttendanceApprovalController>()) {
      Get.delete<AttendanceApprovalController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AttendanceApprovalController>(
      builder: (c) {
        return ManagerScaffold(
          title: 'إدارة البصمات',
          actions: [
            IconButton(
              tooltip: 'تحديث',
              onPressed: c.busy ? null : c.loadPending,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.pending_actions_rounded,
                            color: MColors.warning, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'البصمات قيد الانتظار',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: MColors.warning.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'العدد: ${c.pendingCount}',
                            style: const TextStyle(
                              color: MColors.warning,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    MSearchField(
                      controller: _searchCtrl,
                      hint: 'بحث بالاسم أو رقم السجل أو السبب...',
                      onChanged: c.setSearch,
                    ),
                    if (c.busy)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: LinearProgressIndicator(
                          color: MColors.primary,
                          minHeight: 2,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(child: _buildBody(c)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(AttendanceApprovalController c) {
    if (c.state == Staterequest.loading && c.items.isEmpty) {
      return const MLoading();
    }
    if (c.state == Staterequest.failure) {
      return MMessage.error(c.errorMessage, onRetry: c.loadPending);
    }
    if (c.items.isEmpty) {
      return RefreshIndicator(
        color: MColors.primary,
        onRefresh: c.loadPending,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 80),
            MMessage.empty(
              'لا توجد بصمات قيد الانتظار',
              icon: Icons.task_alt_rounded,
            ),
          ],
        ),
      );
    }

    final list = c.visible;
    return RefreshIndicator(
      color: MColors.primary,
      onRefresh: c.loadPending,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: list.isEmpty ? 1 : list.length + 1,
        itemBuilder: (context, i) {
          if (list.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 40),
              child: MMessage.empty(
                'لا نتائج مطابقة للبحث',
                icon: Icons.search_off_rounded,
              ),
            );
          }
          if (i == 0) {
            return const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded,
                      size: 16, color: MColors.textMuted),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'بصمات سجّلها الموظفون من التطبيق وبانتظار قبولك أو رفضك.',
                      style: TextStyle(fontSize: 12, color: MColors.textMuted),
                    ),
                  ),
                ],
              ),
            );
          }
          final item = list[i - 1];
          return _PendingPunchCard(
            record: item,
            busy: c.busy,
            onApprove: () => _approve(c, item),
            onReject: () => _reject(c, item),
          );
        },
      ),
    );
  }

  Future<void> _approve(
    AttendanceApprovalController c,
    PendingAttendanceRecord a,
  ) async {
    if (Get.isSnackbarOpen) Get.closeAllSnackbars();
    final yes = await MDialogs.confirm(
      title: 'تأكيد القبول',
      message: 'هل أنت متأكد من قبول بصمة الموظف: ${a.employeeName}؟',
      confirmText: 'قبول',
      confirmColor: MColors.success,
    );
    if (!yes) return;
    final res = await c.approve(a.id);
    if (res.ok) {
      MDialogs.success(res.message ?? 'تم قبول البصمة بنجاح');
    } else {
      MDialogs.error(res.message ?? 'خطأ في قبول البصمة');
    }
  }

  Future<void> _reject(
    AttendanceApprovalController c,
    PendingAttendanceRecord a,
  ) async {
    if (Get.isSnackbarOpen) Get.closeAllSnackbars();
    final yes = await MDialogs.confirm(
      title: 'تأكيد الرفض',
      message: 'هل أنت متأكد من رفض بصمة الموظف: ${a.employeeName}؟',
      confirmText: 'رفض',
      confirmColor: MColors.danger,
    );
    if (!yes) return;
    final res = await c.reject(a.id);
    if (res.ok) {
      MDialogs.success(res.message ?? 'تم رفض البصمة بنجاح');
    } else {
      MDialogs.error(res.message ?? 'خطأ في رفض البصمة');
    }
  }
}

class _PendingPunchCard extends StatelessWidget {
  final PendingAttendanceRecord record;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _PendingPunchCard({
    required this.record,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  record.employeeName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: MColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'قيد الانتظار',
                  style: TextStyle(
                    color: MColors.warning,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _meta(Icons.calendar_today_rounded,
                  MFormat.dateOnly(record.createdAt)),
              _meta(Icons.login_rounded,
                  'دخول ${MFormat.time(record.checkInTime)}'),
              _meta(Icons.logout_rounded,
                  'خروج ${MFormat.time(record.checkOutTime)}'),
              _meta(Icons.tag_rounded, '#${record.id}'),
              if (record.source != null)
                _meta(Icons.phone_android_rounded, record.sourceLabel),
            ],
          ),
          if (record.reasonSummary != '-') ...[
            const SizedBox(height: 10),
            Text(
              record.reasonSummary,
              style: const TextStyle(
                fontSize: 12.5,
                color: MColors.textMuted,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MColors.danger,
                    side: const BorderSide(color: MColors.danger),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: busy ? null : onReject,
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('رفض'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MColors.success,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: busy ? null : onApprove,
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text('قبول'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: MColors.textMuted),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 12.5, color: MColors.textMuted),
        ),
      ],
    );
  }
}

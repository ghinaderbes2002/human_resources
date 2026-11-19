import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:human_resources/controller/user_controller.dart';
import 'package:human_resources/core/services/shift_access_service.dart';
import 'package:human_resources/model/shift_access_status.dart';

/// شاشة حظر استخدام التطبيق خارج أوقات الوردية.
class OutsideShiftPage extends StatefulWidget {
  const OutsideShiftPage({super.key});

  @override
  State<OutsideShiftPage> createState() => _OutsideShiftPageState();
}

class _OutsideShiftPageState extends State<OutsideShiftPage> {
  ShiftAccessStatus? _status;
  bool _loading = true;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final status = await ShiftAccessService.instance.fetchStatus(force: true);
    if (!mounted) return;
    setState(() {
      _status = status;
      _loading = false;
    });
    if (status.allowed) {
      await ShiftAccessService.instance.enforce();
    }
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    final allowed = await ShiftAccessService.instance.enforce();
    final status = ShiftAccessService.instance.lastStatus;
    if (!mounted) return;
    setState(() {
      _status = status;
      _refreshing = false;
    });
    if (!allowed && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ما زلت خارج أوقات الوردية'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _logout() async {
    final ctrl = Get.isRegistered<UserController>()
        ? Get.find<UserController>()
        : Get.put(UserController());
    ShiftAccessService.instance.stop();
    await ctrl.logout();
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final checkIn = status?.checkInTime;
    final checkOut = status?.checkOutTime;
    final isCheckedOut = status?.reason == 'checked_out';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFFFF5F3),
                Color(0xFFF8F9FA),
                Colors.white,
              ],
            ),
          ),
          child: SafeArea(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFFE85D4A),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      children: [
                        const Spacer(flex: 2),
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE85D4A).withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isCheckedOut
                                ? Icons.logout_rounded
                                : Icons.fingerprint_rounded,
                            size: 56,
                            color: const Color(0xFFE85D4A),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          status?.title ?? 'التطبيق غير متاح حالياً',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1A1A),
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          status?.message.isNotEmpty == true
                              ? status!.message
                              : 'يجب تسجيل بصمة الدخول أولاً لاستخدام التطبيق.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15.5,
                            height: 1.55,
                            color: Color(0xFF4B5563),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (checkIn != null || checkOut != null) ...[
                          const SizedBox(height: 28),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFFFECACA)),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFE85D4A).withOpacity(0.06),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                if (checkIn != null)
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.login_rounded,
                                        color: Color(0xFFE85D4A),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'وقت الدخول: $checkIn',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF374151),
                                        ),
                                      ),
                                    ],
                                  ),
                                if (checkIn != null && checkOut != null)
                                  const SizedBox(height: 12),
                                if (checkOut != null)
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.logout_rounded,
                                        color: Color(0xFFE85D4A),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'وقت الخروج: $checkOut',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF374151),
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ],
                        const Spacer(flex: 3),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: _refreshing ? null : _refresh,
                            icon: _refreshing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.refresh_rounded),
                            label: Text(
                              _refreshing ? 'جاري التحقق...' : 'إعادة المحاولة',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE85D4A),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: const Color(0xFFF3A89D),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            onPressed: _logout,
                            icon: const Icon(Icons.logout_rounded),
                            label: const Text(
                              'تسجيل الخروج',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF6B7280),
                              side: const BorderSide(color: Color(0xFFD1D5DB)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

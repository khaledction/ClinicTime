// =====================================================================
// شاشة التفعيل — البوابة الأولى للتطبيق
// ---------------------------------------------------------------------
// تعرض معرّف الجهاز، تستقبل كود التفعيل، تتحقق منه محلياً عبر
// LicenseVerifier (توقيع رقمي + جهاز + تاريخ)، وتحفظه عند النجاح.
// تعمل بالكامل دون اتصال بالإنترنت.
// =====================================================================

import 'package:clinic_app/core/constant/app_color.dart';
import 'package:clinic_app/core/constant/app_route.dart';
import 'package:clinic_app/core/licensing/license_service.dart';
import 'package:clinic_app/core/licensing/license_verifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final _codeController = TextEditingController();
  String _deviceId = '…';
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadDeviceId();
  }

  Future<void> _loadDeviceId() async {
    final id = await LicenseService.getDeviceId();
    if (mounted) setState(() => _deviceId = id);
  }

  Future<void> _activate() async {
    setState(() {
      _busy = true;
      _error = null;
    });

    final code = _codeController.text.trim();
    final status = LicenseVerifier.verify(code, _deviceId);

    if (status == LicenseStatus.valid) {
      await LicenseService.saveLicense(code);
      if (!mounted) return;
      Get.offAllNamed(AppRoute.splash);
    } else {
      setState(() {
        _busy = false;
        _error = switch (status) {
          LicenseStatus.invalidFormat => 'صيغة كود التفعيل غير صحيحة.',
          LicenseStatus.invalidSignature =>
            'التوقيع الرقمي غير صالح — الكود مزوّر أو تالف.',
          LicenseStatus.wrongDevice =>
            'هذا الكود مخصص لجهاز آخر. تأكد من معرّف الجهاز.',
          LicenseStatus.expired => 'انتهت صلاحية هذا الكود.',
          LicenseStatus.valid => null,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/images/logo/clinic_time_logo.png',
                    width: 96,
                    height: 96,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'ClinicTime',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'تفعيل التطبيق',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColor.grey1),
              ),
              const SizedBox(height: 28),
              const Text(
                'انسخ معرّف الجهاز وأرسله إلى إدارة العيادة، ثم الصق كود التفعيل الذي ستصلك.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.7),
              ),
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'معرّف الجهاز (Device ID)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColor.grey3,
                  border: Border.all(color: AppColor.primary, width: 1.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        _deviceId,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy, size: 20),
                      color: AppColor.primary,
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await Clipboard.setData(
                            ClipboardData(text: _deviceId));
                        messenger.showSnackBar(
                          const SnackBar(
                              content: Text('تم نسخ معرّف الجهاز')),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'كود التفعيل',
                  hintText: 'الصق كود التفعيل هنا…',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                textDirection: TextDirection.ltr,
                textAlign: TextAlign.left,
                style: const TextStyle(fontSize: 12),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: _busy ? null : _activate,
                child: _busy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : const Text('تفعيل التطبيق',
                        style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 16),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shield, size: 15, color: AppColor.grey1),
                  SizedBox(width: 6),
                  Text(
                    'التحقق يتم محلياً بالتوقيع الرقمي — يعمل دون إنترنت',
                    style: TextStyle(fontSize: 12, color: AppColor.grey1),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

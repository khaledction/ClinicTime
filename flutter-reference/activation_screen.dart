// =====================================================================
// شاشة التفعيل (Activation Screen) — لتطبيق Flutter
// ---------------------------------------------------------------------
// تعرض معرّف الجهاز، تستقبل كود التفعيل، تتحقق منه محلياً عبر
// LicenseVerifier، وتحفظه في SharedPreferences عند النجاح.
// =====================================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'device_id_service.dart';
import 'license_verifier.dart';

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

  static const _licenseKey = 'clinic_license_code';

  @override
  void initState() {
    super.initState();
    _loadDeviceId();
  }

  Future<void> _loadDeviceId() async {
    final id = await DeviceIdService.getDeviceId();
    if (mounted) setState(() => _deviceId = id);
  }

  Future<void> _activate() async {
    setState(() {
      _busy = true;
      _error = null;
    });

    final code = _codeController.text.trim();
    // تحقق محلي كامل (توقيع + جهاز + تاريخ) دون إنترنت
    final status = LicenseVerifier.verify(code, _deviceId);

    if (status == LicenseStatus.valid) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_licenseKey, code);
      if (!mounted) return;
      // انتقل إلى الشاشة الرئيسية للتطبيق
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomePlaceholder()),
      );
    } else {
      setState(() {
        _busy = false;
        _error = switch (status) {
          LicenseStatus.invalidFormat => 'صيغة كود التفعيل غير صحيحة.',
          LicenseStatus.invalidSignature => 'التوقيع الرقمي غير صالح — الكود مزوّر أو تالف.',
          LicenseStatus.wrongDevice => 'هذا الكود مخصص لجهاز آخر.',
          LicenseStatus.expired => 'انتهت صلاحية هذا الكود.',
          LicenseStatus.valid => null,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفعيل التطبيق')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.medical_services, size: 64, color: Colors.teal),
            const SizedBox(height: 12),
            const Text(
              'انسخ معرّف الجهاز وأرسله لإدارة العيادة، ثم الصق كود التفعيل.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerRight,
              child: Text('معرّف الجهاز (Device ID)',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                border: Border.all(color: Colors.teal, width: 1.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(child: SelectableText(_deviceId)),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: _deviceId));
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ معرّف الجهاز')),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'كود التفعيل',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _busy ? null : _activate,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: _busy
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('تفعيل التطبيق', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

/// شاشة مؤقتة — استبدلها بشاشة الحجز الرئيسية في تطبيقك
class HomePlaceholder extends StatelessWidget {
  const HomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('تم التفعيل بنجاح ✅')),
    );
  }
}

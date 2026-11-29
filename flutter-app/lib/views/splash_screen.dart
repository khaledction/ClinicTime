import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:clinic_app/core/constant/app_color.dart';
import '../controllers/splash_controller.dart';
import '../shared/spacer.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(SplashController());
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColor.linear1, AppColor.linear2],
            begin: Alignment.topRight,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Spacer(),
            ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Image.asset(
                'assets/images/logo/clinic_time_logo.png',
                width: 140,
                height: 140,
                fit: BoxFit.cover,
              ),
            ),
            VerticalSpacer(18),
            Text(
              'ClinicTime',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            VerticalSpacer(6),
            Text(
              'حجز مواعيد العيادات',
              style: TextStyle(
                color: Colors.white.withValues(alpha: .85),
                fontSize: 14,
              ),
            ),
            Spacer(),
            SpinKitCircle(color: Colors.white, size: 50.0),
            VerticalSpacer(40),
          ],
        ),
      ),
    );
  }
}

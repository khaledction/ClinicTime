import 'package:flutter/material.dart';
import '../../../core/config.dart';
import '../../../core/constant/app_color.dart';

/// بانر ترحيبي بهوية ClinicTime (بدل صورة البانر القديمة)
class HomeCoverSliding extends StatelessWidget {
  const HomeCoverSliding({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Config.spacing15),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: AspectRatio(
          aspectRatio: 326 / 145,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColor.linear1, AppColor.linear2],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
            child: Stack(
              children: [
                // دوائر زخرفية خفيفة
                Positioned(
                  left: -30,
                  top: -30,
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: .10),
                    ),
                  ),
                ),
                Positioned(
                  right: -20,
                  bottom: -45,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: .08),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'ClinicTime',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: .3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'طبيبك، بضغطة واحدة.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .92),
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'احجز موعدك بثقة وراحة بال',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .78),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                // أيقونة اللوغو
                Positioned(
                  left: 16,
                  bottom: 14,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/logo/clinic_time_logo.png',
                      width: 46,
                      height: 46,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

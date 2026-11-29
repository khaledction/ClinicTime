import 'package:flutter/material.dart';
import 'package:clinic_app/main.dart';
import '../../../core/constant/app_color.dart';
import '../../../core/functions/get_greeting_message.dart';

class HomeAppBarTitle extends StatelessWidget {
  const HomeAppBarTitle({super.key});

  /// اسم العرض: من حساب Supabase إن وُجد، وإلا ترحيب عام
  String _displayName() {
    final user = supabase?.auth.currentUser;
    if (user == null) return "بك";
    final name = (user.userMetadata?['full_name'] ??
            user.userMetadata?['name'] ??
            user.email?.split('@').first) as String?;
    if (name == null || name.trim().isEmpty) return "بك";
    return name.trim();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text.rich(
          TextSpan(
            text: "مرحباً ",
            style: TextStyle(fontSize: 18, color: AppColor.black),
            children: [
              TextSpan(
                text: _displayName(),
                style: TextStyle(
                  fontSize: 18,
                  color: AppColor.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Text(
          getGreetingMessage(),
          style: TextStyle(
            fontSize: 14,
            color: AppColor.grey1,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

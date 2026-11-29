import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:clinic_app/core/config.dart';
import 'package:clinic_app/shared/spacer.dart';
import '../../controllers/calendar_controller.dart';
import 'widgets/calendar_status_section.dart';
import 'widgets/calendar_view_body.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(CalendarController());
    return Scaffold(
      body: Padding(
        padding: Config.defaultPadding,
        child: Column(
          children: [
            VerticalSpacer(30),
            CalendarStatusSection(),
            VerticalSpacer(32),
            CalendarViewBody(),
          ],
        ),
      ),
    );
  }
}

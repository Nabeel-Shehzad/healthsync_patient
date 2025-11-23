import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/dashboard_top_bar_title.dart';
import 'package:patient_flutter/common/top_bar_area.dart';
import 'package:patient_flutter/generated/l10n.dart';
import 'package:patient_flutter/screen/appointment_screen/appointment_screen_controller.dart';
import 'package:patient_flutter/screen/appointment_screen/widget/appointments.dart';
import 'package:patient_flutter/utils/color_res.dart';
import 'package:patient_flutter/utils/my_text_style.dart';

class AppointmentScreen extends StatelessWidget {
  final int screenType;

  const AppointmentScreen({super.key, required this.screenType});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AppointmentScreenController());
    return Scaffold(
      backgroundColor: ColorRes.white,
      body: Column(
        children: [
          screenType == 0
              ? DashboardTopBarTitle(title: S.current.appointments)
              : TopBarArea(title: S.current.appointments),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 10),
              itemCount: controller.appointmentFilters.length,
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                return Obx(
                  () => InkWell(
                    onTap: () => controller.onTabChanged(index),
                    child: Container(
                      height: 40,
                      alignment: Alignment.center,
                      margin: EdgeInsets.symmetric(horizontal: 5),
                      padding: EdgeInsets.symmetric(horizontal: 25),
                      decoration: ShapeDecoration(
                          shape: SmoothRectangleBorder(
                            borderRadius: SmoothBorderRadius(cornerRadius: 5, cornerSmoothing: 1),
                          ),
                          color: controller.selectedIndex.value == index
                              ? ColorRes.havelockBlue
                              : ColorRes.whiteSmoke),
                      child: Text(
                        controller.appointmentFilters[index],
                        style: MyTextStyle.montserratMedium(
                          size: 16,
                          color: controller.selectedIndex.value == index
                              ? ColorRes.white
                              : ColorRes.battleshipGrey,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Appointments(controller: controller)
        ],
      ),
    );
  }
}

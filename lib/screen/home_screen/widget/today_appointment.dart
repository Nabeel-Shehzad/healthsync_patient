import 'package:figma_squircle_updated/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/custom_ui.dart';
import 'package:patient_flutter/common/image_builder_custom.dart';
import 'package:patient_flutter/generated/l10n.dart';
import 'package:patient_flutter/model/appointment/fetch_appointment.dart';
import 'package:patient_flutter/screen/appointment_detail_screen/appointment_detail_screen.dart';
import 'package:patient_flutter/screen/home_screen/home_screen.dart';
import 'package:patient_flutter/utils/color_res.dart';
import 'package:patient_flutter/utils/my_text_style.dart';

class TodayAppointment extends StatelessWidget {
  final List<AppointmentData> appointments;

  const TodayAppointment({super.key, required this.appointments});

  @override
  Widget build(BuildContext context) {
    return appointments.isEmpty
        ? SizedBox()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeScreenCatHeading(title: S.current.appointmentsForToday),
              ListView.builder(
                primary: false,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  AppointmentData? appointment = appointments[index];
                  return Padding(
                    padding: const EdgeInsets.only(left: 15.0, right: 15.0, top: 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: () {
                            Get.to(() => const AppointmentDetailScreen(), arguments: appointment);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            decoration: ShapeDecoration(
                                color: ColorRes.havelockBlue,
                                shape: SmoothRectangleBorder(
                                    borderRadius: SmoothBorderRadius(cornerRadius: 15))),
                            child: Row(
                              children: [
                                ImageBuilderCustom(appointment.doctor?.image,
                                    name: appointment.doctor?.name, size: 90, radius: 10),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        appointment.doctor?.name ?? S.current.unKnown,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: MyTextStyle.montserratExtraBold(
                                            size: 16, color: ColorRes.white),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        (appointment.doctor?.degrees ?? '').toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: MyTextStyle.montserratRegular(
                                            size: 11, color: ColorRes.white),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      FittedBox(
                                        child: Container(
                                          height: 26,
                                          alignment: Alignment.center,
                                          padding: const EdgeInsets.symmetric(horizontal: 15),
                                          decoration: BoxDecoration(
                                              color: ColorRes.white.withValues(alpha: 0.10),
                                              borderRadius: BorderRadius.circular(30)),
                                          child: Text(
                                            CustomUi.convert24HoursInto12Hours(appointment.time)
                                                .toUpperCase(),
                                            style: MyTextStyle.montserratMedium(
                                                size: 13, color: ColorRes.white),
                                          ),
                                        ),
                                      )
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  );
                },
              ),
            ],
          );
  }
}

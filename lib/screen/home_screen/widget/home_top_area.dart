import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/generated/l10n.dart';
import 'package:patient_flutter/model/user/registration.dart';
import 'package:patient_flutter/screen/dashboard_screen/dashboard_screen_controller.dart';
import 'package:patient_flutter/screen/message_screen/message_screen.dart';
import 'package:patient_flutter/screen/notification_screen/notification_screen.dart';
import 'package:patient_flutter/screen/search_screen/search_screen.dart';
import 'package:patient_flutter/utils/asset_res.dart';
import 'package:patient_flutter/utils/color_res.dart';
import 'package:patient_flutter/utils/my_text_style.dart';

class HomeTopArea extends StatelessWidget {
  final UserData? userData;

  const HomeTopArea({super.key, this.userData});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: Get.height / 3.9,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      color: ColorRes.havelockBlue,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${S.current.hello}, ${userData?.fullname ?? S.current.unKnown}',
                        style: MyTextStyle.montserratExtraBold(size: 21, color: ColorRes.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        S.current.howAreYouEtc,
                        style: MyTextStyle.montserratLight(size: 15, color: ColorRes.white),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                MessageIcon(),
                InkWell(
                  onTap: () {
                    Get.to(() => const NotificationScreen());
                  },
                  child: Container(
                    height: 45,
                    width: 45,
                    decoration: BoxDecoration(
                        color: ColorRes.white.withValues(alpha: 0.10), shape: BoxShape.circle),
                    child: const Icon(
                      Icons.notifications_rounded,
                      color: ColorRes.white,
                    ),
                  ),
                )
              ],
            ),
            InkWell(
              onTap: () {
                Get.to(() => const SearchScreen());
              },
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  color: ColorRes.white.withValues(alpha: 0.20),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Image.asset(
                      AssetRes.icSearch,
                      color: ColorRes.white.withValues(alpha: 0.75),
                      width: 22,
                      height: 22,
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        S.current.searchForDoctorEtc,
                        style: MyTextStyle.montserratSemiBold(
                          size: 15,
                          color: ColorRes.white.withValues(alpha: 0.8),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MessageIcon extends StatelessWidget {
  const MessageIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardScreenController>();
    return InkWell(
      onTap: () {
        Get.to(() => MessageScreen());
      },
      child: Container(
        width: 50,
        height: 50,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Container(
              height: 45,
              width: 45,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  shape: BoxShape.circle, color: ColorRes.white.withValues(alpha: 0.10)),
              child: Image.asset(AssetRes.icQuote, color: ColorRes.white),
            ),
            Obx(
              () => controller.unReadMessages.isEmpty
                  ? SizedBox()
                  : Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        height: 20,
                        width: 20,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle, color: ColorRes.bittersweet),
                        alignment: Alignment.center,
                        child: Text(
                          controller.unReadMessages.length.toString(),
                          style: MyTextStyle.montserratRegular(color: ColorRes.white, size: 12),
                        ),
                      ),
                    ),
            )
          ],
        ),
      ),
    );
  }
}

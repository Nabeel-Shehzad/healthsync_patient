import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/generated/l10n.dart';
import 'package:patient_flutter/screen/appointment_screen/appointment_screen.dart';
import 'package:patient_flutter/screen/dashboard_screen/dashboard_screen_controller.dart';
import 'package:patient_flutter/screen/dashboard_screen/widget/custom_animated_bottom_bar.dart';
import 'package:patient_flutter/screen/home_screen/home_screen.dart';
import 'package:patient_flutter/screen/profile_screen/profile_screen.dart';
import 'package:patient_flutter/screen/reels_screen/reels_screen.dart';
import 'package:patient_flutter/screen/specialists_screen/specialists_screen.dart';
import 'package:patient_flutter/utils/asset_res.dart';
import 'package:patient_flutter/utils/color_res.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardScreenController());
    return Scaffold(
      backgroundColor: ColorRes.white,
      bottomNavigationBar: _buildBottomBar(controller),
      body: Obx(
        () => controller.currentIndex.value == 0
            ? const HomeScreen()
            : controller.currentIndex.value == 1
                ? const SpecialistsScreen(
                    screenType: 0,
                  )
                : controller.currentIndex.value == 2
                    ? AppointmentScreen(
                        screenType: 0,
                      )
                    : controller.currentIndex.value == 3
                        ? ReelsScreen(
                            profileType: ProfileType.dashboard,
                            reels: controller.reels,
                            initialIndex: 0,
                            categoryData: [],
                          )
                        : const ProfileScreen(),
      ),
    );
  }

  Widget _buildBottomBar(DashboardScreenController controller) {
    return Obx(
      () => CustomAnimatedBottomBar(
        containerHeight: 60,
        selectedIndex: controller.currentIndex.value,
        showElevation: false,
        curve: Curves.easeIn,
        onItemSelected: controller.onItemSelected,
        items: [
          BottomNavyBarItem(image: AssetRes.icHome, title: S.current.home),
          BottomNavyBarItem(
            image: AssetRes.icBag,
            title: S.current.specialists,
          ),
          BottomNavyBarItem(
            image: AssetRes.icListCheck,
            title: S.current.appointments,
          ),
          BottomNavyBarItem(
            image: AssetRes.icReel,
            title: S.current.medReels,
          ),
          BottomNavyBarItem(
            image: AssetRes.icProfile,
            title: S.current.profile,
          ),
        ],
      ),
    );
  }
}

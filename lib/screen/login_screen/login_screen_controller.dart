import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/custom_ui.dart';
import 'package:patient_flutter/generated/l10n.dart';
import 'package:patient_flutter/screen/complete_registration_screen/complete_registration_screen.dart';
import 'package:patient_flutter/screen/dashboard_screen/dashboard_screen.dart';
import 'package:patient_flutter/screen/login_screen/widget/forgot_password_sheet.dart';
import 'package:patient_flutter/screen/registration_screen/registration_screen.dart';
import 'package:patient_flutter/services/api_service.dart';
import 'package:patient_flutter/services/firebase_notification_manager.dart';
import 'package:patient_flutter/services/pref_service.dart';
import 'package:patient_flutter/utils/color_res.dart';
import 'package:patient_flutter/utils/update_res.dart';

class LoginScreenController extends GetxController {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController forgotController = TextEditingController();

  String deviceToken = '';
  PrefService prefService = PrefService();

  @override
  void onInit() {
    getPref();
    super.onInit();
  }

  void onLoginClick() async {
    if (emailController.text.trim().isEmpty) {
      return viewSnackBar(S.current.pleaseEnterEmail);
    }
    if (passwordController.text.trim().isEmpty) {
      return viewSnackBar(S.current.pleaseEnterPassword);
    }
    if (!GetUtils.isEmail(emailController.text.trim())) {
      return viewSnackBar(S.current.pleaseEnterValidEmail);
    }

    CustomUi.loader();

    UserCredential? user =
        await signIn(email: emailController.text.trim(), password: passwordController.text.trim());

    if (user == null) return;

    if (user.user?.emailVerified == false) {
      Get.back();
      return viewSnackBar(S.current.pleaseVerifiedYourEmail);
    }

    FirebaseNotificationManager.shared.getNotificationToken(
      (token) async {
        deviceToken = token;
        ApiService()
            .registration(
          identity: emailController.text.trim(),
          deviceToken: deviceToken,
          deviceType: Platform.isAndroid ? 1 : 2,
          loginType: 1,
          name: emailController.text.split('@')[0],
        )
            .then((value) async {
          Get.back();
          if (value.status == true) {
            PrefService.userId = value.data?.id ?? -1;
            PrefService.identity = value.data?.identity ?? '';
            await prefService.setLogin(key: kLogin, value: true);
            await prefService.saveString(key: kPassword, value: passwordController.text);
            await prefService.saveString(
                key: kRegistrationUser, value: jsonEncode(value.data?.toJson()));
            if (value.data?.phoneNumber == null || value.data!.phoneNumber!.isEmpty) {
              Get.to(() => const CompleteRegistrationScreen(screenType: 1));
            } else {
              Get.offAll(() => const DashboardScreen());
            }
          } else {
            viewSnackBar(value.message.toString());
          }
        });
      },
    );
  }

  ///-------------- SIGN IN METHOD --------------///

  Future<UserCredential?> signIn({required String email, required String password}) async {
    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);

      return userCredential;
    } on FirebaseAuthException catch (e) {
      Get.back();
      if (e.code == 'user-not-found') {
        viewSnackBar(S.current.noUserFoundForThisEmail);
      } else if (e.code == 'wrong-password') {
        viewSnackBar(S.current.passwordDoesntMatch);
      } else {
        viewSnackBar(S.current.somethingWentWrong);
      }

      return null;
    } catch (e) {
      print('Error: $e');
    }
    return null;
  }

  void getPref() async {
    await prefService.init();
  }

  void onForgotPasswordClick() {
    forgotController.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    Get.bottomSheet(
      ForgotPasswordSheet(
        onPressed: () async {
          if (forgotController.text.isEmpty) {
            return viewSnackBar(S.current.pleaseEnterMail);
          }
          Get.back();
          CustomUi.loader();
          try {
            await FirebaseAuth.instance.sendPasswordResetEmail(email: forgotController.text.trim());
            Get.back();

            viewSnackBar(S.current.emailSentSuccessfullySentYourMail);
          } on FirebaseAuthException catch (e) {
            Get.back();
            viewSnackBar("${e.message}");
          }
        },
        forgotController: forgotController,
      ),
    );
  }

  void onRegistrationTap() {
    Get.to(() => const RegistrationScreen());
  }

  void viewSnackBar(String? title) {
    CustomUi.snackBar(message: title, textColor: ColorRes.havelockBlue, bgColor: ColorRes.white);
  }
}

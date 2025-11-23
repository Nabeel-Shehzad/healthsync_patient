import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/custom_ui.dart';
import 'package:patient_flutter/generated/l10n.dart';
import 'package:patient_flutter/model/user/registration.dart';
import 'package:patient_flutter/screen/complete_registration_screen/complete_registration_screen.dart';
import 'package:patient_flutter/screen/dashboard_screen/dashboard_screen.dart';
import 'package:patient_flutter/services/api_service.dart';
import 'package:patient_flutter/services/firebase_notification_manager.dart';
import 'package:patient_flutter/services/pref_service.dart';
import 'package:patient_flutter/utils/update_res.dart';

class RegistrationScreenController extends GetxController {
  TextEditingController fullNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController reTypePasswordController = TextEditingController();
  PrefService prefService = PrefService();

  bool fullNameError = false;
  bool emailError = false;
  bool passwordError = false;
  bool reTypePasswordError = false;

  bool isPasswordVisible = true;
  bool isReTypePasswordVisible = true;

  String deviceToken = '';
  UserCredential? userCredential;
  UserData? userData;

  @override
  void onInit() {
    initPrefService();
    super.onInit();
  }

  void onRegisterClick() async {
    fullNameError = false;
    emailError = false;
    passwordError = false;
    reTypePasswordError = false;
    if (fullNameController.text.trim().isEmpty) {
      fullNameError = true;
    }
    if (emailController.text.trim().isEmpty) {
      emailError = true;
    }

    if (passwordController.text.trim().isEmpty) {
      passwordError = true;
    }
    if (reTypePasswordController.text.trim().isEmpty) {
      reTypePasswordError = true;
    }
    update();
    if (fullNameError || emailError || passwordError || reTypePasswordError) {
      return;
    }
    if (!GetUtils.isEmail(emailController.text.trim())) {
      CustomUi.snackBar(message: S.current.pleaseEnterValidEmail);
      return;
    }
    if (passwordController.text.trim() !=
        reTypePasswordController.text.trim()) {
      CustomUi.snackBar(
          message: S.current.passwordDosentMatchEnterSamePassword);
      return;
    }

    print('User credential $userCredential');

    createUserWithEmailAndPassword();
  }

  Future<void> createUserWithEmailAndPassword() async {
    CustomUi.loader();
    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
              email: emailController.text.trim(),
              password: passwordController.text.trim());

      if (credential.user == null) return;
      userCredential = credential;

      FirebaseNotificationManager.shared.getNotificationToken(
        (token) async {
          deviceToken = token;
          Registration registration = await ApiService.instance.registration(
              name: fullNameController.text.trim(),
              identity: emailController.text.trim(),
              deviceToken: deviceToken,
              deviceType: Platform.isAndroid ? 1 : 2,
              loginType: 1,
              isLogin: 0);
          Get.back();

          if (registration.status == true) {
            Get.back();
            credential.user?.sendEmailVerification();
            CustomUi.snackBar(
                message: S.current.verifyTheLinkSentToYourEmailThenCompleteThe);
          } else {
            CustomUi.snackBar(message: registration.message);
          }
        },
      );
    } on FirebaseAuthException catch (e) {
      Get.back();
      if (e.code == 'weak-password') {
        CustomUi.snackBar(message: S.current.thePasswordProvidedIsTooWeak);
      } else if (e.code == 'email-already-in-use') {
        CustomUi.snackBar(
            message: S.current.theEmailIsAlreadyInUseInTheDoctorApp);
      } else {
        CustomUi.snackBar(message: S.current.somethingWentWrong);
      }
    } catch (e) {
      Get.back();
      CustomUi.snackBar(message: S.current.somethingWentWrong);
    }
  }

  void apiResponse(UserData? userData) async {
    if (userData?.isLogin == 0) {
      PrefService.userId = userData?.id ?? -1;
      PrefService.identity = userData?.identity ?? '';
      await prefService.saveString(
          key: kRegistrationUser, value: jsonEncode(userData?.toJson()));
      if ([
        userData?.countryCode,
        userData?.phoneNumber,
        userData?.gender,
        userData?.dob
      ].any(
        (element) => element == null,
      )) {
        Get.off(() => const CompleteRegistrationScreen(screenType: 0));
      } else {
        Get.offAll(() => DashboardScreen());
      }
    } else {
      CustomUi.snackBar(
          message: S.current.youAreAlreadyRegisteredWithThisEmail);
    }
  }

  void initPrefService() async {
    await prefService.init();
  }

  void onChangePassword() {
    isPasswordVisible = !isPasswordVisible;
    update();
  }

  void onChangedReTypePassword() {
    isReTypePasswordVisible = !isReTypePasswordVisible;
    update();
  }
}

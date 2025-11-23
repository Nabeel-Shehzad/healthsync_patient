import 'dart:convert';
import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/custom_ui.dart';
import 'package:patient_flutter/generated/l10n.dart';
import 'package:patient_flutter/model/custom/countries.dart';
import 'package:patient_flutter/model/user/registration.dart';
import 'package:patient_flutter/screen/complete_registration_screen/complete_registration_screen.dart';
import 'package:patient_flutter/screen/dashboard_screen/dashboard_screen.dart';
import 'package:patient_flutter/screen/login_screen/login_screen.dart';
import 'package:patient_flutter/services/api_service.dart';
import 'package:patient_flutter/services/pref_service.dart';
import 'package:patient_flutter/utils/asset_res.dart';
import 'package:patient_flutter/utils/update_res.dart';

class SplashScreenController extends GetxController {
  PrefService prefService = PrefService();
  UserData? userData;
  Countries? country;
  bool isLoading = false;
  bool isLogin = false;

  @override
  void onInit() {
    super.onInit();
    initializeData();
  }

  Future<void> initializeData() async {
    await prefService.init();
    await _loadCountryData();
    _loadUserPreferences();
    navigateRoot();
  }

  Future<void> _loadCountryData() async {
    final response = await rootBundle.loadString(AssetRes.countryJson);
    country = Countries.fromJson(jsonDecode(response));
    final encodedData = jsonEncode(country?.toJson());
    await prefService.saveString(key: kCountries, value: encodedData);
  }

  void _loadUserPreferences() {
    isLogin = prefService.getBool(key: kLogin) ?? false;
    userData = prefService.getRegistrationData();
    log('message----');
    PrefService.userId = userData?.id ?? -1;
    PrefService.identity = userData?.identity ?? '';
  }

  Future<void> navigateRoot() async {
    _setLoadingState(true);

    final settingsResponse = await ApiService.instance.fetchGlobalSettings();
    print('-------- ${settingsResponse.status} -------');
    if (settingsResponse.status != true) {
      _handleError(S.current.somethingWentWrong);
      return;
    }

    dollar = settingsResponse.data?.currency ?? '\$';

    if (PrefService.userId == -1) {
      return Get.off(() => const LoginScreen());
    } else {
      final profileResponse = await ApiService.instance.fetchMyUserDetails();
      if (profileResponse.status != true) {
        _handleError(S.current.somethingWentWrong);
        return;
      }
      _processProfile(profileResponse.data);
    }
    _setLoadingState(false);
  }

  void _processProfile(UserData? profile) {
    PrefService.userId = profile?.id ?? -1;
    PrefService.identity = profile?.identity ?? '';

    if (profile?.phoneNumber == null || profile!.phoneNumber!.isEmpty) {
      Get.off(() => CompleteRegistrationScreen(screenType: isLogin ? 1 : 0));
    } else {
      Get.offAll(() => const DashboardScreen());
    }
  }

  void _setLoadingState(bool state) {
    isLoading = state;
    update();
  }

  void _handleError(String message) {
    isLoading = false;
    CustomUi.snackBar(message: message);
    update();
  }
}

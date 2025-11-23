import 'dart:convert';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:patient_flutter/common/common_fun.dart';
import 'package:patient_flutter/generated/l10n.dart';
import 'package:patient_flutter/model/chat/chat.dart';
import 'package:patient_flutter/model/custom/countries.dart';
import 'package:patient_flutter/model/global/global_setting.dart';
import 'package:patient_flutter/model/home/home.dart';
import 'package:patient_flutter/model/user/registration.dart';
import 'package:patient_flutter/utils/firebase_res.dart';
import 'package:patient_flutter/utils/update_res.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrefService {
  SharedPreferences? preferences;
  static int userId = -1;
  static String identity = '';

  Future init() async {
    preferences = await SharedPreferences.getInstance();
    return preferences;
  }

  Future<void> saveString({required String key, required String value}) async {
    await preferences?.setString(key, value);
    userId = getRegistrationData()?.id ?? -1;
    log('👉 $userId 👈');
    identity = getRegistrationData()?.identity ?? '';
  }

  List<Categories> getCategories() {
    // Get the JSON string from SharedPreferences
    String? jsonString = getString(key: kDoctorCategory);

    if (jsonString == null) return [];

    // Decode the JSON string into a List of Categories
    List<dynamic> jsonList = jsonDecode(jsonString);

    // Convert each JSON object to a Categories instance
    return jsonList.map((json) => Categories.fromJson(json)).toList();
  }

  Future<void> saveList(
      {required String key, required List<String> value}) async {
    await preferences?.setStringList(key, value);
  }

  String? getString({required String key}) {
    return preferences?.getString(key);
  }

  Future<void> setLogin({required String key, required bool value}) async {
    await preferences?.setBool(key, value);
  }

  bool? getBool({required String key}) {
    return preferences?.getBool(key);
  }

  UserData? getRegistrationData() {
    if (getString(key: kRegistrationUser) == null) {
      return null;
    } else {
      return UserData.fromJson(jsonDecode(getString(key: kRegistrationUser)!));
    }
  }

  GlobalSettingData? getSettings() {
    if (getString(key: kGlobalSetting) == null) return null;
    return GlobalSettingData.fromJson(
      jsonDecode(getString(key: kGlobalSetting)!),
    );
  }

  Countries? getCountries() {
    if (getString(key: kCountries) == null) return null;
    return Countries.fromJson(jsonDecode(getString(key: kCountries)!));
  }

  void updateFirebaseProfile() async {
    FirebaseFirestore db = FirebaseFirestore.instance;
    UserData? userData = getRegistrationData();
    String patientId = CommonFun.setPatientId(patientId: userData?.id);
    db
        .collection(FirebaseRes.userChatList)
        .doc(patientId)
        .collection(FirebaseRes.userList)
        .withConverter(
          fromFirestore: Conversation.fromFirestore,
          toFirestore: (Conversation value, options) {
            return value.toFirestore();
          },
        )
        .get()
        .then((value) {
      for (var element in value.docs) {
        db
            .collection(FirebaseRes.userChatList)
            .doc(element.id)
            .collection(FirebaseRes.userList)
            .doc(patientId)
            .withConverter(
              fromFirestore: Conversation.fromFirestore,
              toFirestore: (Conversation value, options) {
                return value.toFirestore();
              },
            )
            .get()
            .then((value) {
          ChatUser? user = value.data()?.user;
          user?.username = userData?.fullname ?? S.current.unKnown;
          user?.image = userData?.profileImage;
          user?.userid = userData?.id;
          db
              .collection(FirebaseRes.userChatList)
              .doc(element.id)
              .collection(FirebaseRes.userList)
              .doc(patientId)
              .update({FirebaseRes.user: user?.toJson()});
        });
      }
    });
  }
}

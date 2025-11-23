import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/model/chat/chat.dart';
import 'package:patient_flutter/model/reels/reels.dart';
import 'package:patient_flutter/model/user/registration.dart';
import 'package:patient_flutter/services/api_service.dart';
import 'package:patient_flutter/services/firebase_notification_manager.dart';
import 'package:patient_flutter/services/pref_service.dart';
import 'package:patient_flutter/utils/color_res.dart';
import 'package:patient_flutter/utils/firebase_res.dart';
import 'package:patient_flutter/utils/urls.dart';

class DashboardScreenController extends GetxController {
  RxInt currentIndex = 0.obs;
  final inactiveColor = ColorRes.grey;
  PrefService prefService = PrefService();
  FirebaseFirestore db = FirebaseFirestore.instance;
  UserData? userData;
  RxList<Reel> reels = <Reel>[].obs;
  RxList<int> unReadMessages = <int>[].obs;

  static RxBool isPlayController = false.obs;

  void onItemSelected(int value) {
    if (value == 3) {
      isPlayController.value = true;
    } else {
      isPlayController.value = false;
    }
    currentIndex.value = value;

    update();
  }

  @override
  void onInit() {
    super.onInit();
    prefData();
  }

  Future<void> prefData() async {
    await prefService.init();
    userData = prefService.getRegistrationData();
    initChatCount(userData);
    fetchReelsPatientApp();
    getBackgroundNotificationTap();
  }

  void initChatCount(UserData? userData) async {
    db
        .collection(FirebaseRes.userChatList)
        .doc('${userData?.id}P')
        .collection(FirebaseRes.userList)
        .withConverter(
            fromFirestore: (snapshot, options) =>
                Conversation.fromJson(snapshot.data()!),
            toFirestore: (Conversation value, options) {
              return value.toJson();
            })
        .snapshots()
        .listen((event) {
      unReadMessages.value = [];
      for (int i = 0; i < event.docs.length; i++) {
        if ((event.docs[i].data().user?.msgCount ?? 0) > 0) {
          unReadMessages.add(i);
        }
      }
    });
  }

  void fetchReelsPatientApp() {
    ApiService.instance.call(
      url: Urls.fetchReelsPatientApp,
      param: {pUserId: userData?.id},
      completion: (response) {
        Reels data = Reels.fromJson(response);
        if (data.status == true) {
          reels.addAll(data.data ?? []);
        }
      },
    );
  }

  void getBackgroundNotificationTap() {
    if (Platform.isAndroid) {
      FlutterLocalNotificationsPlugin()
          .getNotificationAppLaunchDetails()
          .then((value) {
        if (value?.notificationResponse == null) return;
        if (value?.notificationResponse?.payload == null) return;
        debugPrint('✅ getNotificationAppLaunchDetails');
        Payload payload = Payload.fromJson(
            jsonDecode(value?.notificationResponse?.payload ?? ''));
        FirebaseNotificationManager.shared.onNotificationTap(payload);
      });
    }

    // a terminated state.
    FirebaseMessaging.instance.getInitialMessage().then((value) {
      if (value == null) return;
      if (value.data.isEmpty) return;
      debugPrint('✅ getInitialMessage');
      Payload payload = Payload.fromJson(value.data);
      FirebaseNotificationManager.shared.onNotificationTap(payload);
    });

    // when the app is in the background
    FirebaseMessaging.onMessageOpenedApp.listen((event) {
      Payload payload = Payload.fromJson(event.data);
      debugPrint('✅ onMessageOpenedApp');
      FirebaseNotificationManager.shared.onNotificationTap(payload);
    });
  }
}

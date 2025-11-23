import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:patient_flutter/common/common_fun.dart';
import 'package:patient_flutter/common/custom_ui.dart';
import 'package:patient_flutter/generated/l10n.dart';
import 'package:patient_flutter/model/appointment/fetch_accept_pending_appointments.dart';
import 'package:patient_flutter/model/appointment/fetch_appointment.dart';
import 'package:patient_flutter/model/custom/categories.dart';
import 'package:patient_flutter/model/doctor/fetch_doctor.dart';
import 'package:patient_flutter/screen/confirm_booking_screen/confirm_booking_screen.dart';
import 'package:patient_flutter/services/api_service.dart';
import 'package:patient_flutter/services/pref_service.dart';
import 'package:patient_flutter/utils/const_res.dart';
import 'package:patient_flutter/utils/extention.dart';
import 'package:patient_flutter/utils/update_res.dart';

class SelectDateTimeScreenController extends GetxController {
  int year = DateTime.now().year;
  int month = DateTime.now().month;
  int day = DateTime.now().day;
  Rx<DateTime> selectedDay = DateTime.now().obs;
  TextEditingController problemController = TextEditingController();
  int selectedAppointmentType = 0;
  DoctorData? doctorData;
  List<Patient?> patientList = [Patient(fullname: mySelf)];
  Patient? selectedPatient;
  List<Slots> slotTime = [];
  Slots? selectedSlot;
  List<File> imageFileList = [];
  PrefService prefService = PrefService();

  bool isLoadAppointment = false;
  List<FetchAcceptPendingAppointmentData> acceptPendingData = [];
  List<Patient>? patientData = [];
  AppointmentData? appointmentData;
  ScrollController dateController = ScrollController();

  RxList<DateTime> days = List<DateTime>.generate(
      dateLimit,
      (i) => DateTime.utc(
              DateTime.now().year, DateTime.now().month, DateTime.now().day)
          .add(Duration(hours: 24 * i))).obs;

  @override
  void onInit() {
    doctorData = Get.arguments[0];
    appointmentData = Get.arguments[1];
    fetchDoctorProfile();
    fetchPatientApiCall();

    super.onInit();
  }

  void onDoneClick(int month, int year) {
    this.year = year;
    this.month = month;
    if (DateTime.now().month == month) {
      day = DateTime.now().day;
    } else {
      day = DateTime(year, month).day;
    }
    getDays(year: year, month: month, day: day);
    onSelectedDateClick(
        DateTime(year, month, day),
        days.indexWhere(
          (element) =>
              element.isSameDate(DateTime(year, month, selectedDay.value.day)),
        ));
    update([kSelectDate]);
  }

  void getDays({required int year, required int month, required int day}) {
    days.value = [];
    days.value = List<DateTime>.generate(dateLimit,
        (i) => DateTime.utc(year, month, day).add(Duration(hours: 24 * i)));
  }

  void onSelectedDateClick(DateTime dateTime, int index) {
    selectedSlot = null;
    selectedDay.value = dateTime;
    fetchAcceptedPendingAppointmentsOfDoctorByDate(
        DateFormat(yyyyMMDd).format(dateTime), (data) {
      initSlotList(dateTime, data);
    });
    if (dateController.hasClients &&
        dateController.offset < dateController.position.maxScrollExtent) {
      dateController.animateTo(index * (63 + 8),
          duration: const Duration(milliseconds: 300), curve: Curves.linear);
    }
    year = dateTime.year;
    month = dateTime.month;
    day = dateTime.day;
    update([kSelectTime, kSelectDate]);
  }

  void fetchAcceptedPendingAppointmentsOfDoctorByDate(String date,
      Function(List<FetchAcceptPendingAppointmentData> data) onComplete) async {
    print('date :- $date');
    isLoadAppointment = true;
    update([kSelectTime]);
    ApiService.instance
        .fetchAcceptedPendingAppointmentsOfDoctorByDate(
            doctorId: doctorData?.id ?? -1, date: date)
        .then((value) {
      isLoadAppointment = false;

      if (value.status == true) {
        acceptPendingData = value.data ?? [];
        onComplete(acceptPendingData);
        update([kSelectTime]);
      } else {
        CustomUi.snackBar(message: value.message);
      }
    });
  }

  void fetchPatientApiCall() async {
    await prefService.init();
    String response = prefService.getString(key: kPatient) ?? '';
    if (response.isNotEmpty) {
      Iterable l = jsonDecode(response);
      patientData = List<Patient>.from(l.map((e) => Patient.fromJson(e)));
      patientList.addAll(patientData ?? []);
      update();
    }
  }

  void onPatientChange(Patient? onChange) {
    selectedPatient = onChange!;
    update();
  }

  void onTimeTap(Slots? slots) {
    selectedSlot = slots;
    update([kSelectTime]);
  }

  void onAppointmentTypeTap(int index) {
    selectedAppointmentType = index;
    update([kAppointmentType]);
  }

  void initSlotList(
      DateTime time, List<FetchAcceptPendingAppointmentData> bookedData) {
    slotTime = [];
    bool isToday = DateFormat('yyyy-MM-dd').format(DateTime.now().toLocal()) ==
        DateFormat('yyyy-MM-dd').format(selectedDay.value.toLocal());

    if (doctorData?.holidays?.any((holiday) =>
            DateFormat('yyyy-MM-dd').format(time) == holiday.date) ??
        false) {
      slotTime = [];
    } else {
      for (var slot in doctorData?.slots ?? []) {
        if (time.weekday == slot.weekday &&
            (!isToday ||
                slot.time!.compareTo(
                        '${0.convert2Digits(TimeOfDay.now().hour)}${0.convert2Digits(TimeOfDay.now().minute)}') ==
                    1)) {
          slotTime.add(slot);
        }
      }

      for (var slotData in slotTime) {
        var bookedSlots = bookedData
            .where((element) => element.time == slotData.time)
            .toList();
        slotData.calculateBookedSlots(bookedSlots.length);
      }

      slotTime.sort((a, b) {
        if (a.remainSlot == 0 ||
            a.time!.compareTo(
                    '${0.convert2Digits(TimeOfDay.now().hour)}${0.convert2Digits(TimeOfDay.now().minute)}') <
                1) {
          return 1;
        }
        return -1;
      });

      update([kSelectTime]);
    }
  }

  void onAttachDocument() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage(
      imageQuality: 50,
    );
    if (images.isEmpty) return;
    if (images.isNotEmpty) {
      for (XFile image in images) {
        var i = File(image.path);
        imageFileList.add(i);
      }
    }
    update([kAttachDocument]);
  }

  void onRescheduleTap() {
    if (selectedSlot?.time == null) {
      CustomUi.snackBar(
        message: S.current.pleaseSelectAppointmentTime,
      );
      return;
    }
    CustomUi.loader();
    ApiService.instance
        .rescheduleAppointment(
            userId: appointmentData?.userId,
            appointmentId: appointmentData?.id,
            date: DateFormat(yyyyMMDd).format(selectedDay.value.toUtc()),
            time: selectedSlot?.time)
        .then((value) {
      if (value.status == true) {
        Get.back();
        Get.back();
        ApiService.instance.scheduleAppointmentReminders(
            appointmentID: value.data?.id ?? -1,
            scheduledAt: CommonFun.sendScheduledAtTime(
                time: selectedSlot?.time ?? '',
                date: DateFormat(yyyyMMDd).format(selectedDay.value.toUtc()),
                prefService: prefService));
        CustomUi.snackBar(message: value.message ?? '');
      } else {
        CustomUi.snackBar(message: value.message ?? '');
      }
    });
  }

  void onMakePaymentClick() {
    if (selectedSlot?.time == null) {
      CustomUi.infoSnackBar(S.current.pleaseSelectAppointmentTime);
      return;
    } else if (problemController.text.isEmpty) {
      CustomUi.infoSnackBar(S.current.pleaseExplainYourProblem);
      return;
    } else {
      AppointmentDetail detail = AppointmentDetail(
          date: DateFormat(yyyyMMDd, 'en').format(selectedDay.value.toUtc()),
          time: selectedSlot?.time ?? '',
          problem: problemController.text,
          type: selectedAppointmentType,
          patientId: selectedPatient?.id,
          documents: imageFileList,
          serviceAmount: doctorData?.consultationFee);
      Get.to(() => const ConfirmBookingScreen(),
          arguments: [detail, doctorData]);
    }
  }

  onImageDelete(File? imageFileList) {
    this.imageFileList.remove(imageFileList);
    update([kAttachDocument]);
  }

  void fetchDoctorProfile() {
    ApiService.instance
        .fetchDoctorProfile(doctorId: doctorData?.id)
        .then((value) {
      doctorData = value.data;
      onSelectedDateClick(selectedDay.value, 0);
      rescheduleAppointment();
      update();
    });
  }

  void rescheduleAppointment() {
    selectedAppointmentType = appointmentData?.type ?? 0;
    selectedPatient = patientList.firstWhere((element) {
      return element?.id == appointmentData?.patientId;
    });
    problemController = TextEditingController(text: appointmentData?.problem);
    update();
    update([kAppointmentType]);
  }
}

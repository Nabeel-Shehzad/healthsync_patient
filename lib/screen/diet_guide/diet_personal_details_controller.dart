import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/custom_ui.dart';
import 'package:patient_flutter/model/diet/nutrition_data.dart';
import 'package:patient_flutter/screen/diet_guide/diet_nutrition_details_screen.dart';
import 'package:patient_flutter/services/pref_service.dart';

class DietPersonalDetailsController extends GetxController {
  TextEditingController ageController = TextEditingController();
  TextEditingController heightController = TextEditingController();
  TextEditingController weightController = TextEditingController();

  String? selectedGender;
  String? selectedActivityLevel;
  List<String> selectedHealthConditions = [];

  List<String> genderOptions = ['Male', 'Female', 'Other'];

  List<String> activityLevels = [
    'Sedentary',
    'Light',
    'Moderate',
    'Active',
    'Very Active',
  ];

  List<String> healthConditionOptions = [
    'Hypertension',
    'Diabetes',
    'Heart Disease',
    'High Cholesterol',
    'None',
  ];

  NutritionData nutritionData = NutritionData();

  void onGenderChanged(String? value) {
    selectedGender = value;
    update();
  }

  void onActivityLevelChanged(String? value) {
    selectedActivityLevel = value;
    update();
  }

  void toggleHealthCondition(String condition) {
    if (condition == 'None') {
      selectedHealthConditions.clear();
      selectedHealthConditions.add('None');
    } else {
      selectedHealthConditions.remove('None');
      if (selectedHealthConditions.contains(condition)) {
        selectedHealthConditions.remove(condition);
      } else {
        selectedHealthConditions.add(condition);
      }
    }
    update();
  }

  void onNextPressed() {
    // Validation
    if (ageController.text.isEmpty) {
      CustomUi.snackBar(message: 'Please enter your age');
      return;
    }
    if (selectedGender == null) {
      CustomUi.snackBar(message: 'Please select your gender');
      return;
    }
    if (heightController.text.isEmpty) {
      CustomUi.snackBar(message: 'Please enter your height');
      return;
    }
    if (weightController.text.isEmpty) {
      CustomUi.snackBar(message: 'Please enter your weight');
      return;
    }
    if (selectedActivityLevel == null) {
      CustomUi.snackBar(message: 'Please select your activity level');
      return;
    }

    // Save data to model
    nutritionData.userId = PrefService.userId;
    nutritionData.age = int.tryParse(ageController.text);
    nutritionData.gender = selectedGender;
    nutritionData.height = double.tryParse(heightController.text);
    nutritionData.weight = double.tryParse(weightController.text);
    nutritionData.activityLevel = selectedActivityLevel;
    nutritionData.healthConditions =
        selectedHealthConditions.isEmpty ? null : selectedHealthConditions;

    // Navigate to next screen
    Get.to(() => DietNutritionDetailsScreen(nutritionData: nutritionData));
  }

  @override
  void onClose() {
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.onClose();
  }
}

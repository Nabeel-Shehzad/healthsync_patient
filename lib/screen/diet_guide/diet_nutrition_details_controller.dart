import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/custom_ui.dart';
import 'package:patient_flutter/model/diet/diet_plan.dart';
import 'package:patient_flutter/model/diet/nutrition_data.dart';
import 'package:patient_flutter/screen/diet_guide/diet_plan_screen.dart';
import 'package:patient_flutter/services/api_service.dart';
import 'package:patient_flutter/services/pref_service.dart';

class DietNutritionDetailsController extends GetxController {
  final NutritionData nutritionData;

  DietNutritionDetailsController(this.nutritionData);

  TextEditingController sleepHoursController = TextEditingController();
  TextEditingController targetCaloriesController = TextEditingController();
  TextEditingController waterIntakeController = TextEditingController();
  TextEditingController medicalNotesController = TextEditingController();

  TimeOfDay? breakfastTime;
  TimeOfDay? lunchTime;
  TimeOfDay? dinnerTime;

  String? selectedDietaryPreference;
  List<String> selectedAllergies = [];
  bool isLoading = false;

  List<String> dietaryPreferences = [
    'None',
    'Vegetarian',
    'Vegan',
    'Ketogenic',
    'Paleo',
    'Gluten Free',
  ];

  List<String> allergyOptions = [
    'Dairy',
    'Nuts',
    'Gluten',
    'Eggs',
    'Soy',
    'Fish',
    'Shellfish',
  ];

  @override
  void onInit() {
    super.onInit();
    breakfastTime = const TimeOfDay(hour: 8, minute: 0);
    lunchTime = const TimeOfDay(hour: 13, minute: 0);
    dinnerTime = const TimeOfDay(hour: 19, minute: 0);
  }

  void onDietaryPreferenceChanged(String? value) {
    selectedDietaryPreference = value;
    update();
  }

  void toggleAllergy(String allergy) {
    if (selectedAllergies.contains(allergy)) {
      selectedAllergies.remove(allergy);
    } else {
      selectedAllergies.add(allergy);
    }
    update();
  }

  Future<void> selectTime(BuildContext context, String meal) async {
    TimeOfDay? initialTime;
    if (meal == 'breakfast') initialTime = breakfastTime;
    if (meal == 'lunch') initialTime = lunchTime;
    if (meal == 'dinner') initialTime = dinnerTime;

    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
    );

    if (picked != null) {
      if (meal == 'breakfast') breakfastTime = picked;
      if (meal == 'lunch') lunchTime = picked;
      if (meal == 'dinner') dinnerTime = picked;
      update();
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<void> onGeneratePlanPressed() async {
    // Validation
    if (sleepHoursController.text.isEmpty) {
      CustomUi.snackBar(message: 'Please enter your sleep hours');
      return;
    }

    // Update nutrition data with Screen 2 details
    nutritionData.sleepHours = double.tryParse(sleepHoursController.text);
    nutritionData.breakfastTime =
        breakfastTime != null ? _formatTime(breakfastTime!) : null;
    nutritionData.lunchTime =
        lunchTime != null ? _formatTime(lunchTime!) : null;
    nutritionData.dinnerTime =
        dinnerTime != null ? _formatTime(dinnerTime!) : null;
    nutritionData.targetCalories = targetCaloriesController.text.isNotEmpty
        ? int.tryParse(targetCaloriesController.text)
        : null;
    nutritionData.dietaryPreference = selectedDietaryPreference;
    nutritionData.foodAllergies =
        selectedAllergies.isEmpty ? null : selectedAllergies;
    nutritionData.waterIntake = waterIntakeController.text.isNotEmpty
        ? double.tryParse(waterIntakeController.text)
        : null;
    nutritionData.medicalNotes = medicalNotesController.text.isNotEmpty
        ? medicalNotesController.text
        : null;

    isLoading = true;
    update();

    try {
      // Get user ID from preferences
      final userId = PrefService.userId;
      if (userId == 0) {
        throw Exception('User not logged in');
      }
      nutritionData.userId = userId;

      print('=== DIET GUIDE DEBUG ===');
      print('Step 1: Submitting nutrition details...');
      print('User ID: $userId');
      print('Data: ${nutritionData.toJson()}');

      // Step 1: Submit nutrition details
      final submitResponse = await ApiService.instance
          .submitNutritionDetails(nutritionData.toJson());

      print('Submit Response: $submitResponse');

      if (submitResponse['status'] != true) {
        final errorMsg =
            submitResponse['message'] ?? 'Failed to save nutrition details';
        print('Submit Error: $errorMsg');
        throw Exception(errorMsg);
      }

      print('Step 2: Generating diet plan...');

      // Step 2: Generate diet plan
      final generateResponse =
          await ApiService.instance.generateDietPlan(userId);

      print('Generate Response: $generateResponse');

      if (generateResponse['status'] != true) {
        final errorMsg =
            generateResponse['message'] ?? 'Failed to generate diet plan';
        print('Generate Error: $errorMsg');
        throw Exception(errorMsg);
      }

      print('Step 3: Parsing response...');

      // Parse response
      final dietPlanResponse = DietPlanResponse.fromJson(generateResponse);

      print('Success! Navigating to diet plan screen...');
      print('=== END DEBUG ===');

      isLoading = false;
      update();

      // Navigate to diet plan screen
      Get.off(() => DietPlanScreen(dietPlanResponse: dietPlanResponse));
    } catch (e, stackTrace) {
      isLoading = false;
      update();

      print('=== ERROR ===');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('=== END ERROR ===');

      CustomUi.snackBar(
        message: 'Error: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  @override
  void onClose() {
    sleepHoursController.dispose();
    targetCaloriesController.dispose();
    waterIntakeController.dispose();
    medicalNotesController.dispose();
    super.onClose();
  }
}

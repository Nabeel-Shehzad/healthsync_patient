import 'package:get/get.dart';
import 'package:patient_flutter/model/diet/diet_plan.dart';

class DietPlanController extends GetxController {
  final DietPlanResponse dietPlanResponse;

  DietPlanController(this.dietPlanResponse);

  List<Meal> meals = [];
  List<String> foodsToAvoid = [];
  MealTimings? mealTimings;
  NutritionalSummary? nutritionalSummary;
  String? aiTips;

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  void _initializeData() {
    final data = dietPlanResponse.data;
    if (data != null) {
      meals = data.planData?.meals ?? [];
      foodsToAvoid = data.foodsToAvoid ?? [];
      mealTimings = data.mealTimings;
      nutritionalSummary = data.nutritionalSummary;
      aiTips = data.aiTips;
    }
  }
}

class DietPlanResponse {
  bool? status;
  String? message;
  DietPlanData? data;

  DietPlanResponse({this.status, this.message, this.data});

  factory DietPlanResponse.fromJson(Map<String, dynamic> json) {
    return DietPlanResponse(
      status: json['status'],
      message: json['message'],
      data: json['data'] != null ? DietPlanData.fromJson(json['data']) : null,
    );
  }
}

class DietPlanData {
  int? id;
  int? userId;
  int? nutritionId;
  MealPlan? planData;
  List<String>? foodsToAvoid;
  MealTimings? mealTimings;
  NutritionalSummary? nutritionalSummary;
  String? aiTips;
  String? createdAt;

  DietPlanData({
    this.id,
    this.userId,
    this.nutritionId,
    this.planData,
    this.foodsToAvoid,
    this.mealTimings,
    this.nutritionalSummary,
    this.aiTips,
    this.createdAt,
  });

  factory DietPlanData.fromJson(Map<String, dynamic> json) {
    return DietPlanData(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      userId: json['user_id'] is String
          ? int.parse(json['user_id'])
          : json['user_id'],
      nutritionId: json['nutrition_id'] is String
          ? int.parse(json['nutrition_id'])
          : json['nutrition_id'],
      planData: json['plan_data'] != null
          ? MealPlan.fromJson(json['plan_data'])
          : null,
      foodsToAvoid: json['foods_to_avoid'] != null
          ? List<String>.from(json['foods_to_avoid'])
          : null,
      mealTimings: json['meal_timings'] != null
          ? MealTimings.fromJson(json['meal_timings'])
          : null,
      nutritionalSummary: json['nutritional_summary'] != null
          ? NutritionalSummary.fromJson(json['nutritional_summary'])
          : null,
      aiTips: json['ai_tips'],
      createdAt: json['created_at'],
    );
  }
}

class MealPlan {
  List<Meal>? meals;
  Nutrients? nutrients;

  MealPlan({this.meals, this.nutrients});

  factory MealPlan.fromJson(Map<String, dynamic> json) {
    return MealPlan(
      meals: json['meals'] != null
          ? (json['meals'] as List).map((m) => Meal.fromJson(m)).toList()
          : null,
      nutrients: json['nutrients'] != null
          ? Nutrients.fromJson(json['nutrients'])
          : null,
    );
  }
}

class Meal {
  int? id;
  String? title;
  int? readyInMinutes;
  int? servings;
  String? sourceUrl;
  String? image;

  Meal({
    this.id,
    this.title,
    this.readyInMinutes,
    this.servings,
    this.sourceUrl,
    this.image,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    // If image is just a filename, construct full URL
    String? imageUrl = json['image'];
    if (imageUrl != null && !imageUrl.startsWith('http')) {
      imageUrl = 'https://spoonacular.com/recipeImages/$imageUrl';
    }

    return Meal(
      id: json['id'],
      title: json['title'],
      readyInMinutes: json['readyInMinutes'],
      servings: json['servings'],
      sourceUrl: json['sourceUrl'],
      image: imageUrl,
    );
  }
}

class Nutrients {
  double? calories;
  double? protein;
  double? fat;
  double? carbohydrates;

  Nutrients({this.calories, this.protein, this.fat, this.carbohydrates});

  factory Nutrients.fromJson(Map<String, dynamic> json) {
    return Nutrients(
      calories: json['calories']?.toDouble(),
      protein: json['protein']?.toDouble(),
      fat: json['fat']?.toDouble(),
      carbohydrates: json['carbohydrates']?.toDouble(),
    );
  }
}

class MealTimings {
  String? breakfast;
  String? lunch;
  String? dinner;

  MealTimings({this.breakfast, this.lunch, this.dinner});

  factory MealTimings.fromJson(Map<String, dynamic> json) {
    return MealTimings(
      breakfast: json['breakfast'],
      lunch: json['lunch'],
      dinner: json['dinner'],
    );
  }
}

class NutritionalSummary {
  double? calories;
  double? protein;
  double? fat;
  double? carbohydrates;

  NutritionalSummary({
    this.calories,
    this.protein,
    this.fat,
    this.carbohydrates,
  });

  factory NutritionalSummary.fromJson(Map<String, dynamic> json) {
    return NutritionalSummary(
      calories: json['calories']?.toDouble(),
      protein: json['protein']?.toDouble(),
      fat: json['fat']?.toDouble(),
      carbohydrates: json['carbohydrates']?.toDouble(),
    );
  }
}

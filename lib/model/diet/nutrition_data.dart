class NutritionData {
  int? userId;
  int? age;
  String? gender;
  double? height;
  double? weight;
  String? activityLevel;
  List<String>? healthConditions;
  double? sleepHours;
  String? breakfastTime;
  String? lunchTime;
  String? dinnerTime;
  int? targetCalories;
  String? dietaryPreference;
  List<String>? foodAllergies;
  double? waterIntake;
  String? medicalNotes;

  NutritionData({
    this.userId,
    this.age,
    this.gender,
    this.height,
    this.weight,
    this.activityLevel,
    this.healthConditions,
    this.sleepHours,
    this.breakfastTime,
    this.lunchTime,
    this.dinnerTime,
    this.targetCalories,
    this.dietaryPreference,
    this.foodAllergies,
    this.waterIntake,
    this.medicalNotes,
  });

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId?.toString(),
      'age': age?.toString(),
      'gender': gender,
      'height': height?.toString(),
      'weight': weight?.toString(),
      'activity_level': activityLevel,
      'health_conditions': healthConditions,
      'sleep_hours': sleepHours?.toString(),
      'breakfast_time': breakfastTime,
      'lunch_time': lunchTime,
      'dinner_time': dinnerTime,
      'target_calories': targetCalories?.toString(),
      'dietary_preference': dietaryPreference,
      'food_allergies': foodAllergies,
      'water_intake': waterIntake?.toString(),
      'medical_notes': medicalNotes,
    };
  }

  factory NutritionData.fromJson(Map<String, dynamic> json) {
    return NutritionData(
      userId: json['user_id'],
      age: json['age'],
      gender: json['gender'],
      height: json['height']?.toDouble(),
      weight: json['weight']?.toDouble(),
      activityLevel: json['activity_level'],
      healthConditions: json['health_conditions'] != null
          ? List<String>.from(json['health_conditions'])
          : null,
      sleepHours: json['sleep_hours']?.toDouble(),
      breakfastTime: json['breakfast_time'],
      lunchTime: json['lunch_time'],
      dinnerTime: json['dinner_time'],
      targetCalories: json['target_calories'],
      dietaryPreference: json['dietary_preference'],
      foodAllergies: json['food_allergies'] != null
          ? List<String>.from(json['food_allergies'])
          : null,
      waterIntake: json['water_intake']?.toDouble(),
      medicalNotes: json['medical_notes'],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/top_bar_area.dart';
import 'package:patient_flutter/model/diet/diet_plan.dart';
import 'package:patient_flutter/screen/diet_guide/diet_plan_controller.dart';
import 'package:patient_flutter/utils/color_res.dart';
import 'package:patient_flutter/utils/my_text_style.dart';

class DietPlanScreen extends StatelessWidget {
  final DietPlanResponse dietPlanResponse;

  const DietPlanScreen({super.key, required this.dietPlanResponse});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DietPlanController(dietPlanResponse));
    return Scaffold(
      backgroundColor: ColorRes.white,
      body: GetBuilder<DietPlanController>(
        builder: (_) {
          return Column(
            children: [
              TopBarArea(title: 'Your Diet Plan'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Success Header
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              ColorRes.havelockBlue,
                              ColorRes.havelockBlue.withValues(alpha: 0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle,
                                color: ColorRes.white, size: 40),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Diet Plan Generated!',
                                    style: MyTextStyle.montserratBold(
                                      size: 18,
                                      color: ColorRes.white,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Personalized for your health goals',
                                    style: MyTextStyle.montserratRegular(
                                      size: 13,
                                      color: ColorRes.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),

                      // Nutritional Summary
                      _buildSectionTitle('Daily Nutritional Summary'),
                      const SizedBox(height: 15),
                      _buildNutritionalCard(controller),
                      const SizedBox(height: 25),

                      // Meal Plan
                      _buildSectionTitle('Today\'s Meal Plan'),
                      const SizedBox(height: 15),
                      ...controller.meals.map((meal) => _buildMealCard(meal)),
                      const SizedBox(height: 25),

                      // Foods to Avoid
                      if (controller.foodsToAvoid.isNotEmpty) ...[
                        _buildSectionTitle('Foods to Avoid'),
                        const SizedBox(height: 15),
                        _buildFoodsToAvoidCard(controller.foodsToAvoid),
                        const SizedBox(height: 25),
                      ],

                      // Meal Timings
                      _buildSectionTitle('Recommended Meal Times'),
                      const SizedBox(height: 15),
                      _buildMealTimingsCard(controller),
                      const SizedBox(height: 25),

                      // AI Tips
                      _buildSectionTitle('AI Health Tips'),
                      const SizedBox(height: 15),
                      _buildAITipsCard(controller.aiTips),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: MyTextStyle.montserratBold(
        size: 18,
        color: ColorRes.charcoalGrey,
      ),
    );
  }

  Widget _buildNutritionalCard(DietPlanController controller) {
    final summary = controller.nutritionalSummary;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorRes.havelockBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: ColorRes.havelockBlue.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNutrientItem('Calories', '${summary?.calories?.toInt() ?? 0}',
              'kcal', Icons.local_fire_department),
          _buildNutrientItem('Protein', '${summary?.protein?.toInt() ?? 0}',
              'g', Icons.fitness_center),
          _buildNutrientItem('Carbs', '${summary?.carbohydrates?.toInt() ?? 0}',
              'g', Icons.rice_bowl),
          _buildNutrientItem(
              'Fat', '${summary?.fat?.toInt() ?? 0}', 'g', Icons.opacity),
        ],
      ),
    );
  }

  Widget _buildNutrientItem(
      String label, String value, String unit, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: ColorRes.havelockBlue, size: 30),
        const SizedBox(height: 8),
        Text(
          value,
          style: MyTextStyle.montserratBold(
            size: 20,
            color: ColorRes.havelockBlue,
          ),
        ),
        Text(
          unit,
          style: MyTextStyle.montserratRegular(
            size: 12,
            color: ColorRes.grey,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: MyTextStyle.montserratSemiBold(
            size: 13,
            color: ColorRes.charcoalGrey,
          ),
        ),
      ],
    );
  }

  Widget _buildMealCard(Meal meal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: ColorRes.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorRes.lightGrey),
        boxShadow: [
          BoxShadow(
            color: ColorRes.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: meal.image != null
                ? Image.network(
                    meal.image!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _buildPlaceholderImage(),
                  )
                : _buildPlaceholderImage(),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.title ?? 'Meal',
                  style: MyTextStyle.montserratBold(
                    size: 15,
                    color: ColorRes.charcoalGrey,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: ColorRes.grey),
                    const SizedBox(width: 5),
                    Text(
                      '${meal.readyInMinutes ?? 0} min',
                      style: MyTextStyle.montserratRegular(
                        size: 13,
                        color: ColorRes.grey,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Icon(Icons.restaurant, size: 16, color: ColorRes.grey),
                    const SizedBox(width: 5),
                    Text(
                      '${meal.servings ?? 1} serving',
                      style: MyTextStyle.montserratRegular(
                        size: 13,
                        color: ColorRes.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: ColorRes.havelockBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.restaurant_menu,
        color: ColorRes.havelockBlue,
        size: 40,
      ),
    );
  }

  Widget _buildFoodsToAvoidCard(List<String> foods) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorRes.lightRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorRes.lightRed.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber,
                  color: ColorRes.lightRed, size: 24),
              const SizedBox(width: 10),
              Text(
                'Avoid These Foods',
                style: MyTextStyle.montserratBold(
                  size: 15,
                  color: ColorRes.lightRed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: foods.map((food) => _buildFoodChip(food)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodChip(String food) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: ColorRes.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorRes.lightRed.withValues(alpha: 0.5)),
      ),
      child: Text(
        food,
        style: MyTextStyle.montserratSemiBold(
          size: 12,
          color: ColorRes.lightRed,
        ),
      ),
    );
  }

  Widget _buildMealTimingsCard(DietPlanController controller) {
    final timings = controller.mealTimings;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ColorRes.mediumGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorRes.mediumGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          _buildTimingRow(
              'Breakfast', timings?.breakfast ?? '08:00', Icons.wb_sunny),
          const Divider(height: 30),
          _buildTimingRow('Lunch', timings?.lunch ?? '13:00', Icons.wb_cloudy),
          const Divider(height: 30),
          _buildTimingRow(
              'Dinner', timings?.dinner ?? '19:00', Icons.nights_stay),
        ],
      ),
    );
  }

  Widget _buildTimingRow(String meal, String time, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: ColorRes.mediumGreen, size: 30),
        const SizedBox(width: 15),
        Expanded(
          child: Text(
            meal,
            style: MyTextStyle.montserratSemiBold(
              size: 15,
              color: ColorRes.charcoalGrey,
            ),
          ),
        ),
        Text(
          time,
          style: MyTextStyle.montserratBold(
            size: 16,
            color: ColorRes.mediumGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildAITipsCard(String? tips) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorRes.havelockBlue.withValues(alpha: 0.1),
            ColorRes.havelockBlue.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ColorRes.havelockBlue.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.lightbulb,
                  color: ColorRes.havelockBlue, size: 24),
              const SizedBox(width: 10),
              Text(
                'Personalized Tips',
                style: MyTextStyle.montserratBold(
                  size: 16,
                  color: ColorRes.havelockBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            tips ?? 'No tips available',
            style: MyTextStyle.montserratRegular(
              size: 14,
              color: ColorRes.charcoalGrey,
            ),
          ),
        ],
      ),
    );
  }
}

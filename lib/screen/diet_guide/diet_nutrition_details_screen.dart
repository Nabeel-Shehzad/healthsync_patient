import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/text_button_custom.dart';
import 'package:patient_flutter/common/top_bar_area.dart';
import 'package:patient_flutter/model/diet/nutrition_data.dart';
import 'package:patient_flutter/screen/diet_guide/diet_nutrition_details_controller.dart';
import 'package:patient_flutter/utils/color_res.dart';
import 'package:patient_flutter/utils/my_text_style.dart';

class DietNutritionDetailsScreen extends StatelessWidget {
  final NutritionData nutritionData;

  const DietNutritionDetailsScreen({super.key, required this.nutritionData});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DietNutritionDetailsController(nutritionData));
    return Scaffold(
      backgroundColor: ColorRes.white,
      body: GetBuilder<DietNutritionDetailsController>(
        builder: (_) {
          return Column(
            children: [
              TopBarArea(title: 'Nutrition & Lifestyle'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Text(
                        'Your daily routine',
                        style: MyTextStyle.montserratBold(
                          size: 22,
                          color: ColorRes.havelockBlue,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Help us understand your eating habits and lifestyle',
                        style: MyTextStyle.montserratRegular(
                          size: 14,
                          color: ColorRes.grey,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Sleep Hours
                      _buildLabel('Sleep Hours (per night)'),
                      _buildTextField(
                        controller: controller.sleepHoursController,
                        hintText: 'e.g., 7.5',
                        keyboardType:
                            TextInputType.numberWithOptions(decimal: true),
                      ),
                      const SizedBox(height: 20),

                      // Meal Timings
                      _buildLabel('Meal Timings'),
                      const SizedBox(height: 10),
                      _buildTimeField(
                        label: 'Breakfast Time',
                        time: controller.breakfastTime,
                        onTap: () =>
                            controller.selectTime(context, 'breakfast'),
                      ),
                      const SizedBox(height: 10),
                      _buildTimeField(
                        label: 'Lunch Time',
                        time: controller.lunchTime,
                        onTap: () => controller.selectTime(context, 'lunch'),
                      ),
                      const SizedBox(height: 10),
                      _buildTimeField(
                        label: 'Dinner Time',
                        time: controller.dinnerTime,
                        onTap: () => controller.selectTime(context, 'dinner'),
                      ),
                      const SizedBox(height: 20),

                      // Target Calories (Optional)
                      _buildLabel(
                          'Target Calories (Optional - Auto-calculated)'),
                      _buildTextField(
                        controller: controller.targetCaloriesController,
                        hintText: 'Leave blank for auto-calculation',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 20),

                      // Dietary Preference
                      _buildLabel('Dietary Preference'),
                      _buildDropdown(
                        value: controller.selectedDietaryPreference,
                        items: controller.dietaryPreferences,
                        onChanged: controller.onDietaryPreferenceChanged,
                        hint: 'Select dietary preference',
                      ),
                      const SizedBox(height: 20),

                      // Food Allergies
                      _buildLabel('Food Allergies (Optional)'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: controller.allergyOptions
                            .map(
                              (allergy) => _buildChip(
                                label: allergy,
                                isSelected: controller.selectedAllergies
                                    .contains(allergy),
                                onTap: () => controller.toggleAllergy(allergy),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 20),

                      // Water Intake
                      _buildLabel('Daily Water Intake (Liters)'),
                      _buildTextField(
                        controller: controller.waterIntakeController,
                        hintText: 'e.g., 2.5',
                        keyboardType:
                            TextInputType.numberWithOptions(decimal: true),
                      ),
                      const SizedBox(height: 20),

                      // Medical Notes
                      _buildLabel('Additional Medical Notes (Optional)'),
                      Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: ColorRes.silverChalice.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          controller: controller.medicalNotesController,
                          maxLines: 5,
                          decoration: InputDecoration(
                            hintText: 'Any additional information...',
                            hintStyle: MyTextStyle.montserratRegular(
                              size: 14,
                              color: ColorRes.silverChalice,
                            ),
                            isDense: true,
                            contentPadding: const EdgeInsets.all(15),
                            border: InputBorder.none,
                          ),
                          style: MyTextStyle.montserratRegular(
                            size: 14,
                            color: ColorRes.charcoalGrey,
                          ),
                          onTapOutside: (event) =>
                              FocusManager.instance.primaryFocus?.unfocus(),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Generate Plan Button
                      controller.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : TextButtonCustom(
                              onPressed: controller.onGeneratePlanPressed,
                              title: 'Generate Diet Plan',
                              titleColor: ColorRes.white,
                              backgroundColor: ColorRes.havelockBlue,
                            ),
                      const SizedBox(height: 20),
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

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: MyTextStyle.montserratSemiBold(
          size: 15,
          color: ColorRes.charcoalGrey,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: ColorRes.silverChalice.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: MyTextStyle.montserratRegular(
            size: 14,
            color: ColorRes.silverChalice,
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 15),
          border: InputBorder.none,
        ),
        style: MyTextStyle.montserratBold(
          size: 15,
          color: ColorRes.charcoalGrey,
        ),
        cursorColor: ColorRes.havelockBlue,
        onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required Function(String?) onChanged,
    required String hint,
  }) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: ColorRes.silverChalice.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(
            hint,
            style: MyTextStyle.montserratRegular(
              size: 14,
              color: ColorRes.silverChalice,
            ),
          ),
          isExpanded: true,
          icon: const Icon(Icons.arrow_drop_down, color: ColorRes.charcoalGrey),
          style: MyTextStyle.montserratBold(
            size: 15,
            color: ColorRes.charcoalGrey,
          ),
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildTimeField({
    required String label,
    required TimeOfDay? time,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: ColorRes.silverChalice.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: MyTextStyle.montserratSemiBold(
                size: 14,
                color: ColorRes.charcoalGrey,
              ),
            ),
            const Spacer(),
            Text(
              time != null ? time.format(Get.context!) : 'Select time',
              style: MyTextStyle.montserratBold(
                size: 15,
                color: time != null
                    ? ColorRes.havelockBlue
                    : ColorRes.silverChalice,
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.access_time,
              color: ColorRes.charcoalGrey,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorRes.havelockBlue
              : ColorRes.silverChalice.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? ColorRes.havelockBlue : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: MyTextStyle.montserratSemiBold(
            size: 13,
            color: isSelected ? ColorRes.white : ColorRes.charcoalGrey,
          ),
        ),
      ),
    );
  }
}

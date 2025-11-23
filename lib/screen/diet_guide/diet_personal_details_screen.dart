import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/text_button_custom.dart';
import 'package:patient_flutter/common/top_bar_area.dart';
import 'package:patient_flutter/screen/diet_guide/diet_personal_details_controller.dart';
import 'package:patient_flutter/utils/color_res.dart';
import 'package:patient_flutter/utils/font_res.dart';
import 'package:patient_flutter/utils/my_text_style.dart';

class DietPersonalDetailsScreen extends StatelessWidget {
  const DietPersonalDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DietPersonalDetailsController());
    return Scaffold(
      backgroundColor: ColorRes.white,
      body: GetBuilder<DietPersonalDetailsController>(
        builder: (_) {
          return Column(
            children: [
              TopBarArea(title: 'Personal Details'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Text(
                        'Tell us about yourself',
                        style: MyTextStyle.montserratBold(
                          size: 22,
                          color: ColorRes.havelockBlue,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Help us create the perfect diet plan for you',
                        style: MyTextStyle.montserratRegular(
                          size: 14,
                          color: ColorRes.grey,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Age Field
                      _buildLabel('Age'),
                      _buildTextField(
                        controller: controller.ageController,
                        hintText: 'Enter your age',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 20),

                      // Gender Dropdown
                      _buildLabel('Gender'),
                      _buildDropdown(
                        value: controller.selectedGender,
                        items: controller.genderOptions,
                        onChanged: controller.onGenderChanged,
                        hint: 'Select gender',
                      ),
                      const SizedBox(height: 20),

                      // Height & Weight Row
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Height (cm)'),
                                _buildTextField(
                                  controller: controller.heightController,
                                  hintText: '170',
                                  keyboardType: TextInputType.number,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Weight (kg)'),
                                _buildTextField(
                                  controller: controller.weightController,
                                  hintText: '70',
                                  keyboardType: TextInputType.number,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Activity Level
                      _buildLabel('Activity Level'),
                      _buildDropdown(
                        value: controller.selectedActivityLevel,
                        items: controller.activityLevels,
                        onChanged: controller.onActivityLevelChanged,
                        hint: 'Select activity level',
                      ),
                      const SizedBox(height: 20),

                      // Health Conditions
                      _buildLabel('Health Conditions (Optional)'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: controller.healthConditionOptions
                            .map(
                              (condition) => _buildChip(
                                label: condition,
                                isSelected: controller.selectedHealthConditions
                                    .contains(condition),
                                onTap: () =>
                                    controller.toggleHealthCondition(condition),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 40),

                      // Next Button
                      TextButtonCustom(
                        onPressed: controller.onNextPressed,
                        title: 'Next',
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

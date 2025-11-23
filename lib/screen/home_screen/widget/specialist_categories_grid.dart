import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:patient_flutter/common/category_card.dart';
import 'package:patient_flutter/generated/l10n.dart';
import 'package:patient_flutter/model/home/home.dart';
import 'package:patient_flutter/screen/home_screen/home_screen.dart';
import 'package:patient_flutter/screen/specialists_screen/specialists_screen.dart';
import 'package:patient_flutter/utils/asset_res.dart';
import 'package:patient_flutter/utils/color_res.dart';
import 'package:patient_flutter/utils/my_text_style.dart';

class SpecialistCategoriesGrid extends StatelessWidget {
  final List<Categories> specialistCategories;
  final Function(Categories category) onCategoryTap;
  final int maxVisibleItems;

  const SpecialistCategoriesGrid({
    super.key,
    required this.specialistCategories,
    required this.onCategoryTap,
    this.maxVisibleItems = 6,
  });

  @override
  Widget build(BuildContext context) {
    final itemCount = specialistCategories.length > maxVisibleItems
        ? maxVisibleItems
        : specialistCategories.length;

    return specialistCategories.isEmpty
        ? SizedBox()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              HomeScreenCatHeading(title: S.current.findBySpecialities),
              GridView.builder(
                itemCount: itemCount,
                shrinkWrap: true,
                primary: false,
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisExtent: 50, crossAxisSpacing: 7, mainAxisSpacing: 7),
                itemBuilder: (context, index) {
                  // Handle the last item
                  if (index == maxVisibleItems - 1 &&
                      specialistCategories.length > maxVisibleItems) {
                    return GestureDetector(
                      onTap: () {
                        Get.to(() => SpecialistsScreen(screenType: 1));
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: ColorRes.havelockBlue.withValues(alpha: 0.1)),
                        alignment: Alignment.center,
                        child: Row(
                          children: [
                            Image.asset(
                              AssetRes.icMoreRound,
                              width: 33,
                              height: 33,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              S.of(context).moreHere,
                              style: MyTextStyle.montserratMedium(
                                  size: 15, color: ColorRes.havelockBlue),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // Regular category cards
                  final category = specialistCategories[index];
                  return CategoryCard(
                    onTap: () => onCategoryTap(category),
                    categories: category,
                  );
                },
              ),
            ],
          );
  }
}

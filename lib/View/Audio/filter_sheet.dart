import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/custom_Button.dart';
import 'package:e_learning/core/common/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

// ─── CONTROLLER ───────────────────────────────────────────────
class FilterController extends GetxController {
  RxString selectedGender = 'Female'.obs;
  RxString selectedAge = ''.obs;
  RxString selectedStyle = 'Confident'.obs;
  RxString selectedLanguage = ''.obs;

  void resetFilter() {
    selectedGender.value = 'Female';
    selectedAge.value = '';
    selectedStyle.value = 'Confident';
    selectedLanguage.value = '';
  }

  void applyFilter() {
    Get.back();
    // Handle your filter logic here
    print('Gender: ${selectedGender.value}');
    print('Age: ${selectedAge.value}');
    print('Style: ${selectedStyle.value}');
    print('Language: ${selectedLanguage.value}');
  }
}

// ─── BOTTOM SHEET FUNCTION ─────────────────────────────────────
void showFilterBottomSheet() {
  final FilterController controller = Get.put(FilterController());

  showModalBottomSheet(
    context: Get.context!,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => FilterBottomSheet(controller: controller),
  );
}

// ─── BOTTOM SHEET WIDGET ───────────────────────────────────────
class FilterBottomSheet extends StatelessWidget {
  final FilterController controller;

  const FilterBottomSheet({super.key, required this.controller});

  static const Color _orange = AppColors.primaryColor;
  static const Color _white = Colors.white;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: GlassContainer(
        color: const Color.fromARGB(179, 81, 78, 78),
        borderRadius: 24,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildSection(
                options: ['Male', 'Female'],
                selected: controller.selectedGender,
                onTap: (v) => controller.selectedGender.value = v,
              ),
              const SizedBox(height: 20),
              _buildSection(
                title: 'Age',
                options: [
                  'Child',
                  'Teenager',
                  'Young boy',
                  'Adult',
                  'Mature Adult',
                  'Aged',
                  'Old age',
                ],
                selected: controller.selectedAge,
                onTap: (v) => controller.selectedAge.value = v,
              ),
              const SizedBox(height: 20),
              _buildSection(
                title: 'Style',
                options: [
                  'natural',
                  'Friendly',
                  'soft',
                  'Gentle',
                  'Formal',
                  'Funny',
                  'Confident',
                  'Romantic',
                ],
                selected: controller.selectedStyle,
                onTap: (v) => controller.selectedStyle.value = v,
              ),
              const SizedBox(height: 20),
              _buildSection(
                title: 'Language',
                options: [
                  'English',
                  'Chinese',
                  'Hindi',
                  'Spanish',
                  'French',
                  'Arabic',
                ],
                selected: controller.selectedLanguage,
                onTap: (v) => controller.selectedLanguage.value = v,
              ),
              const SizedBox(height: 28),
              _buildButtons(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Header ──
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Gender',
          style: TextStyle(
            color: _white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        GestureDetector(
          onTap: () => Get.back(),
          child: SvgPicture.asset(AppImages.circle_cross),
        ),
      ],
    );
  }

  // ── Section Builder ──
  Widget _buildSection({
    String? title,
    required List<String> options,
    required RxString selected,
    required Function(String) onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title == null
            ? SizedBox()
            : Text(
                title,
                style: const TextStyle(
                  color: _white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
        const SizedBox(height: 12),
        Obx(
          () => Wrap(
            spacing: 10,
            runSpacing: 10,
            children: options.map((option) {
              final bool isSelected = selected.value == option;
              return GestureDetector(
                onTap: () => onTap(option),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(AppImages.glassefect),
                      fit: BoxFit.cover,
                    ),
                    color: isSelected ? _orange : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    // border: Border.all(
                    //   color: isSelected ? _orange : Colors.white,
                    //   width: 0.5,
                    // ),
                  ),
                  child: Text(
                    option,
                    style: TextStyle(
                      color: isSelected ? _white : Colors.white,
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ── Buttons ──
  Widget _buildButtons() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: MainCustomButton(
            title: 'Reset Filter',
            borderCol: _white,
            backColour: Colors.transparent,
            onTap: () => controller.resetFilter(),
          ),
        ),
        3.w.width,
        Expanded(
          flex: 3,
          child: MainCustomButton(
            title: 'Apply',
            onTap: () => controller.applyFilter(),
          ),
        ),
      ],
    );
  }
}

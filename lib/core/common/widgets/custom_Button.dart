import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/widgets/custom_loading_indicator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'custamContainer.dart';

class MainCustomButton extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final Color? col;
  final Color? borderCol;
  final Color? textColor;
  final Color? backColour;
  final bool? loading;
  final double? width;
  final double? height;

  const MainCustomButton({
    super.key,
    required this.title,
    required this.onTap,
    this.col,
    this.textColor = AppColors.white,
    this.loading = false,
    this.backColour = AppColors.primaryColor,
    this.borderCol = AppColors.primaryColor,
    this.width,
    this.height = 6,
  });
  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      height: height!.h,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: loading == true ? () {} : onTap,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: AppColors.lightGray,
          backgroundColor: backColour,

          minimumSize: Size(double.infinity, 7.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35),
            side: BorderSide(color: borderCol!),
          ),
        ),
        child: loading == true
            ? CustomLoadingIndicator()
            : CustomTextWidget(
                title: title,
                color: textColor!,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
      ),
    );
  }
}

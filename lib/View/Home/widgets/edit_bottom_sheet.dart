import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class VideoOptionsBottomSheet {
  static void show({
    required BuildContext context,
    required VoidCallback onEdit,
    required VoidCallback onExport,
    required VoidCallback onRename,
    required VoidCallback onDelete,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      builder: (BuildContext context) {
        return GlassContainer(
          // decoration: BoxDecoration(
          //   gradient: LinearGradient(
          //     begin: Alignment.topLeft,
          //     end: Alignment.bottomRight,
          //     colors: [
          //       Colors.white,
          //       Colors.pink.withOpacity(0.1),
          //       Colors.orange.withOpacity(0.1),
          //     ],
          //   ),
          //   borderRadius: BorderRadius.only(
          //     topLeft: Radius.circular(25),
          //     topRight: Radius.circular(25),
          //   ),
          // ),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 2.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Edit Option
                _buildBottomSheetItem(
                  context: context,
                  icon: AppImages.edits,
                  iconColor: Colors.orange,
                  title: 'Edit',
                  onTap: () {
                    Navigator.pop(context);
                    onEdit();
                  },
                ),

                Divider(height: 1, color: Colors.grey.withOpacity(0.3)),

                // Export Option
                _buildBottomSheetItem(
                  context: context,
                  icon: AppImages.export,
                  iconColor: Colors.orange,
                  title: 'Export',
                  onTap: () {
                    Navigator.pop(context);
                    onExport();
                  },
                ),

                Divider(height: 1, color: Colors.grey.withOpacity(0.3)),

                // Rename Option
                _buildBottomSheetItem(
                  context: context,
                  icon: AppImages.rename,
                  iconColor: Colors.orange,
                  title: 'Rename',
                  onTap: () {
                    Navigator.pop(context);
                    onRename();
                  },
                ),

                Divider(height: 1, color: Colors.grey.withOpacity(0.3)),

                // Delete Option
                _buildBottomSheetItem(
                  context: context,
                  icon: AppImages.delete,
                  iconColor: Colors.red,
                  title: 'Delete',
                  onTap: () {
                    Navigator.pop(context);
                    onDelete();
                  },
                ),

                // Bottom padding for safe area
                SizedBox(height: MediaQuery.of(context).padding.bottom),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget _buildBottomSheetItem({
    required BuildContext context,
    required String icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
        child: Row(
          children: [
            SvgPicture.asset(icon),
            SizedBox(width: 4.w),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

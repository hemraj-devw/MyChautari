import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import 'listing_ui.dart';

/// Cream brand band with the MyChautari logo for login/register.
class AuthBrandHeader extends StatelessWidget {
  final bool showBack;
  const AuthBrandHeader({super.key, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      color: Get.isDarkMode ? AppColors.darkCardColor : AppColors.cream,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: showBack && Navigator.of(context).canPop()
                    ? IconButton(
                        constraints:
                            const BoxConstraints(minWidth: 48, minHeight: 48),
                        onPressed: () => Get.back(),
                        icon: Icon(Icons.arrow_back,
                            color: Get.isDarkMode
                                ? AppColors.whiteColor
                                : AppColors.indigo),
                      )
                    : const SizedBox(height: 48),
              ),
              Image.asset(Get.isDarkMode ? logoLightAsset : logoAsset,
                  height: 44.h),
              SizedBox(height: 10.h),
              Text(
                tr('Rooms, jobs & more for Nepalis in Australia',
                    'Rooms, jobs & more for Nepalis in Australia'),
                textAlign: TextAlign.center,
                style: t.bodySmall?.copyWith(
                    color: Get.isDarkMode
                        ? AppColors.black20
                        : AppColors.black70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

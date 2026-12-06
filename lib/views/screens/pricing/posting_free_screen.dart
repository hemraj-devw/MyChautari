import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../config/app_colors.dart';
import '../../../config/dimensions.dart';
import '../../../controllers/manage_listing_controller.dart';
import '../../../routes/routes_name.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/app_button.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/spacing.dart';

/// Shown instead of pricing / packages / payment screens while
/// AppConstants.paymentsEnabled is false (e.g. opened from a deep link or an
/// old back stack).
class PostingFreeScreen extends StatelessWidget {
  const PostingFreeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return Scaffold(
      appBar: CustomAppBar(
          title: storedLanguage['Posting is free'] ?? 'Posting is free'),
      body: Center(
        child: Padding(
          padding: Dimensions.kDefaultPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.volunteer_activism_outlined,
                  size: 64.h, color: AppColors.mainColor),
              VSpace(20.h),
              Text(
                storedLanguage['Posting on MyChautari is free'] ??
                    'Posting on MyChautari is free',
                textAlign: TextAlign.center,
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              VSpace(10.h),
              Text(
                storedLanguage['No packages or payments needed. Just post your ad.'] ??
                    'No packages or payments needed. Just post your ad.',
                textAlign: TextAlign.center,
                style: t.bodyMedium,
              ),
              VSpace(28.h),
              AppButton(
                text: storedLanguage['Post an ad'] ?? 'Post an ad',
                onTap: () {
                  Get.offAllNamed(RoutesName.mainDrawerScreen);
                  ManageListingController.to.startPostAd();
                },
              ),
              VSpace(12.h),
              TextButton(
                onPressed: () => Get.offAllNamed(RoutesName.mainDrawerScreen),
                child: Text(storedLanguage['Go to Home'] ?? 'Go to Home',
                    style: t.bodyMedium),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

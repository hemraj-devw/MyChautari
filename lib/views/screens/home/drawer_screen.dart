import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_zoom_drawer/flutter_zoom_drawer.dart';
import 'package:get/get.dart';
import 'package:listplace/views/widgets/text_theme_extension.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/app_controller.dart';
import '../../../controllers/manage_listing_controller.dart';
import '../../../controllers/profile_controller.dart';
import '../../../routes/page_index.dart';
import '../../../themes/themes.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/legal_links.dart';
import '../../widgets/listing_ui.dart' show tr;
import '../../widgets/spacing.dart';

final drawerController = ZoomDrawerController();

class MainDrawerScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppController>(builder: (appCtrl) {
      return ZoomDrawer(
        controller: drawerController,
        mainScreen: BottomNavBar(),
        menuScreen: DrawerScreen(),
        angle: 0,
        slideWidth: 300.w,
        showShadow: true,
        mainScreenTapClose: true,
        androidCloseOnBackTap: true,
        drawerShadowsBackgroundColor: appCtrl.isDarkMode() == true
            ? AppColors.darkCardColor
            : Color(0xffffffff),
        menuBackgroundColor:
            appCtrl.isDarkMode() == true ? AppColors.darkBgColor : Color(0xffFDFFF5),
      );
    });
  }
}

class DrawerScreen extends StatelessWidget {
  const DrawerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<ProfileController>(builder: (profileCtrl) {
      return GetBuilder<AppController>(builder: (appCtrl) {
        return Scaffold(
          backgroundColor: appCtrl.isDarkMode() == true
              ? AppColors.darkBgColor
              : Color(0xffFDFFF5),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 100.h),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.only(left: 15.w),
                      margin: EdgeInsets.only(right: 20.w),
                      decoration: BoxDecoration(
                        color: Get.isDarkMode
                            ? AppColors.darkCardColor
                            : AppColors.mainColor,
                        borderRadius: BorderRadius.horizontal(
                            right: Radius.circular(32.r)),
                      ),
                      child: ListTile(
                        visualDensity: VisualDensity(
                          vertical: -3.2.h,
                        ),
                        onTap: () {},
                        leading: Image.asset(
                          "$rootImageDir/home.png",
                          height: 19.h,
                          width: 19.h,
                          fit: BoxFit.cover,
                          color: AppColors.whiteColor,
                        ),
                        title: Text(storedLanguage['Home'] ?? "Home",
                            style: context.t.displayMedium?.copyWith(
                                fontSize: 18.sp,
                                color: AppColors.whiteColor)),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 15.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (AppConstants.paymentsEnabled) ...[
                            buildDrawerTile(context,
                                imgSize: 18.h,
                                imgPath: "my_packages",
                                title: storedLanguage['My Packages'] ??
                                    "My Packages", onTap: () {
                              Get.toNamed(RoutesName.myPackageScreen);
                            }),
                            buildDrawerTile(context,
                                imgSize: 22.h,
                                imgPath: "transaction_history",
                                title: storedLanguage['Transaction'] ??
                                    "Transaction", onTap: () {
                              Get.toNamed(RoutesName.transactionScreen);
                            }),
                          ] else
                            buildDrawerTile(context,
                                imgPath: "my_listings",
                                icon: Icons.add_circle_outline,
                                imgSize: 22.h,
                                title: storedLanguage['Post an ad'] ??
                                    "Post an ad", onTap: () {
                              drawerController.close?.call();
                              ManageListingController.to.startPostAd();
                            }),
                          Container(
                            margin: EdgeInsets.only(top: 10.h, bottom: 10.h),
                            height: 1.h,
                            width: 190.w,
                            color: appCtrl.isDarkMode() == true
                                ? AppColors.darkCardColorDeep
                                : AppColors.sliderInActiveColor,
                          ),
                          // MyChautari: Analytics, Claim Business and Product Inquiry are
                          // directory features; views and messages now show on each ad.
                          buildDrawerTile(context,
                              imgSize: 19.h,
                              imgPath: "my_listings",
                              title: storedLanguage['My ads'] ?? "My ads",
                              onTap: () async {
                            Get.toNamed(RoutesName.myAdsScreen);
                          }),
                          buildDrawerTile(context,
                              imgSize: 19.h,
                              imgPath: "product_inquiry",
                              icon: Icons.mail_outline,
                              title: storedLanguage['Messages'] ?? "Messages",
                              onTap: () async {
                            Get.toNamed(RoutesName.adMessagesScreen);
                          }),
                          Container(
                            margin: EdgeInsets.only(top: 10.h, bottom: 10.h),
                            height: 1.h,
                            width: 190.w,
                            color: appCtrl.isDarkMode() == true
                                ? AppColors.darkCardColorDeep
                                : AppColors.sliderInActiveColor,
                          ),
                          if (AppConstants.paymentsEnabled)
                            buildDrawerTile(context,
                                imgSize: 22.h,
                                imgPath: "plan",
                                title: storedLanguage['Pricing Plan'] ??
                                    "Pricing Plan", onTap: () {
                              Get.toNamed(RoutesName.pricingScreen);
                            }),
                          buildDrawerTile(context,
                              imgSize: 18.h,
                              imgPath: "support_ticket",
                              title: storedLanguage['Support Ticket'] ??
                                  "Support Ticket", onTap: () {
                            Get.toNamed(RoutesName.supportTicketListScreen);
                          }),
                          buildDrawerTile(context,
                              imgPath: "support_ticket",
                              icon: Icons.help_outline,
                              imgSize: 20.h,
                              title: tr('Help & Support', 'Help & Support'),
                              onTap: LegalLinks.openSupport),
                          buildDrawerTile(context,
                              imgPath: "support_ticket",
                              icon: Icons.privacy_tip_outlined,
                              imgSize: 20.h,
                              title: tr('Privacy Policy', 'Privacy Policy'),
                              onTap: LegalLinks.openPrivacyPolicy),
                          buildDrawerTile(context,
                              imgPath: "support_ticket",
                              icon: Icons.description_outlined,
                              imgSize: 20.h,
                              title: tr('Terms of Use', 'Terms of Use'),
                              onTap: LegalLinks.openTerms),
                          VSpace(50.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      });
    });
  }

  Widget buildDrawerTile(BuildContext context,
      {required String imgPath,
      required String title,
      void Function()? onTap,
      double? imgSize,
      IconData? icon}) {
    return ListTile(
      onTap: onTap,
      leading: icon != null
          ? Icon(icon,
              size: imgSize ?? 17.h, color: AppThemes.getIconBlackColor())
          : SvgPicture.asset("$rootSvgDir/$imgPath.svg",
              height: imgSize ?? 17.h,
              width: imgSize ?? 17.h,
              fit: BoxFit.cover,
              colorFilter: ColorFilter.mode(
                  AppThemes.getIconBlackColor(), BlendMode.srcIn)),
      title: Text(title,
          style: context.t.displayMedium?.copyWith(fontSize: 18.sp)),
    );
  }
}

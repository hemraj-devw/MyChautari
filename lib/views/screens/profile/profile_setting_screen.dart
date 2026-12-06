import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:listplace/config/dimensions.dart';
import 'package:listplace/controllers/app_controller.dart';
import 'package:listplace/routes/routes_name.dart';
import 'package:listplace/themes/themes.dart';
import 'package:listplace/utils/services/localstorage/hive.dart';
import 'package:listplace/views/widgets/spacing.dart';
import 'package:photo_view/photo_view.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/auth_controller.dart';
import '../../../controllers/profile_controller.dart';
import '../../../controllers/verification_controller.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/legal_links.dart';
import '../../widgets/listing_ui.dart' show tr;

class ProfileSettingScreen extends StatelessWidget {
  final bool? isIdentityVerification;
  const ProfileSettingScreen({super.key, this.isIdentityVerification = false});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    return GetBuilder<AppController>(builder: (appCtrl) {
      var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
      return GetBuilder<ProfileController>(builder: (profileCtrl) {
        return Scaffold(
          body: Column(
            children: [
              Container(
                height: 249.h,
                width: double.infinity,
                decoration: BoxDecoration(
                    image: DecorationImage(
                  image: AssetImage(
                    "$rootImageDir/login_img.png",
                  ),
                  fit: BoxFit.cover,
                )),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      bottom: -53.h,
                      left: 0,
                      right: 0,
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () {
                              if (profileCtrl.userPhoto != '') {
                                Get.to(() => Scaffold(
                                      appBar: const CustomAppBar(
                                          title: "PhotoView"),
                                      body: PhotoView(
                                          imageProvider:
                                              CachedNetworkImageProvider(
                                                  profileCtrl.userPhoto)),
                                    ));
                              }
                            },
                            child: Container(
                              width: 116.h,
                              height: 116.h,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.mainColor,
                                    width: 1,
                                  )),
                              child: ClipOval(
                                child: profileCtrl.userPhoto == '' ||
                                        profileCtrl.userPhoto
                                            .contains("default")
                                    ? Image.asset(
                                        "$rootImageDir/profile_pic.webp",
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            image: DecorationImage(
                                              image: CachedNetworkImageProvider(
                                                profileCtrl.userPhoto,
                                              ),
                                              fit: BoxFit.cover,
                                            )),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              VSpace(60.h),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: Dimensions.kDefaultPadding,
                    child: Column(
                      children: [
                        VSpace(10.h),
                        Align(
                          alignment: Alignment.center,
                          child: Text(
                            "${profileCtrl.firstNameEditingController.text} ${profileCtrl.lastNameEditingController.text}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.bodyMedium?.copyWith(
                                fontSize: 20.sp, fontWeight: FontWeight.w500),
                          ),
                        ),
                        VSpace(25.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Column(
                                children: [
                                  Text(
                                    profileCtrl.totalFollowing,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.bodyLarge?.copyWith(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  VSpace(5.h),
                                  Text(
                                    storedLanguage['Following'] ?? 'Following',
                                    style: t.displayMedium?.copyWith(
                                        color: AppThemes.getParagraphColor()),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 55.h,
                              width: 1,
                              color: Get.isDarkMode
                                  ? AppColors.darkCardColorDeep
                                  : AppColors.black10,
                            ),
                            Flexible(
                              child: Column(
                                children: [
                                  Text(
                                    profileCtrl.totalFollowers,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.bodyLarge?.copyWith(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  VSpace(5.h),
                                  Text(
                                    storedLanguage['Followers'] ?? 'Followers',
                                    maxLines: 1,
                                    style: t.displayMedium?.copyWith(
                                        color: AppThemes.getParagraphColor()),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              height: 55.h,
                              width: 1,
                              color: Get.isDarkMode
                                  ? AppColors.darkCardColorDeep
                                  : AppColors.black10,
                            ),
                            Flexible(
                              child: Column(
                                children: [
                                  Text(
                                    profileCtrl.totalFollowing,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: t.bodyLarge?.copyWith(
                                        fontSize: 20.sp,
                                        fontWeight: FontWeight.w500),
                                  ),
                                  VSpace(5.h),
                                  Text(
                                    storedLanguage['Following'] ?? 'Following',
                                    style: t.displayMedium?.copyWith(
                                        color: AppThemes.getParagraphColor()),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        VSpace(25.h),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      height: 36.h,
                                      width: 36.h,
                                      padding: EdgeInsets.all(10.h),
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(18.r),
                                        color: Get.isDarkMode
                                            ? AppColors.darkCardColor
                                            : AppColors.fillColor,
                                      ),
                                      child: Image.asset(
                                        "$rootImageDir/moon.png",
                                        color: AppThemes.getIconBlackColor(),
                                      ),
                                    ),
                                    HSpace(10.w),
                                    Text(
                                      Get.isDarkMode
                                          ? storedLanguage['Light Mode'] ??
                                              "Light Mode"
                                          : storedLanguage['Dark Mode'] ??
                                              "Dark Mode",
                                      style: t.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.w400),
                                    ),
                                  ],
                                ),
                                Transform.scale(
                                    scale: .8,
                                    child: Switch(
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      thumbColor: WidgetStatePropertyAll(
                                          AppThemes.getGreyColor()),
                                      trackColor: WidgetStatePropertyAll(
                                          !Get.isDarkMode
                                              ? Colors.grey.shade300
                                              : AppColors.mainColor),
                                      value:
                                          HiveHelp.read(Keys.isDark) ?? false,
                                      onChanged: appCtrl.onChanged,
                                    )),
                              ],
                            ),
                            VSpace(32.h),
                            Text(
                              storedLanguage['Profile Settings'] ??
                                  "Profile Settings",
                              style: t.bodyLarge
                                  ?.copyWith(fontWeight: FontWeight.w400),
                            ),
                            VSpace(20.h),
                            if (isIdentityVerification == true)
                              buildWidget2(t, storedLanguage),
                            if (isIdentityVerification == false)
                              buildWidget(t, storedLanguage),
                            VSpace(20.h),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      });
    });
  }

  ListView buildWidget(TextTheme t, storedLanguage) {
    // Each entry: title, image asset (or icon), action. Log Out stays last.
    final items = <_SettingsItem>[
      _SettingsItem(
          title: storedLanguage['Edit Profile'] ?? "Edit Profile",
          image: "edit.png",
          onTap: (_) => Get.toNamed(RoutesName.editProfileScreen)),
      _SettingsItem(
          title: storedLanguage['Change Password'] ?? "Change Password",
          image: "lock_main.png",
          onTap: (_) => Get.toNamed(RoutesName.changePasswordScreen)),
      _SettingsItem(
          title: storedLanguage['2FA Security'] ?? "2FA Security",
          image: "2fa.png",
          onTap: (_) {
            Get.find<VerificationController>().getTwoFa();
            Get.toNamed(RoutesName.twoFaVerificationScreen);
          }),
      _SettingsItem(
          title: storedLanguage['KYC information'] ?? "KYC information",
          image: "verification.png",
          onTap: (_) {
            Get.find<VerificationController>().getVerificationList();
            Get.toNamed(RoutesName.verificationListScreen);
          }),
      _SettingsItem(
          title: storedLanguage['Notification Settings'] ??
              "Notification Settings",
          image: "notification.png",
          onTap: (_) => Get.toNamed(RoutesName.notificationPermissionScreen)),
      _SettingsItem(
          title: tr('Blocked users', 'Blocked users'),
          icon: Icons.block,
          onTap: (_) => Get.toNamed(RoutesName.blockedUsersScreen)),
      _SettingsItem(
          title: tr('Privacy Policy', 'Privacy Policy'),
          icon: Icons.privacy_tip_outlined,
          onTap: (_) => LegalLinks.openPrivacyPolicy()),
      _SettingsItem(
          title: tr('Terms of Use', 'Terms of Use'),
          icon: Icons.description_outlined,
          onTap: (_) => LegalLinks.openTerms()),
      _SettingsItem(
          title: tr('Help & Support', 'Help & Support'),
          icon: Icons.help_outline,
          onTap: (_) => LegalLinks.openSupport()),
      _SettingsItem(
          title: storedLanguage['Delete'] ?? "Delete Account",
          image: "delete_account.png",
          onTap: (_) => Get.toNamed(RoutesName.deleteAccountScreen)),
      _SettingsItem(
          title: storedLanguage['Log Out'] ?? "Log Out",
          image: "log_out.png",
          isLast: true,
          onTap: (context) => buildLogoutDialog(context, t, storedLanguage)),
    ];
    return ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          return ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: () => item.onTap(context),
            leading: Container(
              height: 36.h,
              width: 36.h,
              padding: EdgeInsets.all(item.icon != null ? 8.h : 10.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18.r),
                color: Get.isDarkMode
                    ? AppColors.darkCardColor
                    : AppColors.fillColor,
              ),
              child: item.icon != null
                  ? Icon(item.icon,
                      size: 18.h, color: AppThemes.getIconBlackColor())
                  : Image.asset(
                      "$rootImageDir/${item.image}",
                      color: AppThemes.getIconBlackColor(),
                    ),
            ),
            title: Text(item.title, style: t.displayMedium),
            trailing: item.isLast
                ? const SizedBox.shrink()
                : Container(
                    height: 32.h,
                    width: 32.h,
                    padding: EdgeInsets.all(10.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6.r),
                      color: Get.isDarkMode
                          ? AppColors.darkCardColor
                          : AppColors.fillColor,
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 13.h,
                      color: AppThemes.getGreyColor(),
                    ),
                  ),
          );
        });
  }

  ListView buildWidget2(TextTheme t, storedLanguage) {
    return ListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        padding: EdgeInsets.zero,
        itemBuilder: (context, i) {
          return ListTile(
            contentPadding: EdgeInsets.zero,
            onTap: () {
              if (i == 0) {
                Get.toNamed(RoutesName.changePasswordScreen);
              } else if (i == 1) {
                Get.find<VerificationController>().getVerificationList();
                Get.toNamed(RoutesName.verificationListScreen);
              } else if (i == 2) {
                Get.toNamed(RoutesName.deleteAccountScreen);
              } else {
                buildLogoutDialog(context, t, storedLanguage);
              }
            },
            leading: Container(
              height: 36.h,
              width: 36.h,
              padding: EdgeInsets.all(10.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18.r),
                color: AppColors.mainColor.withValues(alpha: .1),
              ),
              child: i == 0
                  ? Image.asset(
                      "$rootImageDir/lock_main.png",
                      color: AppColors.mainColor,
                    )
                  : i == 1
                      ? Image.asset(
                          "$rootImageDir/verification.png",
                          color: AppColors.mainColor,
                        )
                      : i == 2
                          ? Image.asset(
                              "$rootImageDir/delete_account.png",
                              color: AppColors.mainColor,
                            )
                          : Image.asset(
                              "$rootImageDir/log_out.png",
                              color: AppColors.mainColor,
                            ),
            ),
            title: Text(
                i == 0
                    ? storedLanguage['Change Password'] ?? "Change Password"
                    : i == 1
                        ? storedLanguage['KYC information'] ?? "KYC information"
                        : i == 2
                            ? storedLanguage['Delete'] ?? "Delete Account"
                            : storedLanguage['Log Out'] ?? "Log Out",
                style: t.displayMedium),
            trailing: i == 3
                ? const SizedBox.shrink()
                : Container(
                    height: 36.h,
                    width: 36.h,
                    padding: EdgeInsets.all(10.h),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6.r),
                      color: Get.isDarkMode
                          ? AppColors.darkCardColor
                          : AppColors.mainColor.withValues(alpha: .1),
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios,
                      size: 16.h,
                      color: AppThemes.getGreyColor(),
                    ),
                  ),
          );
        });
  }

  Future<dynamic> buildLogoutDialog(
      BuildContext context, TextTheme t, storedLanguage) {
    return showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return CupertinoAlertDialog(
          title: Text(
            storedLanguage['Log out'] ?? "Log out",
            style: t.bodyLarge?.copyWith(fontSize: 20.sp),
          ),
          content: Text(
            storedLanguage['Do you want to Log Out?'] ??
                "Do you want to Log Out?",
            style: t.bodyMedium,
          ),
          actions: [
            MaterialButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  storedLanguage['No'] ?? "No",
                  style: t.bodyLarge,
                )),
            MaterialButton(
                onPressed: () async {
                  Navigator.of(context).pop();
                  await Get.find<AuthController>().logout();
                },
                child: Text(
                  storedLanguage['Yes'] ?? "Yes",
                  style: t.bodyLarge,
                )),
          ],
        );
      },
    );
  }
}

class _SettingsItem {
  final String title;
  final String? image;
  final IconData? icon;
  final bool isLast;
  final void Function(BuildContext context) onTap;
  const _SettingsItem(
      {required this.title,
      required this.onTap,
      this.image,
      this.icon,
      this.isLast = false});
}

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:listplace/controllers/bottomNav_controller.dart';
import 'package:listplace/utils/services/localstorage/hive.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/app_controller.dart';
import '../../../controllers/dashboard_controller.dart';
import '../../../controllers/manage_listing_controller.dart';
import '../../../controllers/profile_controller.dart';
import '../../../notification_service/notification_controller.dart';
import '../../../routes/routes_name.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../../utils/services/pop_app.dart';
import '../../widgets/listing_ui.dart' show tr;

class BottomNavBar extends StatefulWidget {
  const BottomNavBar({super.key});

  @override
  State<BottomNavBar> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  final Connectivity _connectivity = Connectivity();
  Future getData() async {
    if (HiveHelp.read(Keys.token) != null) {
      DashboardController.to.getDashboard();
      await Get.put(ProfileController()).getProfile();
      await Get.put(ProfileController()).getLanguageList();
    }
    ManageListingController.to.getListingCategories();
  }

  @override
  void initState() {
    _connectivity.onConnectivityChanged
        .listen(Get.find<AppController>().updateConnectionStatus);
    if (HiveHelp.read(Keys.token) != null) {
      Get.put(PushNotificationController()).getPushNotificationConfig();
    }
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      getData();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppController>(builder: (appCtrl) {
      return GetBuilder<BottomNavController>(builder: (controller) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            return PopApp.onWillPop();
          },
          child: Scaffold(
            body: controller.currentScreen,
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: EdgeInsets.only(left: 24.w, right: 24.w, bottom: 10.h),
                child: Ink(
                  height: 52.h,
                  padding: EdgeInsets.all(4.r),
                  decoration: BoxDecoration(
                    color: appCtrl.isDarkMode() == true
                        ? AppColors.darkCardColor
                        : AppColors.fillColor,
                    borderRadius: BorderRadius.circular(60.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      // MyChautari: icons match each tab; browsing tabs are open to guests (Apple 5.1.1).
                      _NavItem(
                          index: 0,
                          label: tr('Saved ads', 'Saved ads'),
                          icon: Icons.favorite_border_rounded,
                          activeIcon: Icons.favorite_rounded,
                          requiresLogin: true,
                          controller: controller,
                          isDark: appCtrl.isDarkMode() == true),
                      _NavItem(
                          index: 1,
                          label: tr('All ads', 'All ads'),
                          icon: Icons.grid_view_outlined,
                          activeIcon: Icons.grid_view_rounded,
                          controller: controller,
                          isDark: appCtrl.isDarkMode() == true),
                      _NavItem(
                          index: 2,
                          label: tr('Home', 'Home'),
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                          isHome: true,
                          controller: controller,
                          isDark: appCtrl.isDarkMode() == true),
                      _NavItem(
                          index: 3,
                          label: tr('Businesses', 'Businesses'),
                          icon: Icons.storefront_outlined,
                          activeIcon: Icons.storefront_rounded,
                          controller: controller,
                          isDark: appCtrl.isDarkMode() == true),
                      _NavItem(
                          index: 4,
                          label: tr('Profile', 'Profile'),
                          icon: Icons.person_outline_rounded,
                          activeIcon: Icons.person_rounded,
                          requiresLogin: true,
                          controller: controller,
                          isDark: appCtrl.isDarkMode() == true),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      });
    });
  }
}


/// One bottom-bar button: Material icon, screen-reader label, long-press tooltip.
class _NavItem extends StatelessWidget {
  final int index;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool requiresLogin;
  final bool isHome;
  final bool isDark;
  final BottomNavController controller;
  const _NavItem({
    required this.index,
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.controller,
    required this.isDark,
    this.requiresLogin = false,
    this.isHome = false,
  });

  void _onTap() {
    if (requiresLogin && HiveHelp.read(Keys.token) == null) {
      Get.toNamed(RoutesName.loginScreen);
      Helpers.showSnackBar(
          title: 'Alert!',
          bgColor: Colors.yellow.shade800,
          msg: 'Log in to continue exploring and access more features.');
      return;
    }
    controller.changeScreen(index);
  }

  @override
  Widget build(BuildContext context) {
    final selected = controller.selectedIndex == index;
    final color = isHome
        ? AppColors.blackColor
        : isDark
            ? AppColors.black10
            : selected
                ? AppColors.mainColor
                : AppColors.paragraphColor;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: _onTap,
          child: Container(
            width: 45.h,
            height: 45.h,
            decoration: isHome
                ? const BoxDecoration(
                    color: AppColors.whiteColor, shape: BoxShape.circle)
                : null,
            child: Icon(selected ? activeIcon : icon,
                size: selected ? 26.h : 24.h, color: color),
          ),
        ),
      ),
    );
  }
}

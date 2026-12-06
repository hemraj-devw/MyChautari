import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:listplace/config/dimensions.dart';
import 'package:listplace/controllers/app_controller.dart';
import 'package:listplace/controllers/dashboard_controller.dart';
import 'package:listplace/controllers/manage_listing_controller.dart';
import 'package:listplace/routes/routes_name.dart';
import 'package:listplace/utils/app_constants.dart';
import 'package:listplace/views/screens/listing/frontend_listings/listing_categories_screen.dart';
import 'package:listplace/views/widgets/custom_textfield.dart';
import 'package:listplace/views/widgets/spacing.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/frontend_listing_controller.dart';
import '../../../controllers/profile_controller.dart';
import '../../../controllers/wishlist_controller.dart';
import '../../../notification_service/notification_controller.dart';
import '../../../themes/themes.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';
import '../../widgets/listing_filter_sheet.dart';
import '../../widgets/listing_ui.dart';
import '../../widgets/shimmer_card.dart';
import '../auth/login_screen.dart';
import '../listing/frontend_listings/all_listing_screen.dart';
import 'drawer_screen.dart';

class HomeScreen extends StatefulWidget {
  HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    TextTheme t = Theme.of(context).textTheme;
    return GetBuilder<AppController>(builder: (appCtrl) {
      return GetBuilder<DashboardController>(builder: (dashboardCtrl) {
        return GetBuilder<ProfileController>(builder: (profileCtrl) {
          return GetBuilder<FrontendListingController>(builder: (listingCtrl) {
            return GetBuilder<WishlistController>(builder: (wishlistCtrl) {
              return GetBuilder<ManageListingController>(
                  builder: (manageListingCtrl) {
                return Scaffold(
                  appBar: buildAppBar(storedLanguage),
                  body: RefreshIndicator(
                    color: AppColors.mainColor,
                    onRefresh: () async {
                      if (HiveHelp.read(Keys.token) != null) {
                        ProfileController.to.getProfile();
                        dashboardCtrl.getDashboard();
                      }
                      manageListingCtrl.getListingCategories();
                      listingCtrl.resetDataAfterSearching();

                      // Profile
                      FrontendListingController.to.selectedCategoryId = "";
                      ManageListingController.to.selectedCountry = null;
                      ManageListingController.to.selectedCountryId = '';
                      ManageListingController.to.selectedCity = null;
                      ManageListingController.to.selectedCityId = '';
                      listingCtrl.selectedType = '';
                      listingCtrl.selectedStateId = '';
                      listingCtrl.getFrontendListngList(
                          page: 1, search: '', country_id: '', city_id: '');
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Padding(
                        padding: Dimensions.kDefaultPadding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            VSpace(12.h),
                            _HeroBand(),
                            VSpace(18.h),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                      height: 48.h,
                                      hintext: storedLanguage['Search Here'] ??
                                          'Search rooms, jobs, items...',
                                      prefixIcon: 'search',
                                      isBorderColor: false,
                                      fillColor: AppThemes.getFillColor(),
                                      controller: FrontendListingController
                                          .to.searchEditingCtrlr,
                                      onChanged: FrontendListingController
                                          .to.onListingSearch),
                                ),
                                HSpace(10.w),
                                Semantics(
                                  button: true,
                                  label: storedLanguage['Filter Now'] ??
                                      'Filter',
                                  child: InkWell(
                                    borderRadius: Dimensions.kBorderRadius,
                                    onTap: () =>
                                        showListingFilterSheet(context),
                                    child: Container(
                                      width: 48.h,
                                      height: 48.h,
                                      decoration: BoxDecoration(
                                        color: AppColors.mainColor,
                                        borderRadius: Dimensions.kBorderRadius,
                                      ),
                                      child: const Icon(Icons.tune,
                                          color: AppColors.whiteColor),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            VSpace(25.h),
                            if (!FrontendListingController.to.isListingSearch)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        storedLanguage['Top Categories'] ??
                                            "Top Categories",
                                        style: t.titleMedium?.copyWith(
                                            fontWeight: FontWeight.w500),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Get.to(() => ListingCategoryScreen(
                                              isFromHomePage: true));
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12.w, vertical: 8.h),
                                          decoration: BoxDecoration(
                                            color: AppThemes.getFillColor(),
                                            borderRadius:
                                                Dimensions.kBorderRadius * 2.3,
                                          ),
                                          child: Text(
                                            storedLanguage['See All'] ??
                                                "See All",
                                            style: t.displayMedium?.copyWith(
                                                color: Get.isDarkMode
                                                    ? AppColors.whiteColor
                                                    : AppColors.greyColor),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  VSpace(20.h),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        ...List.generate(
                                            manageListingCtrl
                                                    .topListingCategoryList
                                                    .isEmpty
                                                ? 4
                                                : manageListingCtrl
                                                    .topListingCategoryList
                                                    .length, (index) {
                                          return manageListingCtrl
                                                  .topListingCategoryList
                                                  .isEmpty
                                              ? Container(
                                                  height: 60.h,
                                                  width: 60.h,
                                                  decoration: BoxDecoration(
                                                    color: AppThemes
                                                        .getFillColor(),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            30.r),
                                                  ),
                                                )
                                              : InkWell(
                                                  onTap: () {
                                                    Get.to(
                                                        () => AllListingScreen(
                                                              isFromListingCategoryPage:
                                                                  true,
                                                              isFromFrontendDemoPage:
                                                                  HiveHelp.read(
                                                                              Keys.token) ==
                                                                          null
                                                                      ? true
                                                                      : false,
                                                            ));
                                                    FrontendListingController.to
                                                        .resetDataAfterSearching();
                                                    FrontendListingController.to
                                                            .selectedCategoryId =
                                                        manageListingCtrl
                                                            .topListingCategoryList[
                                                                index]
                                                            .id
                                                            .toString();
                                                    FrontendListingController.to
                                                            .selectedCategoryName =
                                                        (manageListingCtrl
                                                                    .topListingCategoryList[
                                                                        index]
                                                                    .name ??
                                                                '')
                                                            .toString();

                                                    FrontendListingController.to
                                                        .getFrontendListngList(
                                                            page: 1,
                                                            search: "",
                                                            country_id: "",
                                                            city_id: "",
                                                            categoryId:
                                                                manageListingCtrl
                                                                    .topListingCategoryList[
                                                                        index]
                                                                    .id
                                                                    .toString());
                                                  },
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      CategoryAvatar(
                                                        size: 60.h,
                                                        name: manageListingCtrl
                                                            .topListingCategoryList[
                                                                index]
                                                            .name
                                                            ?.toString(),
                                                        icon: manageListingCtrl
                                                            .topListingCategoryList[
                                                                index]
                                                            .icon
                                                            ?.toString(),
                                                      ),
                                                      VSpace(8.h),
                                                      Container(
                                                        alignment:
                                                            Alignment.center,
                                                        width: 80.w,
                                                        child: Text(
                                                          manageListingCtrl
                                                              .topListingCategoryList[
                                                                  index]
                                                              .name
                                                              .toString(),
                                                          maxLines: 2,
                                                          textAlign:
                                                              TextAlign.center,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: t.bodySmall
                                                              ?.copyWith(
                                                                  height: 1.2,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                        }),
                                      ],
                                    ),
                                  ),
                                  VSpace(32.h),
                                  if (HiveHelp.read(Keys.token) != null)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          storedLanguage['Dashboard'] ??
                                              "Dashboard",
                                          style: t.titleMedium?.copyWith(
                                              fontWeight: FontWeight.w500),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Get.toNamed(
                                                RoutesName.dashboardScreen);
                                          },
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 12.w,
                                                vertical: 8.h),
                                            decoration: BoxDecoration(
                                              color: AppThemes.getFillColor(),
                                              borderRadius:
                                                  Dimensions.kBorderRadius *
                                                      2.3,
                                            ),
                                            child: Text(
                                              storedLanguage['See All'] ??
                                                  "See All",
                                              style: t.displayMedium?.copyWith(
                                                  color: Get.isDarkMode
                                                      ? AppColors.whiteColor
                                                      : AppColors.greyColor),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  if (HiveHelp.read(Keys.token) != null)
                                    VSpace(20.h),
                                  if (HiveHelp.read(Keys.token) != null)
                                    Row(
                                      children: [
                                        dashboardCtrl.isLoading
                                            ? Expanded(child: ShimmerCard())
                                            : buildDashboardWidget(
                                                t,
                                                storedLanguage,
                                                title: storedLanguage[
                                                        'Total Listing'] ??
                                                    "Total Listing",
                                                isIconSmall: true,
                                                value:
                                                    dashboardCtrl.data == null
                                                        ? "0"
                                                        : dashboardCtrl
                                                            .data!.totalListing
                                                            .toString(),
                                                img: 'active_listing',
                                              ),
                                        HSpace(20.w),
                                        dashboardCtrl.isLoading
                                            ? Expanded(child: ShimmerCard())
                                            : buildDashboardWidget(
                                                t, storedLanguage,
                                                title: storedLanguage[
                                                        'Active Listing'] ??
                                                    "Active Listing",
                                                value:
                                                    dashboardCtrl.data == null
                                                        ? "0"
                                                        : dashboardCtrl
                                                            .data!.activeListing
                                                            .toString(),
                                                img: 'listing'),
                                      ],
                                    ),
                                  if (HiveHelp.read(Keys.token) != null)
                                    VSpace(20.h),
                                ],
                              ),
                            if (!AppConstants.paymentsEnabled)
                              PostAdBanner(storedLanguage: storedLanguage),
                            if (!AppConstants.paymentsEnabled) VSpace(20.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  storedLanguage['Latest ads'] ??
                                      "Latest ads",
                                  style: t.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w500),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Get.to(() => AllListingScreen(
                                          isFromHomePage: true,
                                          isFromFrontendDemoPage:
                                              HiveHelp.read(Keys.token) == null
                                                  ? true
                                                  : false,
                                        ));
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12.w, vertical: 8.h),
                                    decoration: BoxDecoration(
                                      color: AppThemes.getFillColor(),
                                      borderRadius:
                                          Dimensions.kBorderRadius * 2.3,
                                    ),
                                    child: Text(
                                      storedLanguage['See All'] ?? "See All",
                                      style: t.displayMedium?.copyWith(
                                          color: Get.isDarkMode
                                              ? AppColors.whiteColor
                                              : AppColors.greyColor),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            VSpace(12.h),
                            listingCtrl.isLoading
                                ? GridView.builder(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                            childAspectRatio: .66,
                                            crossAxisCount: 2,
                                            crossAxisSpacing: 12.w,
                                            mainAxisSpacing: 10.h),
                                    itemCount: 8,
                                    itemBuilder: (context, i) {
                                      return ShimmerCard(
                                        height: 200.h,
                                        width: 200.h,
                                      );
                                    })
                                : listingCtrl.listingList.isEmpty
                                    ? EmptyState(
                                        title: storedLanguage[
                                                'No listings found'] ??
                                            "No listings found",
                                        actionText: storedLanguage['Refresh'] ??
                                            'Refresh',
                                        onAction: () {
                                          listingCtrl.resetDataAfterSearching();
                                          listingCtrl.getFrontendListngList(
                                              page: 1,
                                              search: '',
                                              country_id: '',
                                              city_id: '');
                                        })
                                    : GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                                childAspectRatio: .66,
                                                crossAxisCount: 2,
                                                crossAxisSpacing: 12.w,
                                                mainAxisSpacing: 10.h),
                                        itemCount: listingCtrl
                                                    .isListingSearch ==
                                                true
                                            ? listingCtrl
                                                .searchedListingList.length
                                            : listingCtrl.listingList.length > 4
                                                ? 4
                                                : listingCtrl
                                                    .listingList.length,
                                        itemBuilder: (context, i) {
                                          var clampedIndex = i.clamp(i,
                                              listingCtrl.listingList.length);
                                          var data = listingCtrl
                                                      .isListingSearch ==
                                                  true
                                              ? listingCtrl
                                                  .searchedListingList[i]
                                              : listingCtrl
                                                  .listingList[clampedIndex];

                                          return ListingCard.fromDatum(
                                              data);
                                        }),
                            VSpace(30.h),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              });
            });
          });
        });
      });
    });
  }

  CustomAppBar buildAppBar(storedLanguage) {
    return CustomAppBar(
      toolberHeight: 100.h,
      prefferSized: 100.h,
      isTitleMarginTop: true,
      leading: HiveHelp.read(Keys.token) == null
          ? Padding(
              padding: EdgeInsets.only(
                  left: 12.w, top: Platform.isIOS ? 40.h : 20.h),
              child: Image.asset(leafAsset, height: 34.h),
            )
          : IconButton(
              padding: EdgeInsets.only(top: Platform.isIOS ? 40.h : 20.h),
              onPressed: () {
                drawerController.toggle!();
              },
              icon: Container(
                width: 34.h,
                height: 34.h,
                padding: EdgeInsets.all(7.h),
                decoration: BoxDecoration(
                  color: AppThemes.getFillColor(),
                  borderRadius: Dimensions.kBorderRadius,
                ),
                child: Image.asset(
                  "$rootImageDir/menu.png",
                  height: 40.h,
                  width: 40.h,
                  color: Get.isDarkMode
                      ? AppColors.whiteColor
                      : AppColors.blackColor,
                  fit: BoxFit.fitHeight,
                ),
              )),
      title: 'MyChautari',
      actions: [
        Stack(
          children: [
            HiveHelp.read(Keys.token) == null
                ? Padding(
                    padding:
                        EdgeInsets.only(top: Platform.isIOS ? 40.h : 20.h),
                    child: TextButton(
                      style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: AppColors.crimson),
                      onPressed: () => Get.to(() => LoginScreen()),
                      child: Text(storedLanguage['Sign In'] ?? 'Sign in',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600)),
                    ),
                  )
                : IconButton(
                    padding: EdgeInsets.only(top: Platform.isIOS ? 40.h : 20.h),
                    onPressed: () {
                      Get.put(PushNotificationController()).isNotiSeen();
                    },
                    icon: Container(
                      width: 34.h,
                      height: 34.h,
                      padding: EdgeInsets.all(7.h),
                      decoration: BoxDecoration(
                        color: AppThemes.getFillColor(),
                        borderRadius: Dimensions.kBorderRadius,
                      ),
                      child: Image.asset(
                        "$rootImageDir/notification.png",
                        color: AppThemes.getIconBlackColor(),
                        fit: BoxFit.fitHeight,
                      ),
                    )),
            Obx(() => Positioned(
                top: Platform.isIOS ? 45.h : 25.h,
                right: 17.w,
                child: InkWell(
                  onTap: () {
                    Get.put(PushNotificationController()).isNotiSeen();
                  },
                  child: CircleAvatar(
                    radius:
                        Get.put(PushNotificationController()).isSeen.value ==
                                false
                            ? 5.r
                            : 0,
                    backgroundColor:
                        Get.put(PushNotificationController()).isSeen.value ==
                                false
                            ? AppColors.redColor
                            : Colors.transparent,
                  ),
                ))),
          ],
        ),
        if (HiveHelp.read(Keys.token) != null)
          Padding(
            padding: EdgeInsets.only(top: Platform.isIOS ? 40.h : 20.h),
            child: InkResponse(
              radius: 24,
              onTap: () => Get.toNamed(RoutesName.profileSettingScreen),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: GetBuilder<ProfileController>(builder: (pc) {
                    final name = pc.userName.trim();
                    return CircleAvatar(
                      radius: 17,
                      backgroundColor: AppColors.indigo,
                      backgroundImage: pc.userPhoto.isNotEmpty
                          ? CachedNetworkImageProvider(pc.userPhoto)
                          : null,
                      child: pc.userPhoto.isNotEmpty
                          ? null
                          : Text(name.isEmpty ? 'M' : name[0].toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                    );
                  }),
                ),
              ),
            ),
          ),
        HSpace(12.w),
      ],
    );
  }
}

/// Cream brand band with the pipal leaf and the MyChautari promise.
class _HeroBand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 12.w, 16.h),
      decoration: BoxDecoration(
        color: Get.isDarkMode ? AppColors.darkCardColor : AppColors.cream,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Rooms, jobs & more for Nepalis in Australia',
                      'Rooms, jobs & more for Nepalis in Australia'),
                  style: t.bodyLarge?.copyWith(
                      fontSize: 22.sp,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      color: Get.isDarkMode
                          ? AppColors.whiteColor
                          : AppColors.indigo),
                ),
                VSpace(6.h),
                Text(
                  tr('Free to browse. Free to post.',
                      'Free to browse. Free to post.'),
                  style: t.bodySmall?.copyWith(
                      color: Get.isDarkMode
                          ? AppColors.black20
                          : AppColors.black70),
                ),
              ],
            ),
          ),
          HSpace(8.w),
          Image.asset(leafAsset, height: 72.h),
        ],
      ),
    );
  }
}

Widget buildTransactionLoader(
    {int? itemCount = 8, bool? isReverseColor = false, double? imgSize}) {
  return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      itemBuilder: (context, i) {
        return Container(
          width: double.maxFinite,
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: isReverseColor == true
                ? AppThemes.getFillColor()
                : AppThemes.getDarkCardColor(),
            borderRadius: Dimensions.kBorderRadius,
            border: Border.all(
                color: AppThemes.borderColor(),
                width: Dimensions.appThinBorder),
          ),
          child: Row(
            children: [
              Container(
                width: imgSize ?? 40.h,
                height: imgSize ?? 40.h,
                padding: EdgeInsets.all(10.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  color: Get.isDarkMode
                      ? AppColors.darkBgColor
                      : isReverseColor == true
                          ? AppColors.whiteColor
                          : AppColors.fillColor,
                ),
              ),
              HSpace(10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 10.h,
                      width: double.maxFinite,
                      decoration: BoxDecoration(
                        color: Get.isDarkMode
                            ? AppColors.darkBgColor
                            : isReverseColor == true
                                ? AppColors.whiteColor
                                : AppColors.fillColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    VSpace(5.h),
                    Container(
                      height: 10.h,
                      width: 100.w,
                      decoration: BoxDecoration(
                        color: Get.isDarkMode
                            ? AppColors.darkBgColor
                            : isReverseColor == true
                                ? AppColors.whiteColor
                                : AppColors.fillColor,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      });
}

Expanded buildDashboardWidget(TextTheme t, storedLanguage,
    {required String title,
    required String value,
    required String img,
    bool? isIconSmall = false}) {
  return Expanded(
    child: Container(
      height: 95.h,
      padding: EdgeInsets.only(left: 16.w),
      decoration: BoxDecoration(
        color: Get.isDarkMode ? AppColors.darkCardColor : AppColors.fillColor2,
        borderRadius: Dimensions.kBorderRadius,
      ),
      child: Stack(
        children: <Widget>[
          Align(
              alignment: Alignment.topRight,
              child: Stack(
                children: <Widget>[
                  Image.asset(
                    "$rootImageDir/intersect.png",
                    width: 49.w,
                    height: 51.h,
                    fit: BoxFit.fill,
                    color: Get.isDarkMode
                        ? AppColors.darkCardColorDeep
                        : AppColors.black10,
                  ),
                  Container(
                    margin: EdgeInsets.only(left: 16.w, top: 13.h),
                    child: Image.asset(
                      "$rootImageDir/$img.png",
                      width: isIconSmall == true ? 18.h : 21.5.h,
                      height: isIconSmall == true ? 18.h : 21.5.h,
                      fit: BoxFit.fill,
                      color: AppThemes.getIconBlackColor(),
                    ),
                  ),
                ],
              )),
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "$value",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleLarge?.copyWith(fontSize: 22.sp),
                ),
                VSpace(5.h),
                Text(title, style: t.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// "Post an ad" call to action on the home screen while posting is free.
class PostAdBanner extends StatelessWidget {
  final dynamic storedLanguage;
  const PostAdBanner({super.key, required this.storedLanguage});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return GetBuilder<ManageListingController>(builder: (ctrl) {
      return Material(
        color: AppThemes.getFillColor(),
        borderRadius: Dimensions.kBorderRadius * 2,
        child: InkWell(
          borderRadius: Dimensions.kBorderRadius * 2,
          onTap: ctrl.isStartingPostAd ? null : ctrl.startPostAd,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                Icon(Icons.campaign_outlined,
                    size: 28.h, color: AppColors.mainColor),
                HSpace(12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(storedLanguage['Post an ad'] ?? 'Post an ad',
                          style: t.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      VSpace(2.h),
                      Text(
                          storedLanguage['Posting is free'] ??
                              'Posting is free',
                          style: t.bodySmall),
                    ],
                  ),
                ),
                ctrl.isStartingPostAd
                    ? SizedBox(
                        width: 20.h,
                        height: 20.h,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppColors.mainColor))
                    : Icon(Icons.arrow_forward_ios,
                        size: 16.h, color: AppThemes.getIconBlackColor()),
              ],
            ),
          ),
        ),
      );
    });
  }
}

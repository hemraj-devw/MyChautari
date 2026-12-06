import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:listplace/config/dimensions.dart';
import 'package:listplace/routes/routes_name.dart';
import 'package:listplace/themes/themes.dart';
import 'package:listplace/utils/app_constants.dart';
import 'package:listplace/utils/services/helpers.dart';
import 'package:listplace/views/screens/claim_business/claim_business_inbox.dart';
import 'package:listplace/views/widgets/custom_appbar.dart';
import 'package:listplace/views/widgets/spacing.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import '../../../config/app_colors.dart';
import '../../../config/styles.dart';
import '../../../controllers/business_directory_controller.dart';
import '../../../controllers/claim_business_controller.dart';
import '../../../data/models/business_model.dart';
import '../../../notification_service/notification_controller.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/appDialog.dart';
import '../../widgets/app_button.dart';
import '../../widgets/custom_textfield.dart';
import '../business/add_business_request_screen.dart';
import '../business/business_profile_screen.dart';

/// MyChautari: the Businesses tab (bottom nav). The class keeps its old name
/// so the bottom nav and routes don't change.
/// Tab 0 "Businesses": the directory. Tab 1 "My claims & requests".
class ClaimBusinessScreen extends StatelessWidget {
  final bool? isFromBottomNavPage;
  const ClaimBusinessScreen({super.key, this.isFromBottomNavPage = true});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<ClaimBusinessController>(builder: (claimBusinessCtrl) {
      return Scaffold(
        appBar: buildAppBar(storedLanguage, context, t, claimBusinessCtrl, isFromBottomNavPage),
        body: Padding(
          padding: Dimensions.kDefaultPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              VSpace(20.h),
              Row(
                children: [
                  Expanded(
                      child: _tabButton(
                          t,
                          storedLanguage['Businesses'] ?? "Businesses",
                          claimBusinessCtrl.selectedIndex == 0,
                          () => claimBusinessCtrl.openTab(0))),
                  HSpace(12.w),
                  Expanded(
                      child: _tabButton(
                          t,
                          storedLanguage['My claims & requests'] ??
                              "My claims & requests",
                          claimBusinessCtrl.selectedIndex == 1,
                          () => claimBusinessCtrl.openTab(1))),
                ],
              ),
              VSpace(20.h),
              Expanded(
                child: claimBusinessCtrl.selectedIndex == 0
                    ? _buildBusinessesTab(context, t, storedLanguage)
                    : _buildMyTab(context, t, storedLanguage, claimBusinessCtrl),
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _tabButton(
      TextTheme t, String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Ink(
        child: Column(
          children: [
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.bodyMedium),
            VSpace(5.h),
            Container(
              height: .6.h,
              color: selected
                  ? AppThemes.getIconBlackColor()
                  : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }

  TextStyle? _muted(TextTheme t) => t.bodySmall?.copyWith(
        color: Get.isDarkMode ? AppColors.whiteColor : AppColors.black50,
        fontWeight: FontWeight.w400,
      );

  Widget _pill(TextTheme t, String text, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(text,
          style: t.bodySmall?.copyWith(
              color: color, fontSize: 12.sp, fontWeight: FontWeight.w500)),
    );
  }

  // ---------------------------------------------------------------- Businesses

  Widget _buildBusinessesTab(
      BuildContext context, TextTheme t, dynamic storedLanguage) {
    return GetBuilder<BusinessDirectoryController>(builder: (c) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomTextField(
            hintext: storedLanguage['Search businesses'] ?? "Search businesses",
            controller: c.searchCtrl,
            onFieldSubmitted: (_) {
              Helpers.hideKeyboard();
              c.refreshList();
            },
            suffix: IconButton(
              icon: Icon(Icons.search,
                  color: Get.isDarkMode
                      ? AppColors.whiteColor
                      : AppColors.blackColor),
              onPressed: () {
                Helpers.hideKeyboard();
                c.refreshList();
              },
            ),
          ),
          VSpace(12.h),
          SizedBox(
            height: 34.h,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _typeChip(t, storedLanguage['All'] ?? "All",
                    c.selectedTypeId == null, () => c.selectType(null)),
                ...c.types.map((type) => _typeChip(t, type.name,
                    c.selectedTypeId == type.id, () => c.selectType(type.id))),
              ],
            ),
          ),
          VSpace(16.h),
          if (c.isLoading) Helpers.appLoader(),
          if (!c.isLoading)
            Expanded(
              child: RefreshIndicator(
                color: AppColors.mainColor,
                onRefresh: () async => await c.refreshList(),
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  controller: c.scrollController,
                  itemCount: c.items.isEmpty ? 1 : c.items.length,
                  itemBuilder: (context, i) {
                    if (c.items.isEmpty && c.hasError) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.h),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              storedLanguage['Could not load businesses'] ??
                                  "Could not load businesses",
                              textAlign: TextAlign.center,
                              style: t.bodyMedium,
                            ),
                            VSpace(12.h),
                            TextButton(
                              onPressed: () => c.refreshList(),
                              child: Text(storedLanguage['Retry'] ?? "Retry"),
                            ),
                          ],
                        ),
                      );
                    }
                    if (c.items.isEmpty) {
                      return Helpers.notFound(
                          text: storedLanguage['No businesses yet'] ??
                              "No businesses yet");
                    }
                    return _businessCard(t, storedLanguage, c.items[i]);
                  },
                ),
              ),
            ),
          if (c.isLoadMore)
            Padding(
                padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
                child: Helpers.appLoader()),
        ],
      );
    });
  }

  Widget _typeChip(TextTheme t, String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          decoration: BoxDecoration(
            color: selected ? AppColors.mainColor : AppThemes.getFillColor(),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Text(label,
              style: t.bodySmall?.copyWith(
                  color: selected
                      ? AppColors.whiteColor
                      : AppThemes.getIconBlackColor())),
        ),
      ),
    );
  }

  Widget _businessCard(
      TextTheme t, dynamic storedLanguage, BusinessListItem b) {
    final String subtitle = [b.type?.name, b.suburb]
        .where((e) => e != null && e.trim().isNotEmpty)
        .join(' · ');
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: () => Get.to(() => BusinessProfileScreen(slug: b.slug)),
        child: Ink(
          width: double.maxFinite,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: AppThemes.getFillColor(),
            borderRadius: Dimensions.kBorderRadius,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: Dimensions.kBorderRadius,
                child: Container(
                  height: 64.h,
                  width: 64.h,
                  color: AppColors.greyColor,
                  child: CachedNetworkImage(
                    imageUrl: b.thumbnail ?? "",
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => const Icon(Icons.storefront),
                  ),
                ),
              ),
              HSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.displayMedium),
                    if (subtitle.isNotEmpty) ...[
                      VSpace(3.h),
                      Text(subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _muted(t)),
                    ],
                    if ((b.tagline ?? '').isNotEmpty) ...[
                      VSpace(3.h),
                      Text(b.tagline!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySmall),
                    ],
                    if (b.reviewCount > 0 || b.openNowKnown) ...[
                      VSpace(6.h),
                      Row(
                        children: [
                          if (b.reviewCount > 0) ...[
                            Icon(Icons.star,
                                size: 14.h, color: AppColors.starColor),
                            HSpace(3.w),
                            Text(
                                "${b.averageRating.toStringAsFixed(1)} (${b.reviewCount})",
                                style: _muted(t)),
                            HSpace(10.w),
                          ],
                          if (b.openNowKnown)
                            _pill(
                                t,
                                b.openNow
                                    ? (storedLanguage['Open'] ?? "Open")
                                    : (storedLanguage['Closed'] ?? "Closed"),
                                b.openNow
                                    ? AppColors.greenColor
                                    : AppColors.redColor),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------ My claims & requests

  Widget _buildMyTab(BuildContext context, TextTheme t, dynamic storedLanguage,
      ClaimBusinessController c) {
    if (!c.isLoggedIn) {
      return ListView(children: [
        Helpers.notFound(
            text: storedLanguage['Log in to see your claims and requests'] ??
                "Log in to see your claims and requests"),
      ]);
    }
    if (c.isLoading) {
      return Column(children: [Helpers.appLoader()]);
    }
    final int total = c.myRequests.length + c.claimBusinessList.length;
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            color: AppColors.mainColor,
            onRefresh: () async {
              c.resetDataAfterSearching(isFromOnRefreshIndicator: true);
              await c.reloadCurrentTab();
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              controller: c.scrollController,
              itemCount: total == 0 ? 1 : total,
              itemBuilder: (context, i) {
                if (total == 0) {
                  return Helpers.notFound(
                      text: storedLanguage['No claims or requests yet'] ??
                          "No claims or requests yet");
                }
                if (i < c.myRequests.length) {
                  return _requestCard(t, storedLanguage, c.myRequests[i]);
                }
                return _claimCard(
                    t, c.claimBusinessList[i - c.myRequests.length]);
              },
            ),
          ),
        ),
        if (c.isLoadMore)
          Padding(
              padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
              child: Helpers.appLoader()),
      ],
    );
  }

  Widget _requestCard(TextTheme t, dynamic storedLanguage, BusinessRequest r) {
    final String statusText = r.status == 1
        ? (storedLanguage['Approved'] ?? "Approved")
        : r.status == 2
            ? (storedLanguage['Rejected'] ?? "Rejected")
            : (storedLanguage['Pending'] ?? "Pending");
    final Color statusColor = r.status == 1
        ? AppColors.greenColor
        : r.status == 2
            ? AppColors.redColor
            : AppColors.pendingColor;
    final bool canOpen = r.status == 1 && (r.businessSlug ?? '').isNotEmpty;
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: canOpen
            ? () => Get.to(() => BusinessProfileScreen(slug: r.businessSlug!))
            : null,
        child: Ink(
          width: double.maxFinite,
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 13.h),
          decoration: BoxDecoration(
            color: AppThemes.getFillColor(),
            borderRadius: Dimensions.kBorderRadius,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.storefront,
                      size: 22.h, color: AppThemes.getIconBlackColor()),
                  HSpace(12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.displayMedium),
                        if ((r.suburb ?? '').isNotEmpty)
                          Text(r.suburb!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _muted(t)),
                      ],
                    ),
                  ),
                  HSpace(8.w),
                  _pill(t, statusText, statusColor),
                ],
              ),
              if (r.status == 2 && (r.rejectedReason ?? '').isNotEmpty) ...[
                VSpace(8.h),
                Text(r.rejectedReason!,
                    style: t.bodySmall?.copyWith(color: AppColors.redColor)),
              ],
              if (canOpen) ...[
                VSpace(8.h),
                Text(storedLanguage['Open business'] ?? "Open business",
                    style: t.bodySmall?.copyWith(color: AppColors.mainColor)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Existing claim card (status and Reply), unchanged.
  Widget _claimCard(TextTheme t, dynamic data) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: () {
          // Claims are business-only: open the business profile, never the ad details.
          final slug = data.listing?.slug?.toString() ?? '';
          if (slug.isEmpty) return;
          Get.to(() => BusinessProfileScreen(slug: slug));
        },
        child: Ink(
          height: 125.h,
          width: double.maxFinite,
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 13.h),
          decoration: BoxDecoration(
            color: AppThemes.getFillColor(),
            borderRadius: Dimensions.kBorderRadius,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipOval(
                    child: Container(
                      height: 40.h,
                      width: 40.h,
                      decoration: const BoxDecoration(
                        color: AppColors.greyColor,
                        shape: BoxShape.circle,
                      ),
                      child: CachedNetworkImage(
                        imageUrl: data.listingClaimer == null
                            ? ""
                            : data.listingClaimer!.image.toString(),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  HSpace(12.w),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              data.listingClaimer == null
                                  ? ""
                                  : data.listingClaimer!.firstname.toString() +
                                      " ${data.listingClaimer!.lastname}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.displayMedium),
                          Text(
                              data.listingClaimer == null
                                  ? ""
                                  : data.listingClaimer!.email.toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _muted(t)),
                        ]),
                  ),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                              data.listing == null
                                  ? ""
                                  : data.listing!.title.toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.bodySmall),
                          Text(
                              data.createdAt == null
                                  ? ""
                                  : "${DateFormat("dd MMM yyyy").format(DateTime.parse(data.createdAt.toString()))}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _muted(t)?.copyWith(fontSize: 12.sp)),
                        ]),
                  ),
                ],
              ),
              VSpace(12.h),
              const Divider(color: AppColors.black10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      data.status == 0
                          ? "Pending"
                          : data.status == 1
                              ? "Approved"
                              : "Rejected",
                      style: t.displayMedium?.copyWith(
                        color: data.status == 0
                            ? AppColors.pendingColor
                            : data.status == 1
                                ? AppColors.greenColor
                                : AppColors.redColor,
                      )),
                  if (data.isChatStart == 1)
                    AppButton(
                      buttonWidth: 70.w,
                      buttonHeight: 30.h,
                      text: 'Reply',
                      style:
                          t.bodySmall?.copyWith(color: AppColors.blackColor),
                      onTap: () {
                        if (data.uuid != null) {
                          Get.put(PushNotificationController())
                              .getPushNotificationConfig(
                                  channelType: "claim_business",
                                  uuid: data.uuid.toString());
                          Get.to(() => ClaimBusinessInboxScreen(
                                uuid: data.uuid,
                                claim_id: data.id.toString(),
                                listing_id: data.listingId.toString(),
                              ));
                        } else {
                          Helpers.showSnackBar(msg: "Message ID not found");
                        }
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ App bar

  void _openAddBusiness(ClaimBusinessController c) {
    if (!c.isLoggedIn) {
      Get.toNamed(RoutesName.loginScreen);
      return;
    }
    Get.to(() => const AddBusinessRequestScreen());
  }

  CustomAppBar buildAppBar(storedLanguage, BuildContext context, TextTheme t,
      ClaimBusinessController c, isFromBottomNavPage) {
    return CustomAppBar(
      leading:
          isFromBottomNavPage == true ? SizedBox(width: 1, height: 1) : null,
      title: storedLanguage['Businesses'] ?? "Businesses",
      actions: [
        // The date filter applies to the claims on tab 1 only.
        if (c.selectedIndex == 1 && c.isLoggedIn) ...[
          InkWell(
            onTap: () => _showDateFilter(storedLanguage, context, t, c),
            child: Container(
              width: 34.h,
              height: 34.h,
              padding: EdgeInsets.all(9.h),
              decoration: BoxDecoration(
                color: AppThemes.getFillColor(),
                borderRadius: Dimensions.kBorderRadius,
              ),
              child: Image.asset(
                "$rootImageDir/filter_2.png",
                color: Get.isDarkMode
                    ? AppColors.whiteColor
                    : AppColors.blackColor,
              ),
            ),
          ),
          HSpace(8.w),
        ],
        InkWell(
          borderRadius: Dimensions.kBorderRadius,
          onTap: () => _openAddBusiness(c),
          child: Container(
            height: 34.h,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppThemes.getFillColor(),
              borderRadius: Dimensions.kBorderRadius,
            ),
            child: Text(
                "+ ${storedLanguage['Add my business'] ?? "Add my business"}",
                style: t.bodySmall),
          ),
        ),
        HSpace(20.w),
      ],
    );
  }

  void _showDateFilter(storedLanguage, BuildContext context, TextTheme t,
      ClaimBusinessController c) {
    appDialog(
        context: context,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(storedLanguage['Filter Now'] ?? "Filter Now",
                style: t.bodyMedium),
            InkResponse(
              onTap: () {
                Get.back();
              },
              child: Container(
                padding: EdgeInsets.all(7.h),
                decoration: BoxDecoration(
                  color: AppThemes.getFillColor(),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.close,
                  size: 14.h,
                  color: Get.isDarkMode
                      ? AppColors.whiteColor
                      : AppColors.blackColor,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return Dialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Container(
                        width: Dimensions.screenWidth - 20.w,
                        height: 400.h,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: SfDateRangePicker(
                            headerHeight: 55.h,
                            headerStyle: DateRangePickerHeaderStyle(
                              textStyle: TextStyle(
                                  color: AppColors.whiteColor,
                                  fontFamily: Styles.appFontFamily),
                              backgroundColor: Get.isDarkMode
                                  ? AppColors.darkCardColorDeep
                                  : AppColors.mainColor,
                            ),
                            backgroundColor: AppThemes.getDarkCardColor(),
                            rangeSelectionColor: Get.isDarkMode
                                ? AppColors.mainColor.withValues(alpha: .1)
                                : AppColors.mainColor.withValues(alpha: .2),
                            todayHighlightColor: AppColors.mainColor,
                            selectionColor: AppColors.whiteColor,
                            startRangeSelectionColor: AppColors.mainColor,
                            endRangeSelectionColor: AppColors.mainColor,
                            selectionMode: DateRangePickerSelectionMode.range,
                            selectionTextStyle: TextStyle(
                                color: AppColors.whiteColor,
                                fontFamily: Styles.appFontFamily),
                            rangeTextStyle: TextStyle(
                                color: AppColors.mainColor,
                                fontFamily: Styles.appFontFamily),
                            monthCellStyle: DateRangePickerMonthCellStyle(
                              todayTextStyle: TextStyle(
                                  fontFamily: Styles.appFontFamily,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.mainColor),
                            ),
                            showActionButtons: true,
                            onCancel: () {
                              Navigator.pop(context);
                            },
                            onSelectionChanged:
                                (DateRangePickerSelectionChangedArgs args) {
                              if (args.value is PickerDateRange) {
                                c.fromDateEditingCtrlr.text =
                                    DateFormat('yyyy-MM-dd')
                                        .format(args.value.startDate);
                                c.toDateEditingCtrlr.text =
                                    DateFormat('yyyy-MM-dd').format(
                                        args.value.endDate ??
                                            args.value.startDate);
                                c.textEditingController.text =
                                    c.fromDateEditingCtrlr.text +
                                        " to " +
                                        c.toDateEditingCtrlr.text;
                              }
                            },
                            onSubmit: (Object? value) {
                              if (value is PickerDateRange) {
                                c.fromDateEditingCtrlr.text =
                                    DateFormat('yyyy-MM-dd')
                                        .format(value.startDate!);
                                c.toDateEditingCtrlr.text =
                                    DateFormat('yyyy-MM-dd').format(
                                        value.endDate ?? value.startDate!);
                              }
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              child: IgnorePointer(
                ignoring: true,
                child: CustomTextField(
                  hintext: storedLanguage['Date'] ?? "Date",
                  controller: c.textEditingController,
                ),
              ),
            ),
            VSpace(28.h),
            AppButton(
              text: storedLanguage['Search Now'] ?? "Search Now",
              onTap: () async {
                Get.back();
                await c.applyDateFilter();
              },
            ),
          ],
        ));
  }
}

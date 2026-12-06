import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:listplace/config/dimensions.dart';
import 'package:listplace/controllers/frontend_listing_controller.dart';
import 'package:listplace/controllers/manage_listing_controller.dart';
import 'package:listplace/controllers/wishlist_controller.dart';
import 'package:listplace/themes/themes.dart';
import 'package:listplace/utils/services/helpers.dart';
import 'package:listplace/views/widgets/spacing.dart';
import '../../../../config/app_colors.dart';
import '../../../widgets/custom_appbar.dart';
import '../../../widgets/listing_filter_sheet.dart';
import '../../../widgets/listing_ui.dart';
import '../../../widgets/shimmer_card.dart';

class AllListingScreen extends StatelessWidget {
  final bool? isFromListingCategoryPage;
  final bool? isFromHomePage;
  final bool? isFromFrontendDemoPage;
  const AllListingScreen(
      {super.key,
      this.isFromListingCategoryPage = false,
      this.isFromFrontendDemoPage = false,
      this.isFromHomePage = false});

  void _leave() {
    if (isFromListingCategoryPage == true) {
      final c = FrontendListingController.to;
      c.resetDataAfterSearching();
      c.selectedCategoryId = "";
      c.selectedCategoryName = "";
      c.getFrontendListngList(page: 1, search: '', country_id: '', city_id: '');
    }
    Get.back();
  }

  Future<void> _refresh(FrontendListingController c) async {
    c.searchEditingCtrlr.clear();
    if (isFromListingCategoryPage == false) {
      c.selectedCategoryId = "";
      c.selectedCategoryName = "";
    }
    final m = ManageListingController.to;
    m.selectedCountry = null;
    m.selectedCountryId = null;
    m.selectedState = null;
    m.selectedStateId = null;
    m.selectedCity = null;
    m.selectedCityId = null;
    c.selectedType = "";
    c.selectedStateId = "";
    c.resetDataAfterSearching(isFromOnRefreshIndicator: true);
    await c.getFrontendListngList(
        page: 1,
        search: '',
        country_id: '',
        city_id: '',
        categoryId: c.selectedCategoryId);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final hasBack = isFromListingCategoryPage == true ||
        isFromHomePage == true ||
        isFromFrontendDemoPage == true;
    return GetBuilder<WishlistController>(builder: (_) {
      return GetBuilder<FrontendListingController>(builder: (c) {
        final title = (isFromListingCategoryPage == true &&
                c.selectedCategoryName.isNotEmpty)
            ? tr(c.selectedCategoryName, c.selectedCategoryName)
            : tr('All ads', 'All ads');
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            _leave();
          },
          child: Scaffold(
            appBar: CustomAppBar(
              title: title,
              leading: hasBack ? null : const SizedBox(),
              onBackPressed: _leave,
              toolberHeight: 70.h,
              prefferSized: 70.h,
              actions: [
                Semantics(
                  button: true,
                  label: tr('Filter Now', 'Filter'),
                  child: IconButton(
                    iconSize: 24,
                    constraints:
                        const BoxConstraints(minWidth: 48, minHeight: 48),
                    onPressed: () => showListingFilterSheet(context),
                    icon: Icon(Icons.tune,
                        color: Get.isDarkMode
                            ? AppColors.whiteColor
                            : AppColors.indigo),
                  ),
                ),
                HSpace(8.w),
              ],
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                  child: _toolbar(t, c),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.mainColor,
                    onRefresh: () => _refresh(c),
                    child: SingleChildScrollView(
                      controller: c.scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: Dimensions.kDefaultPadding,
                      child: _content(c),
                    ),
                  ),
                ),
                if (c.isLoadMore == true)
                  Padding(
                      padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
                      child: Helpers.appLoader()),
                VSpace(12.h),
              ],
            ),
          ),
        );
      });
    });
  }

  Widget _content(FrontendListingController c) {
    if (c.isLoading) {
      return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              childAspectRatio: .66,
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h),
          itemCount: 6,
          itemBuilder: (_, __) => ShimmerCard(height: 200.h, width: 200.h));
    }
    if (c.listingList.isEmpty) {
      return EmptyState(
        title: tr('No listings found', 'No ads found'),
        message: tr('Try another suburb or clear the filters.',
            'Try another suburb or clear the filters.'),
        actionText: tr('Clear', 'Clear filters'),
        onAction: () {
          c.clearFilters();
          c.applyFilters();
        },
      );
    }
    if (c.isListSelected) {
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: c.listingList.length,
        separatorBuilder: (_, __) => VSpace(12.h),
        itemBuilder: (_, i) => ListingRowCard(data: c.listingList[i]),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          childAspectRatio: .66,
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h),
      itemCount: c.listingList.length,
      itemBuilder: (_, i) => ListingCard.fromDatum(c.listingList[i]),
    );
  }

  Widget _toolbar(TextTheme t, FrontendListingController c) {
    final activeType = c.selectedType == 'offer'
        ? tr('Offer', 'Offer')
        : c.selectedType == 'wanted'
            ? tr('Wanted', 'Wanted')
            : null;
    final suburb = ManageListingController.to.selectedCity?.toString();
    final chips = [
      if (activeType != null) activeType,
      if (suburb != null && suburb.isNotEmpty) suburb,
    ];
    Widget toggle(bool sel, IconData icon, String label, VoidCallback onTap) {
      return Semantics(
        button: true,
        selected: sel,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.r),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: sel ? AppColors.mainColor : AppThemes.getFillColor(),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon,
                size: 22,
                color: sel
                    ? AppColors.whiteColor
                    : (Get.isDarkMode
                        ? AppColors.whiteColor
                        : AppColors.indigo)),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: chips.isEmpty
              ? Text(tr('Showing all ads', 'Showing all ads'),
                  style: t.bodySmall?.copyWith(color: AppThemes.getGreyColor()))
              : Wrap(
                  spacing: 6.w,
                  children: chips
                      .map((s) => Chip(
                            label: Text(s),
                            visualDensity: VisualDensity.compact,
                            backgroundColor: Get.isDarkMode
                                ? AppColors.darkCardColor
                                : AppColors.cream,
                            side: BorderSide.none,
                          ))
                      .toList(),
                ),
        ),
        toggle(c.isGridSelected, Icons.grid_view_rounded,
            tr('Grid view', 'Grid view'), () {
          c.isListSelected = false;
          c.isGridSelected = true;
          c.update();
        }),
        HSpace(6.w),
        toggle(c.isListSelected, Icons.view_agenda_outlined,
            tr('List view', 'List view'), () {
          c.isListSelected = true;
          c.isGridSelected = false;
          c.update();
        }),
      ],
    );
  }
}

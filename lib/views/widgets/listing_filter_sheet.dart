import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../config/dimensions.dart';
import '../../controllers/frontend_listing_controller.dart';
import '../../controllers/manage_listing_controller.dart';
import '../../themes/themes.dart';
import 'app_button.dart';
import 'app_custom_dropdown.dart';
import 'custom_textfield.dart';
import 'listing_ui.dart';
import 'spacing.dart';

/// Loads Australian states (country list -> "Australia" -> states).
Future<void> ensureAustralianStates() async {
  final m = ManageListingController.to;
  if (m.stateList.isNotEmpty) return;
  if (m.countryList.isEmpty) await m.getCountryList();
  final au = m.countryList.firstWhereOrNull((c) {
    final n = (c.name ?? '').toString().toLowerCase();
    final iso = (c.iso2 ?? '').toString().toUpperCase();
    return n == 'australia' || iso == 'AU';
  });
  if (au != null) {
    m.selectedCountryId = au.id.toString();
    await m.getStateList(countryId: au.id.toString());
  }
}

/// Bottom sheet: keyword, Offer/Wanted, State -> Suburb.
Future<void> showListingFilterSheet(BuildContext context) async {
  ManageListingController.to.isAllCities = true;
  ensureAustralianStates();
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppThemes.getDarkBgColor(),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16.h,
          left: 20.w,
          right: 20.w,
          top: 12.h),
      child: const _FilterBody(),
    ),
  );
}

class _FilterBody extends StatelessWidget {
  const _FilterBody();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return GetBuilder<FrontendListingController>(builder: (fc) {
      return GetBuilder<ManageListingController>(builder: (m) {
        Widget typeChip(String value, String label) {
          final sel = fc.selectedType == value;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: ChoiceChip(
                showCheckmark: false,
                label: SizedBox(
                    width: double.infinity,
                    child: Text(label, textAlign: TextAlign.center)),
                selected: sel,
                labelStyle: TextStyle(
                    color: sel
                        ? AppColors.onCrimson
                        : (Get.isDarkMode
                            ? AppColors.whiteColor
                            : AppColors.blackColor),
                    fontWeight: FontWeight.w500),
                selectedColor: AppColors.crimson,
                backgroundColor: AppThemes.getFillColor(),
                padding: EdgeInsets.symmetric(vertical: 10.h),
                onSelected: (_) {
                  fc.selectedType = value;
                  fc.update();
                },
              ),
            ),
          );
        }

        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                      color: AppColors.black20,
                      borderRadius: BorderRadius.circular(4.r)),
                ),
              ),
              VSpace(12.h),
              Row(
                children: [
                  Expanded(
                      child: Text(tr('Filter Now', 'Filter'),
                          style: t.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w600))),
                  TextButton(
                    onPressed: () => fc.clearFilters(),
                    child: Text(tr('Clear', 'Clear'),
                        style: const TextStyle(color: AppColors.crimson)),
                  ),
                ],
              ),
              VSpace(12.h),
              CustomTextField(
                height: 48.h,
                isBorderColor: false,
                fillColor: AppThemes.getFillColor(),
                controller: fc.searchEditingCtrlr,
                hintext: tr('Search Here', 'Search title'),
                prefixIcon: 'search',
              ),
              VSpace(18.h),
              Text(tr('Post type', 'Post type'), style: t.bodyMedium),
              VSpace(8.h),
              Row(children: [
                typeChip('', tr('All', 'All')),
                typeChip('offer', tr('Offer', 'Offer')),
                typeChip('wanted', tr('Wanted', 'Wanted')),
              ]),
              VSpace(18.h),
              Text(tr('State', 'State'), style: t.bodyMedium),
              VSpace(8.h),
              _box(AppCustomDropDown(
                bgColor: AppThemes.getDarkCardColor(),
                height: 48.h,
                width: double.infinity,
                items: m.stateList.map((e) => e.name.toString()).toList(),
                selectedValue: m.selectedState,
                onChanged: (v) async {
                  await m.onChangedState(v);
                  fc.selectedStateId = m.selectedStateId?.toString() ?? "";
                  fc.update();
                },
                hint: tr('Select State', 'Select state'),
                searchEditingCtrl: m.stateEditingCtrlr,
                searchHintext: tr('Search State', 'Search state'),
                fontSize: 14.sp,
                hintStyle: TextStyle(
                    fontSize: 14.sp, color: AppColors.textFieldHintColor),
              )),
              VSpace(16.h),
              Text(tr('Suburb', 'Suburb'), style: t.bodyMedium),
              VSpace(8.h),
              _box(AppCustomDropDown(
                bgColor: AppThemes.getDarkCardColor(),
                height: 48.h,
                width: double.infinity,
                items: m.cityList.map((e) => e.name.toString()).toList(),
                selectedValue: m.selectedCity,
                onChanged: m.onChangedCity,
                hint: tr('Select Suburb', 'Select suburb'),
                searchHintext: tr('Search Suburb', 'Search suburb'),
                searchEditingCtrl: m.cityEditingCtrlr,
                fontSize: 14.sp,
                hintStyle: TextStyle(
                    fontSize: 14.sp, color: AppColors.textFieldHintColor),
              )),
              VSpace(24.h),
              AppButton(
                buttonHeight: 48,
                text: tr('Search Now', 'Show results'),
                onTap: () {
                  Navigator.of(context).pop();
                  fc.applyFilters();
                },
              ),
              VSpace(8.h),
            ],
          ),
        );
      });
    });
  }

  Widget _box(Widget child) => Container(
        height: 48.h,
        decoration: BoxDecoration(
          color: AppThemes.getFillColor(),
          borderRadius: Dimensions.kBorderRadius,
        ),
        child: child,
      );
}

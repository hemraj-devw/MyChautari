import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:day_night_time_picker/lib/daynight_timepicker.dart';
import 'package:day_night_time_picker/lib/state/time.dart';
import 'package:flutter/material.dart';
import 'classified_fact_fields.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:listplace/views/widgets/app_button.dart';
import 'package:listplace/views/widgets/text_theme_extension.dart';
import '../../../../config/app_colors.dart';
import '../../../../config/dimensions.dart';
import '../../../../controllers/manage_listing_controller.dart';
import '../../../../themes/themes.dart';
import '../../../../utils/app_constants.dart';
import '../../../../utils/services/localstorage/hive.dart';
import '../../../../utils/services/localstorage/keys.dart';
import '../../../widgets/app_custom_dropdown.dart';
import '../../../widgets/custom_textfield.dart';
import '../../../widgets/spacing.dart';

class BasicInfoTab extends StatelessWidget {
  final bool? isFromEditListing;
  const BasicInfoTab({super.key, this.isFromEditListing = false});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};

    return GetBuilder<ManageListingController>(builder: (manageListingCtrl) {
      if (isFromEditListing != true) {
        WidgetsBinding.instance.addPostFrameCallback(
            (_) => manageListingCtrl.preselectAustralia());
      }
      return Scaffold(
        body: RefreshIndicator(
          color: AppColors.mainColor,
          onRefresh: () async {
            await manageListingCtrl.getListingCategories();
            await manageListingCtrl.getCountryList();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
                padding: Dimensions.kDefaultPadding,
                child: Form(
                    key: manageListingCtrl.basicInfoFormKey,
                    child: Column(
                      children: [
                        VSpace(40.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 20.w, vertical: 20.h),
                          decoration: BoxDecoration(
                            borderRadius: Dimensions.kBorderRadius,
                            color: AppThemes.getFillColor(),
                          ),
                          child: Column(
                            children: [
                              Text(storedLanguage['Basic Info'] ?? "Basic Info",
                                  style: t.bodyLarge),
                              VSpace(12.h),
                              CustomTextField(
                                bgColor: AppThemes.getDarkBgColor(),
                                controller: manageListingCtrl.basicInfoTitleEditingCtrlr,
                                hintext: storedLanguage['Title'] ?? "Title",
                                isReverseColor: true,
                                borderColor: manageListingCtrl.titleColor,
                                errorBorder: OutlineInputBorder(
                                    borderSide:
                                        BorderSide(color: AppColors.redColor)),
                                isBorderColor:
                                    manageListingCtrl.titleColor == Colors.transparent
                                        ? false
                                        : true,
                                fillColor: AppThemes.getDarkBgColor(),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "This field cannot be empty";
                                  }
                                  return null;
                                },
                              ),
                              VSpace(20.h),
                              Container(
                                height: 46.h,
                                decoration: BoxDecoration(
                                  color: AppThemes.getDarkBgColor(),
                                  border: Border.all(
                                      color: manageListingCtrl.selectedCategoryList.isEmpty &&
                                              manageListingCtrl.isSubmitBtnTapped
                                          ? AppColors.redColor
                                          : Colors.transparent),
                                  borderRadius: Dimensions.kBorderRadius,
                                ),
                                child: AppCustomDropDown(
                                  bgColor: AppThemes.getDarkCardColor(),
                                  height: 46.h,
                                  width: double.infinity,
                                  items: manageListingCtrl.listingCategoryList
                                      .map((e) => e.name.toString())
                                      .toList(),
                                  selectedValue:
                                      manageListingCtrl.selectedCategoryName,
                                  onChanged:
                                      manageListingCtrl.onChangedSingleCategory,
                                  hint: storedLanguage['Select Category'] ??
                                      'Select category',
                                  searchEditingCtrl:
                                      manageListingCtrl.categoryEditingCtrl,
                                  searchHintext:
                                      storedLanguage['Search Category'] ??
                                          'Search category',
                                  fontSize: 14.sp,
                                  hintStyle: TextStyle(
                                      fontSize: 14.sp,
                                      color: AppColors.textFieldHintColor),
                                ),
                              ),
                              VSpace(20.h),
                              PostTypeSelector(
                                  value: manageListingCtrl.postType,
                                  onChanged: manageListingCtrl.onChangedPostType),
                              ClassifiedFactFields(ctrl: manageListingCtrl),
                              VSpace(20.h),
                              CustomTextField(
                                isBorderColor: false,
                                isReverseColor: true,
                                controller: manageListingCtrl.emailEditingCtrlr,
                                hintext: storedLanguage['Email'] ?? "Email",
                              ),
                              VSpace(20.h),
                              CustomTextField(
                                isBorderColor: false,
                                isReverseColor: true,
                                controller: manageListingCtrl.phoneEditingCtrlr,
                                hintext: storedLanguage['Phone'] ?? "Phone",
                                keyboardType: TextInputType.phone,
                                inputFormatters: <TextInputFormatter>[
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9 +()-]')),
                                ],
                              ),
                              VSpace(20.h),
                              CustomTextField(
                                isReverseColor: true,
                                borderColor: manageListingCtrl.desColor,
                                errorBorder: OutlineInputBorder(
                                    borderSide:
                                        BorderSide(color: AppColors.redColor)),
                                isBorderColor: manageListingCtrl.desColor == Colors.transparent
                                    ? false
                                    : true,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "This field cannot be empty";
                                  }
                                  return null;
                                },
                                height: 132.h,
                                contentPadding: EdgeInsets.only(
                                    left: 10.w,
                                    bottom: 0.h,
                                    top: 10.h,
                                    right: 10.w),
                                alignment: Alignment.topLeft,
                                minLines: 6,
                                maxLines: 10,
                                bgColor: AppThemes.getDarkBgColor(),
                                controller: manageListingCtrl.descriptionEditingCtrlr,
                                hintext: storedLanguage['Describe your ad'] ??
                                    "Describe your ad",
                              ),
                            ],
                          ),
                        ),
                        VSpace(32.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 20.w, vertical: 20.h),
                          decoration: BoxDecoration(
                            borderRadius: Dimensions.kBorderRadius,
                            color: AppThemes.getFillColor(),
                          ),
                          child: Column(
                            children: [
                              Text(storedLanguage['Location'] ?? "Location",
                                  style: t.bodyLarge),
                              VSpace(12.h),
                              Container(
                                height: 46.h,
                                decoration: BoxDecoration(
                                  color: manageListingCtrl.selectedCountry == null &&
                                          manageListingCtrl.isSubmitBtnTapped
                                      ? Colors.transparent
                                      : AppThemes.getDarkBgColor(),
                                  border: Border.all(
                                      color: manageListingCtrl.selectedCountry == null &&
                                              manageListingCtrl.isSubmitBtnTapped
                                          ? AppColors.redColor
                                          : Colors.transparent,
                                      width: manageListingCtrl.selectedCountry == null &&
                                              manageListingCtrl.isSubmitBtnTapped
                                          ? 1.h
                                          : 0),
                                  borderRadius: Dimensions.kBorderRadius,
                                ),
                                child: AppCustomDropDown(
                                  bgColor: AppThemes.getDarkCardColor(),
                                  height: 46.h,
                                  width: double.infinity,
                                  items: manageListingCtrl.countryList
                                      .map((e) => e.name.toString())
                                      .toList(),
                                  selectedValue: manageListingCtrl.selectedCountry,
                                  onChanged: manageListingCtrl.onChangedCountry,
                                  hint: storedLanguage['Select Country'] ??
                                      "Select Country",
                                  searchEditingCtrl: manageListingCtrl.countryEditingCtrlr,
                                  searchHintext:
                                      storedLanguage['Search Country'] ??
                                          "Search Country",
                                  fontSize: 14.sp,
                                  hintStyle: TextStyle(
                                      fontSize: 14.sp,
                                      color: AppColors.textFieldHintColor),
                                ),
                              ),
                              VSpace(20.h),
                              if (manageListingCtrl.selectedCountry != null)
                                Container(
                                  height: 46.h,
                                  decoration: BoxDecoration(
                                    color: manageListingCtrl.selectedState == null &&
                                            manageListingCtrl.isSubmitBtnTapped
                                        ? Colors.transparent
                                        : AppThemes.getDarkBgColor(),
                                    border: Border.all(
                                        color: manageListingCtrl.selectedState == null &&
                                                manageListingCtrl.isSubmitBtnTapped
                                            ? AppColors.redColor
                                            : Colors.transparent,
                                        width: manageListingCtrl.selectedState == null &&
                                                manageListingCtrl.isSubmitBtnTapped
                                            ? 1.h
                                            : 0),
                                    borderRadius: Dimensions.kBorderRadius,
                                  ),
                                  child: AppCustomDropDown(
                                    bgColor: AppThemes.getDarkCardColor(),
                                    height: 46.h,
                                    width: double.infinity,
                                    items: manageListingCtrl.stateList
                                        .map((e) => e.name.toString())
                                        .toList(),
                                    selectedValue: manageListingCtrl.selectedState,
                                    onChanged: manageListingCtrl.onChangedState,
                                    hint: storedLanguage['Select State'] ??
                                        "Select State",
                                    fontSize: 14.sp,
                                    hintStyle: TextStyle(
                                        fontSize: 14.sp,
                                        color: AppColors.textFieldHintColor),
                                    searchEditingCtrl: manageListingCtrl.stateEditingCtrlr,
                                    searchHintext:
                                        storedLanguage['Search State'] ??
                                            "Search State",
                                  ),
                                ),
                              if (manageListingCtrl.selectedState != null) VSpace(20.h),
                              if (manageListingCtrl.selectedState != null)
                                Container(
                                  height: 46.h,
                                  decoration: BoxDecoration(
                                    color: manageListingCtrl.selectedCity == null &&
                                            manageListingCtrl.isSubmitBtnTapped
                                        ? Colors.transparent
                                        : AppThemes.getDarkBgColor(),
                                    border: Border.all(
                                        color: manageListingCtrl.selectedCity == null &&
                                                manageListingCtrl.isSubmitBtnTapped
                                            ? AppColors.redColor
                                            : Colors.transparent,
                                        width: manageListingCtrl.selectedCity == null &&
                                                manageListingCtrl.isSubmitBtnTapped
                                            ? 1.h
                                            : 0),
                                    borderRadius: Dimensions.kBorderRadius,
                                  ),
                                  child: AppCustomDropDown(
                                    bgColor: AppThemes.getDarkCardColor(),
                                    height: 46.h,
                                    width: double.infinity,
                                    items: manageListingCtrl.cityList
                                        .map((e) => e.name.toString())
                                        .toList(),
                                    selectedValue: manageListingCtrl.selectedCity,
                                    onChanged: manageListingCtrl.onChangedCity,
                                    hint: storedLanguage['Select Suburb'] ??
                                        "Select suburb",
                                    searchHintext:
                                        storedLanguage['Search City'] ??
                                            "Search City",
                                    searchEditingCtrl: manageListingCtrl.cityEditingCtrlr,
                                    fontSize: 14.sp,
                                    hintStyle: TextStyle(
                                        fontSize: 14.sp,
                                        color: AppColors.textFieldHintColor),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        VSpace(32.h),
                        AppButton(
                          onTap: manageListingCtrl.isLoading
                              ? null
                              : () async {
                                  await manageListingCtrl.onSubmit(context,
                                      isFromUpdateListing: isFromEditListing);
                                },
                          text: storedLanguage['Submit'] ?? "Submit",
                          isLoading: manageListingCtrl.isLoading,
                        ),
                        VSpace(60.h),
                      ],
                    ))),
          ),
        ),
      );
    });
  }
}

class BusinessHourCard extends StatelessWidget {
  final BusinessHourModel businessHour;
  final VoidCallback onRemove;
  final VoidCallback onAdd;

  const BusinessHourCard({
    required this.businessHour,
    required this.onRemove,
    required this.onAdd,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<ManageListingController>(builder: (manageListingCtrl) {
      return Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppThemes.getDarkBgColor(), width: 5),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.h),
          child: Column(
            children: [
              Container(
                height: 46.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppThemes.getDarkBgColor(),
                  borderRadius: Dimensions.kBorderRadius,
                ),
                child: AppCustomDropDown(
                  bgColor: AppThemes.getDarkCardColor(),
                  height: 46.h,
                  items: manageListingCtrl.weekdays,
                  selectedValue: businessHour.selectedWeek.isEmpty
                      ? null
                      : businessHour.selectedWeek,
                  onChanged: (v) {
                    businessHour.selectedWeek = v ?? "";
                    manageListingCtrl.update();
                  },
                  hint: storedLanguage['Select day'] ?? "Select day",
                  searchHintext: storedLanguage['Search day'] ?? "Search day",
                  fontSize: 14.sp,
                  hintStyle: TextStyle(
                      fontSize: 14.sp, color: AppColors.textFieldHintColor),
                ),
              ),
              VSpace(8.h),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        Navigator.of(context).push(
                          showPicker(
                            context: context,
                            value: manageListingCtrl.startTime,
                            backgroundColor: AppThemes.getDarkBgColor(),
                            cancelStyle: TextStyle(color: AppColors.redColor),
                            okStyle: TextStyle(color: AppColors.crimson),
                            accentColor: AppColors.mainColor,
                            okText: storedLanguage['OK'] ?? 'OK',
                            sunrise: TimeOfDay(hour: 6, minute: 0),
                            sunset: TimeOfDay(hour: 18, minute: 0),
                            duskSpanInMinutes: 120,
                            onChange: (Time v) {
                              businessHour.startTime =
                                  "${v.hourOfPeriod}:${v.minute} ${v.period.name}";
                              manageListingCtrl.update();
                            },
                          ),
                        );
                      },
                      child: Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          color: AppThemes.getDarkBgColor(),
                          borderRadius: Dimensions.kBorderRadius,
                        ),
                        child: Row(
                          mainAxisAlignment: businessHour.startTime.isNotEmpty
                              ? MainAxisAlignment.spaceEvenly
                              : MainAxisAlignment.center,
                          children: [
                            Text(
                                businessHour.startTime.isEmpty
                                    ? storedLanguage['Start Time'] ??
                                        "Start Time"
                                    : businessHour.startTime,
                                style: context.t.displayMedium?.copyWith(
                                    color: businessHour.startTime.isEmpty
                                        ? AppColors.textFieldHintColor
                                        : AppThemes.getIconBlackColor())),
                            if (businessHour.startTime.isNotEmpty)
                              Image.asset(
                                "$rootImageDir/pending.png",
                                width: 20.h,
                                height: 20.h,
                                color: AppThemes.getIconBlackColor(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  HSpace(8.w),
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        Navigator.of(context).push(
                          showPicker(
                            context: context,
                            value: manageListingCtrl.endTime,
                            backgroundColor: AppThemes.getDarkBgColor(),
                            cancelStyle: TextStyle(color: AppColors.redColor),
                            okStyle: TextStyle(color: AppColors.crimson),
                            accentColor: AppColors.mainColor,
                            okText: storedLanguage['OK'] ?? 'OK',
                            sunrise: TimeOfDay(hour: 6, minute: 0),
                            sunset: TimeOfDay(hour: 18, minute: 0),
                            duskSpanInMinutes: 120,
                            onChange: (Time v) {
                              businessHour.endTime =
                                  "${v.hourOfPeriod}:${v.minute} ${v.period.name}";
                              manageListingCtrl.update();
                            },
                          ),
                        );
                      },
                      child: Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          color: AppThemes.getDarkBgColor(),
                          borderRadius: Dimensions.kBorderRadius,
                        ),
                        child: Row(
                          mainAxisAlignment: businessHour.endTime.isNotEmpty
                              ? MainAxisAlignment.spaceEvenly
                              : MainAxisAlignment.center,
                          children: [
                            Text(
                                businessHour.endTime.isEmpty
                                    ? storedLanguage['End Time'] ?? "End Time"
                                    : businessHour.endTime,
                                style: context.t.displayMedium?.copyWith(
                                    color: businessHour.endTime.isEmpty
                                        ? AppColors.textFieldHintColor
                                        : AppThemes.getIconBlackColor())),
                            if (businessHour.endTime.isNotEmpty)
                              Image.asset(
                                "$rootImageDir/pending.png",
                                width: 20.h,
                                height: 20.h,
                                color: AppThemes.getIconBlackColor(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              VSpace(8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: Dimensions.kBorderRadius,
                      onTap: onAdd,
                      child: Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          color: AppThemes.getDarkBgColor(),
                          borderRadius: Dimensions.kBorderRadius,
                        ),
                        child: Center(
                            child: Icon(
                          Icons.add,
                          size: 20.h,
                        )),
                      ),
                    ),
                  ),
                  HSpace(8.w),
                  Expanded(
                    child: InkWell(
                      onTap: onRemove,
                      child: Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          color: AppThemes.getDarkBgColor(),
                          borderRadius: Dimensions.kBorderRadius,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.delete,
                              size: 20.h,
                              color: AppColors.redColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}

class WebAndSocialCard extends StatelessWidget {
  final SocialModel social;
  final TextEditingController ctrl;
  final VoidCallback onRemove;
  final VoidCallback onAdd;

  const WebAndSocialCard({
    required this.ctrl,
    required this.social,
    required this.onRemove,
    required this.onAdd,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    void showIconSelectionDialog() {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    storedLanguage['Select Social Icon'] ??
                        'Select Social Icon',
                    style: context.t.bodyLarge),
                IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(
                      Icons.close,
                      color: AppColors.redColor,
                      size: 24.h,
                    )),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: ManageListingController.to.socialIcons.length,
                itemBuilder: (context, index) {
                  String iconName = ManageListingController.to.socialIcons.keys
                      .elementAt(index);
                  FaIconData iconData =
                      ManageListingController.to.socialIcons[iconName]!;

                  return ListTile(
                    leading: FaIcon(iconData),
                    title: Text(iconName),
                    onTap: () {
                      social.icon = "bi bi-" + iconName;
                      ManageListingController.to.update();
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          );
        },
      );
    }

    return GetBuilder<ManageListingController>(builder: (manageListingCtrl) {
      return Container(
        margin: EdgeInsets.only(bottom: 12.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppThemes.getDarkBgColor(), width: 5),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.h),
          child: Column(
            children: [
              InkWell(
                onTap: showIconSelectionDialog,
                child: Container(
                  height: 46.h,
                  padding: EdgeInsets.only(left: 15.w),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppThemes.getDarkBgColor(),
                    borderRadius: Dimensions.kBorderRadius,
                  ),
                  child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        social.icon.isEmpty
                            ? storedLanguage['Pick a icon'] ?? "Pick a icon"
                            : social.icon.toString(),
                        style: context.t.displayMedium?.copyWith(
                            color: social.icon.isEmpty
                                ? AppColors.textFieldHintColor
                                : AppThemes.getIconBlackColor()),
                      )),
                ),
              ),
              VSpace(12.h),
              CustomTextField(
                isBorderColor: false,
                isReverseColor: true,
                controller: ctrl,
                onChanged: (v) {
                  social.url = v;
                  manageListingCtrl.update();
                },
                hintext: storedLanguage['URL'] ?? "URL",
              ),
              VSpace(12.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: Dimensions.kBorderRadius,
                      onTap: onAdd,
                      child: Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          color: AppThemes.getDarkBgColor(),
                          borderRadius: Dimensions.kBorderRadius,
                        ),
                        child: Center(
                            child: Icon(
                          Icons.add,
                          size: 20.h,
                        )),
                      ),
                    ),
                  ),
                  HSpace(8.w),
                  Expanded(
                    child: InkWell(
                      onTap: onRemove,
                      child: Container(
                        height: 46.h,
                        decoration: BoxDecoration(
                          color: AppThemes.getDarkBgColor(),
                          borderRadius: Dimensions.kBorderRadius,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.delete,
                              size: 20.h,
                              color: AppColors.redColor,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}

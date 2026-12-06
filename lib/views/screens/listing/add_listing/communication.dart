import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../config/dimensions.dart';
import '../../../../controllers/manage_listing_controller.dart';
import '../../../../themes/themes.dart';
import '../../../../utils/services/localstorage/hive.dart';
import '../../../../utils/services/localstorage/keys.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/custom_textfield.dart';
import '../../../widgets/spacing.dart';

class CommunicationTab extends StatelessWidget {
  final bool? isFromEditListing;
  const CommunicationTab({super.key, this.isFromEditListing = false});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<ManageListingController>(builder: (manageListingCtrl) {
      return Scaffold(
        body: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: Dimensions.kDefaultPadding,
            child: Column(
              children: [
                VSpace(8.h),
                if (ManageListingController
                        .to.selectedSinglePackage.isWhatsapp ==
                    1)
                  VSpace(32.h),
                if (ManageListingController
                        .to.selectedSinglePackage.isWhatsapp ==
                    1)
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                    decoration: BoxDecoration(
                      borderRadius: Dimensions.kBorderRadius,
                      color: AppThemes.getFillColor(),
                    ),
                    child: Column(
                      children: [
                        Text(
                            storedLanguage['WhatsApp'] ??
                                "WhatsApp",
                            style: t.bodyLarge),
                        VSpace(12.h),
                        CustomTextField(
                          isBorderColor: false,
                          isReverseColor: true,
                          controller: manageListingCtrl.whatsappEditingCtrl,
                          hintext: storedLanguage['Whatsapp Number'] ??
                              "Whatsapp Number",
                          keyboardType: TextInputType.number,
                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                        VSpace(20.h),
                        CustomTextField(
                          isBorderColor: false,
                          isReverseColor: true,
                          controller: manageListingCtrl.typicallyEditingCtrl,
                          hintext: storedLanguage[
                                  'Typically Replies Within A Day'] ??
                              "Typically Replies Within A Day",
                        ),
                        VSpace(20.h),
                        CustomTextField(
                          isBorderColor: false,
                          isReverseColor: true,
                          height: 132.h,
                          contentPadding: EdgeInsets.only(
                              left: 10.w, bottom: 0.h, top: 10.h, right: 10.w),
                          alignment: Alignment.topLeft,
                          minLines: 6,
                          maxLines: 10,
                          controller: manageListingCtrl.communicationDescriptionEditingCtrl,
                          hintext:
                              storedLanguage['Description'] ?? "Descriptioin",
                        ),
                      ],
                    ),
                  ),
                VSpace(40.h),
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
                VSpace(40.h),
              ],
            ),
          ),
        ),
      );
    });
  }
}

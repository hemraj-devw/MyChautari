import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:listplace/config/dimensions.dart';
import 'package:listplace/routes/routes_name.dart';
import 'package:listplace/themes/themes.dart';
import 'package:listplace/views/widgets/app_button.dart';
import 'package:listplace/views/widgets/spacing.dart';
import '../../../config/app_colors.dart';
import '../../../controllers/auth_controller.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/auth_brand_header.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/legal_links.dart';
import '../../widgets/listing_ui.dart' show tr;

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    AuthController controller = Get.find<AuthController>();
    return GetBuilder<AuthController>(builder: (_) {
      return Scaffold(
        resizeToAvoidBottomInset: true,
        body: SingleChildScrollView(
          child: SizedBox(
            height: Dimensions.screenHeight,
            width: Dimensions.screenWidth,
            child: Column(
              children: [
                const AuthBrandHeader(showBack: true),
                VSpace(24.h),
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: Dimensions.kDefaultPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // MyChautari: short sign-up — name, email, optional mobile, password.
                          Text(
                              storedLanguage['Takes 30 seconds. Posting ads is free.'] ??
                                  'Takes 30 seconds. Posting ads is free.',
                              style: t.bodyMedium
                                  ?.copyWith(color: AppThemes.getHintColor())),
                          VSpace(24.h),
                          CustomTextField(
                            hintext: storedLanguage['Your name'] ?? "Your name",
                            isPrefixIcon: true,
                            prefixIcon: 'person',
                            controller:
                                controller.signupFirstNameEditingController,
                            onChanged: (v) {
                              controller.signupFirstNameVal = v;
                              controller.update();
                            },
                          ),
                          VSpace(28.h),
                          CustomTextField(
                            hintext: storedLanguage['Email'] ?? "Email",
                            isPrefixIcon: true,
                            prefixIcon: 'email',
                            keyboardType: TextInputType.emailAddress,
                            controller: controller.emailEditingController,
                            onChanged: (v) {
                              controller.emailVal = v.contains('@') ? v : "";
                              controller.update();
                            },
                          ),
                          VSpace(28.h),
                          CustomTextField(
                            hintext: storedLanguage['Mobile (optional)'] ??
                                "Mobile (optional), e.g. 0412 345 678",
                            isPrefixIcon: true,
                            prefixIcon: 'call',
                            keyboardType: TextInputType.phone,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')),
                            ],
                            controller: controller.phoneNumberEditingController,
                            onChanged: (v) {
                              controller.phoneNumberVal = v;
                              controller.update();
                            },
                          ),
                          VSpace(28.h),
                          CustomTextField(
                            hintext: storedLanguage['Password (at least 6 characters)'] ??
                                "Password (at least 6 characters)",
                            isPrefixIcon: true,
                            isSuffixIcon: true,
                            obsCureText:
                                controller.isNewPassShow ? true : false,
                            prefixIcon: 'lock',
                            suffixIcon:
                                controller.isNewPassShow ? 'hide' : 'show',
                            controller: controller.signUpPassEditingController,
                            onChanged: (v) {
                              controller.signUpPassVal = v;
                              controller.update();
                            },
                            onSuffixPressed: () {
                              controller.isNewPassShow =
                                  !controller.isNewPassShow;
                              controller.update();
                            },
                          ),
                          VSpace(20.h),
                          // Required: terms, privacy and zero tolerance for
                          // objectionable content / abusive users (Apple 1.2).
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 32,
                                height: 32,
                                child: Checkbox(
                                  value: controller.agreedToTerms,
                                  activeColor: AppColors.mainColor,
                                  onChanged: (v) {
                                    controller.agreedToTerms = v ?? false;
                                    controller.update();
                                  },
                                ),
                              ),
                              HSpace(8.w),
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.translucent,
                                  onTap: () {
                                    controller.agreedToTerms =
                                        !controller.agreedToTerms;
                                    controller.update();
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 6.h),
                                    child: LegalAgreementText(
                                      prefix: tr('I agree to the ',
                                          'I agree to the '),
                                      suffix: tr(
                                          ', and that MyChautari has zero tolerance for objectionable content or abusive users.',
                                          ', and that MyChautari has zero tolerance for objectionable content or abusive users.'),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          VSpace(24.h),
                          Builder(builder: (_) {
                            final ready = controller.signupFirstNameVal.trim().isNotEmpty &&
                                controller.emailVal.isNotEmpty &&
                                controller.signUpPassVal.length >= 6 &&
                                controller.agreedToTerms;
                            return Material(
                              color: Colors.transparent,
                              child: AppButton(
                                text: storedLanguage['Create account'] ?? "Create account",
                                style: t.bodyLarge?.copyWith(color: AppColors.blackColor),
                                isLoading: controller.isLoading ? true : false,
                                bgColor: ready ? AppColors.mainColor : AppThemes.getInactiveColor(),
                                onTap: !ready || controller.isLoading
                                    ? null
                                    : () async {
                                        Helpers.hideKeyboard();
                                        await controller.register();
                                      },
                              ),
                            );
                          }),
                          VSpace(10.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                storedLanguage['Already have an account?'] ??
                                    "Already have an account?",
                                style: t.displayMedium
                                    ?.copyWith(color: AppThemes.getHintColor()),
                              ),
                              TextButton(
                                onPressed: () {
                                  Get.toNamed(RoutesName.loginScreen);
                                },
                                child: Text(storedLanguage['Login'] ?? "Login",
                                    style: t.displayMedium),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Get.isDarkMode
                                    ? AppColors.whiteColor
                                    : AppColors.indigo,
                                side: const BorderSide(color: AppColors.indigo),
                              ),
                              onPressed: () =>
                                  Get.offAllNamed(RoutesName.mainDrawerScreen),
                              child: Text(
                                  storedLanguage['Continue as guest'] ??
                                      'Continue as guest'),
                            ),
                          ),
                          VSpace(60.h),
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      );
    });
  }
}

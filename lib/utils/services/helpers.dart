import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:listplace/themes/themes.dart';
import 'package:listplace/views/widgets/spacing.dart';
import '../../../config/app_colors.dart';
import '../../config/dimensions.dart';
import '../../config/styles.dart';
import '../app_constants.dart';

class Helpers {
  static showToast(
      {Color? bgColor,
      Color? textColor,
      String? msg,
      ToastGravity? gravity = ToastGravity.CENTER}) {
    return Fluttertoast.showToast(
      msg: msg ?? 'Field must not be empty!',
      toastLength: Toast.LENGTH_SHORT,
      gravity: gravity ?? ToastGravity.CENTER,
      timeInSecForIosWeb: 1,
      backgroundColor: bgColor ?? Colors.red,
      textColor: textColor ?? Colors.white,
      fontSize: 16.sp,
    );
  }

  /// hide keyboard automatically when click anywhere in screen
  static hideKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  static notFound({double? top, String? text}) => Center(
        child: Column(
          children: [
            Container(
              margin:
                  EdgeInsets.only(top: top ?? Dimensions.screenHeight * .25),
              height: 200.h,
              width: 200.h,
              child: Image.asset(
                Get.isDarkMode
                    ? "$rootImageDir/not_found_dark.png"
                    : "$rootImageDir/not_found.png",
                fit: BoxFit.cover,
              ),
            ),
            VSpace(20.h),
            Text(text ?? "",
                style: Styles.baseStyle
                    .copyWith(color: AppThemes.getIconBlackColor())),
          ],
        ),
      );

  /// SHOW VALIDATION ERROR DIALOG
  static showSnackBar({
    String msg = "Field must not be empty!",
    String title = "Error!",
    int? durationTime = 3,
    Widget? icon,
    Widget? titleText,
    Widget? messageText,
    Color? textColor,
    Color? bgColor,
    SnackPosition? snackPosition = SnackPosition.TOP,
  }) {
    // MyChautari: shown with Flutter's ScaffoldMessenger. Get.snackbar fails on this
    // Flutter version ("No Overlay widget found"), so every error message in the app
    // was silently lost (e.g. "phone already taken" on sign-up) and the broken
    // snackbar queue then made Get.back() throw.
    final isError = title == 'Failed' || title == 'Error!' || title == 'Error' || title == 'error';
    final ctx = Get.context;
    final messenger = ctx == null ? null : ScaffoldMessenger.maybeOf(ctx);
    if (messenger == null) {
      showToast(msg: msg, bgColor: bgColor ?? (isError ? AppColors.redColor : AppColors.greenColor));
      return;
    }
    final fg = textColor ?? AppColors.whiteColor;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        backgroundColor: bgColor ?? (isError ? AppColors.redColor : AppColors.greenColor),
        duration: Duration(seconds: durationTime ?? 3),
        content: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          icon ?? Icon(isError ? Icons.cancel : Icons.check, color: fg),
          const SizedBox(width: 10),
          Expanded(
            child: messageText ??
                Text(msg, style: TextStyle(color: fg, fontSize: 14, height: 1.3)),
          ),
        ]),
      ));
  }

  static appLoader({Color? color}) => Center(
      child: CircularProgressIndicator(color: color ?? AppColors.mainColor));

  static String numberFormatWithAsFixed2(
      [String? currencySymbol, String? amount]) {
    if (amount == null || amount.isEmpty) return "";

    try {
      double parsedAmount = double.parse(amount);
      if (parsedAmount == parsedAmount.toInt()) {
        return NumberFormat('#,##0').format(parsedAmount);
      } else {
        return NumberFormat.currency(symbol: currencySymbol)
            .format(parsedAmount);
      }
    } catch (e) {
      return "";
    }
  }
}

extension StringExtension on String {
  String toCapital() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }
}

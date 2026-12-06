import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../../routes/routes_name.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../views/screens/profile/profile_setting_screen.dart';
import '../../../views/screens/verification/verification_check_screen.dart';

class ApiStatus {
  static checkStatus(String status, message) async {
    try {
      if (status == 'success') {
        if(kDebugMode)
        debugPrint("✅ $message");
        Helpers.showSnackBar(msg: '$message', title: status.toCapital());
      } else {
        if(kDebugMode)
        debugPrint("⛔ $message");
        if (message is List) {
          List messages = message;
          Helpers.showSnackBar(
              msg: messages.join('\n'), title: status.toCapital());
        } else if (message is String) {
          Helpers.showSnackBar(msg: message, title: status.toCapital());
          if (message == "Email Verification Required") {
            Get.offAllNamed(RoutesName.emailVerifyScreen);
          } else if (message == "Mobile Verification Required") {
            Get.offAll(() => VerficiationCheckScreen(verficationType: "Sms"));
          } else if (message == "Two FA Verification Required") {
            Get.offAll(() => VerficiationCheckScreen(verficationType: "2FA"));
          } else if (message == "Your account has been suspend") {
            await HiveHelp.clearSession();
            Get.offAllNamed(RoutesName.loginScreen);
          } else if (message == "Some KYC types are missing for the user") {
            Get.offAll(
                () => ProfileSettingScreen(isIdentityVerification: true));
          }
        }
      }
    } catch (e) {
      Helpers.showSnackBar(msg: e.toString());
    }
  }
}

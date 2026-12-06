import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'post_ad_controller.dart';
import 'package:http/http.dart' as http;
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import '../data/repositories/auth_repo.dart';
import '../data/source/errors/check_api_status.dart';
import '../routes/routes_name.dart';
import '../utils/app_constants.dart';
import '../utils/services/helpers.dart';
import '../utils/services/localstorage/hive.dart';
import '../utils/services/localstorage/keys.dart';
import '../views/screens/auth/login_screen.dart';
import 'transaction_controller.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find<AuthController>();

  bool isLoading = false;

  // -----------------------sign in--------------------------
  TextEditingController userNameEditingController = TextEditingController();
  TextEditingController signInPassEditingController = TextEditingController();

  String userNameVal = "";
  String singInPassVal = "";
  bool isRemember = false;

  clearSignInController() {
    userNameEditingController.clear();
    signInPassEditingController.clear();
    userNameVal = "";
    singInPassVal = "";
  }

  Future login() async {
    isLoading = true;
    update();
    http.Response response = await AuthRepo.login(data: {
      "username": userNameVal,
      "password": singInPassVal,
    });
    isLoading = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        ApiStatus.checkStatus(data['status'], data['data']['message']);
        // "Remember me" keeps only the login name/email, never the password.
        if (isRemember == true) {
          HiveHelp.write(Keys.userName, userNameVal);
        } else {
          HiveHelp.remove(Keys.userName);
        }
        HiveHelp.write(Keys.token, data['data']['token']);
        if (AppConstants.paymentsEnabled) {
          TransactionController.to.getTransactionList(
              page: 1, transaction_id: "", date: "", remark: "");
        }
        final loginName = userNameVal;
        clearSignInController();
        // MyChautari: unconfirmed email -> enter the code first; then a guest who
        // pressed "Sign in & publish" goes back to their ad.
        if (data['data']['verify_email'] == true) {
          Get.offAllNamed(RoutesName.emailVerifyScreen,
              arguments: {'email': loginName.contains('@') ? loginName : ''});
        } else if (!PostAdController.to.resumeAfterAuth()) {
          Get.offAllNamed(RoutesName.mainDrawerScreen);
        }
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
    } else {
      Helpers.showSnackBar(msg: '${data['data']}');
    }
  }

  // -----------------------log out--------------------------
  bool isLoggingOut = false;

  /// Revokes the token on the server, clears the local session (theme and
  /// language are kept) and returns to the login screen.
  Future<void> logout() async {
    if (isLoggingOut) return;
    isLoggingOut = true;
    update();
    try {
      if (HiveHelp.read(Keys.token) != null) {
        await AuthRepo.logout();
      }
    } catch (_) {
      // Ignore network errors: the local session is cleared regardless.
    }
    await signOutLocally();
  }

  /// Local part of logging out: disconnects realtime, clears the stored
  /// session and goes to the login screen. Also used after account deletion
  /// (the server has already revoked the token).
  Future<void> signOutLocally({bool forgetRememberedLogin = false}) async {
    try {
      await PusherChannelsFlutter.getInstance().disconnect();
    } catch (_) {}
    await HiveHelp.clearSession();
    if (forgetRememberedLogin) {
      await HiveHelp.remove(Keys.userName);
      await HiveHelp.remove(Keys.isRemember);
    }
    isLoggingOut = false;
    update();
    Get.offAllNamed(RoutesName.loginScreen);
  }

  // -----------------------sign up--------------------------
  TextEditingController signupFirstNameEditingController =
      TextEditingController();
  TextEditingController signupLastNameEditingController =
      TextEditingController();
  TextEditingController emailEditingController = TextEditingController();
  TextEditingController signUpUserNameEditingController =
      TextEditingController();
  TextEditingController phoneNumberEditingController = TextEditingController();
  TextEditingController signUpPassEditingController = TextEditingController();
  TextEditingController confirmPassEditingController = TextEditingController();

  String signupFirstNameVal = "";
  String signupLastNameVal = "";
  String signUpUserNameVal = "";
  String emailVal = "";
  String phoneNumberVal = "";
  String signUpPassVal = "";
  String signUpConfirmPassVal = "";
  // MyChautari users are in Australia: default the phone picker to +61.
  String countryCode = 'AU';
  String phoneCode = '+61';
  String countryName = 'Australia';

  clearSignUpController() {
    emailEditingController.clear();
    signUpUserNameEditingController.clear();
    signupFirstNameEditingController.clear();
    signupLastNameEditingController.clear();
    phoneNumberEditingController.clear();
    signUpPassEditingController.clear();
    confirmPassEditingController.clear();
    signupFirstNameVal = "";
    signupLastNameVal = "";
    signUpUserNameVal = "";
    emailVal = "";
    phoneNumberVal = "";
    signUpPassVal = "";
    signUpConfirmPassVal = "";
    agreedToTerms = false;
  }

  /// Sign-up: the user must accept the Terms of Use / Privacy Policy and the
  /// zero-tolerance policy for objectionable content (Apple 1.2).
  bool agreedToTerms = false;

  Future register() async {
    if (!agreedToTerms) {
      Helpers.showSnackBar(
          msg: 'Please agree to the Terms of Use and Privacy Policy to continue.');
      return;
    }
    isLoading = true;
    update();
    // MyChautari: short sign-up — the server splits the name and makes a username.
    http.Response response = await AuthRepo.register(data: {
      "name": signupFirstNameVal.trim(),
      'email': emailEditingController.text.trim(),
      'country_code': 'AU',
      "phone_code": '+61',
      "country": 'Australia',
      "phone": phoneNumberVal.trim(),
      "password": signUpPassVal,
    });
    isLoading = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        ApiStatus.checkStatus(data['status'], data['data']['message']);
        HiveHelp.write(Keys.token, data['data']['token']);
        final signedUpEmail = emailEditingController.text.trim();
        clearSignUpController();
        // MyChautari: confirm the email first (a pending ad is published right after).
        if (data['data']['verify_email'] == true) {
          Get.offAllNamed(RoutesName.emailVerifyScreen, arguments: {'email': signedUpEmail});
        } else if (!PostAdController.to.resumeAfterAuth()) {
          Get.offAllNamed(RoutesName.mainDrawerScreen);
        }
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
    } else {
      Helpers.showSnackBar(msg: '${data['data']}');
    }
  }

  //------------------------forgot password----------------------
  TextEditingController forgotPassEmailEditingController =
      TextEditingController();
  TextEditingController forgotPassNewPassEditingController =
      TextEditingController();
  TextEditingController forgotPassConfirmPassEditingController =
      TextEditingController();
  TextEditingController otpEditingController1 = TextEditingController();
  TextEditingController otpEditingController2 = TextEditingController();
  TextEditingController otpEditingController3 = TextEditingController();
  TextEditingController otpEditingController4 = TextEditingController();
  TextEditingController otpEditingController5 = TextEditingController();

  String forgotPassEmailVal = "";
  String forgotPassNewPassVal = "";
  String forgotPassConfirmPassVal = "";
  String otpVal1 = "";
  String otpVal2 = "";
  String otpVal3 = "";
  String otpVal4 = "";
  String otpVal5 = "";

  bool isNewPassShow = true;
  bool isConfirmPassShow = true;

  forgotPassNewPassObscure() {
    isNewPassShow = !isNewPassShow;
    update();
  }

  forgotPassConfirmPassObscure() {
    isConfirmPassShow = !isConfirmPassShow;
    update();
  }

  clearForgotPassVal() {
    forgotPassEmailEditingController.clear();
    forgotPassEmailVal = "";
  }

  clearForgotPassNewPassVal() {
    forgotPassNewPassEditingController.clear();
    forgotPassConfirmPassEditingController.clear();
    forgotPassNewPassVal = "";
    forgotPassConfirmPassVal = "";
  }

  clearForgotPassOtpVal() {
    otpEditingController1.clear();
    otpEditingController2.clear();
    otpEditingController3.clear();
    otpEditingController4.clear();
    otpEditingController5.clear();
    otpVal1 = "";
    otpVal2 = "";
    otpVal3 = "";
    otpVal4 = "";
    otpVal5 = "";
  }

  bool isPassReset = false;
  Future forgotPass(
      {required BuildContext context,
      required TextTheme t,
      required AuthController controller}) async {
    isPassReset = true;
    update();

    http.Response response = await AuthRepo.forgotPass(data: {
      "email": forgotPassEmailEditingController.text,
    });

    isPassReset = false;
    update();

    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        ApiStatus.checkStatus(data['status'], data['data']['message']);
        Navigator.pop(context);
        buildOtpDialog(context, t, controller);
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
    } else {
      Helpers.showSnackBar(msg: '${data['data']}');
    }
  }

  //----------------------verify email-----------------
  ///COUNT DOWN TIMER
  int counter = 60;
  late Timer timer;
  bool isStartTimer = false;
  Duration duration = const Duration(seconds: 1);

  void startTimer() {
    timer = Timer.periodic(duration, (timer) {
      if (counter > 0) {
        counter -= 1;
        isStartTimer = true;
        update();
      } else {
        timer.cancel();
        counter = 60;
        isStartTimer = false;
        update();
      }
    });
  }

  String token = "";
  Future geCode(
      {required BuildContext context,
      required TextTheme t,
      required AuthController controller}) async {
    isPassReset = true;
    update();
    http.Response response = await AuthRepo.getCode(data: {
      "email": forgotPassEmailEditingController.text,
      "code": '${otpVal1 + otpVal2 + otpVal3 + otpVal4 + otpVal5}',
    });
    isPassReset = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success' &&
          data['data'] != null &&
          data['data']['token'] != null) {
        token = data['data']['token'];
        Navigator.pop(context);
        buildNewPassDialog(context, t, controller);
        clearForgotPassOtpVal();
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
    } else {
      Helpers.showSnackBar(msg: '${data['data']}');
    }
  }

  Future updatePass() async {
    isPassReset = true;
    update();
    http.Response response = await AuthRepo.updatePass(data: {
      "password": forgotPassNewPassEditingController.text,
      "password_confirmation": forgotPassConfirmPassEditingController.text,
      "token": this.token,
    });
    isPassReset = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      ApiStatus.checkStatus(data['status'], data['data']);
      if (data['status'] == 'success') {
        Get.offAllNamed(RoutesName.loginScreen);
        clearForgotPassNewPassVal();
      }
    } else {
      Helpers.showSnackBar(msg: '${data['data']}');
    }
  }
}

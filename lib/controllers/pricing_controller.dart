import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../config/app_colors.dart';
import '../data/models/gateways_model.dart';
import '../data/models/package_model.dart' as p;
import '../data/repositories/pricing_repo.dart';
import '../data/repositories/transaction_repo.dart';
import 'package_controller.dart';
import '../data/source/errors/check_api_status.dart';
import '../routes/routes_name.dart';
import '../utils/app_constants.dart';
import '../utils/services/helpers.dart';
import '../views/screens/pricing/card_payment/card_payment_screen.dart';
import '../views/screens/pricing/manual_payment_screen.dart';
import '../views/screens/pricing/payment_success_screen.dart';
import '../views/screens/pricing/paynow_webview_screen.dart';
import '../views/widgets/app_payment_fail.dart';

class PricingController extends GetxController {
  static PricingController get to => Get.find<PricingController>();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int selectedIndex = -1;
  bool isExpandable = false;

  List<p.Datum> pricingList = [];
  Future getPackageList() async {
    _isLoading = true;
    update();
    http.Response response = await PricingRepo.getPackageList();
    _isLoading = false;
    pricingList = [];
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        pricingList = [...pricingList, ...?p.PackageModel.fromJson(data).data];
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
    } else {
      pricingList = [];
    }
  }

  String planId = "";
  String purchaseId = "";
  String type = "";
  Future pricingPlanPayment(
      {required String packageId, required BuildContext context}) async {
    // MyChautari: store builds sell nothing (Apple 3.1.1 / Play Billing).
    if (!AppConstants.paymentsEnabled) return;
    isLoadingPaymentSheet = true;
    update();
    http.Response response =
        await PricingRepo.pricingPlanPayment(id: packageId);
    isLoadingPaymentSheet = false;
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        if (data['data'] != null) {
          planId =
              data['data']['plan_id'] == null ? "" : data['data']['plan_id'];
          purchaseId = data['data']['purchase_id'] == null
              ? ""
              : data['data']['purchase_id'];
          type = data['data']['type'] == null ? "" : data['data']['type'];
        } else {
          Helpers.showSnackBar(msg: "Something went wrong! Try again later.");
        }

        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
    }
  }

  TextEditingController amountCtrl = TextEditingController();

  Future getPaymentGateways() async {
    _isLoading = true;
    update();
    http.Response response = await PricingRepo.getGateways();
    _isLoading = false;
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        await getPaymentGateway(data);

        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
        update();
      }
    } else {
      Helpers.showSnackBar(msg: jsonDecode(response.body)['data']);
      update();
    }
  }

  bool isSearchTapped = false;

  int selectedGatewayIndex = -1;
  bool isLoadingDetails = false;
  TextEditingController gatewayEditingController = TextEditingController();

  //----GET PAYMENT GATEWAY DATA
  int selectedGatewayType = 0;
  Future getGatewayData(index) async {
    //---GATEWAY DATA
    Gateways data = isGatewaySearching
        ? searchedGatewayItem[index]
        : paymentGatewayList[index];
    gatewayName = data.name;
    // get the selected list and filter it
    var selectedGatewayElement =
        await paymentGatewayList.where((e) => e.name == data.name).toList();
    for (var i in selectedGatewayElement) {
      // check which type of gateway is selected
      // 1 = manual payement; 2 = other payment; 3 = card payment
      if (i.id! > 999) {
        selectedGatewayType = 1;
      } else if (i.code.toString().trim().toLowerCase() == "securionpay" ||
          i.code.toString().trim().toLowerCase() == "authorize.net" ||
          i.code.toString().trim().toLowerCase() == "authorizenet") {
        selectedGatewayType = 3;
      } else {
        selectedGatewayType = 2;
      }
    }
  }

  bool isShopDetailsLoading = false;
  List<Gateways> paymentGatewayList = [];
  List<ManualPaymentDynamicFormModel> manualPaymentElementList = [];

  bool is_crypto = false;
  Future getPaymentGateway(data) async {
    // if the payment gateways are from add fund and gateway field is null
    if (data['data'] is List) {
      paymentGatewayList = [];

      paymentGatewayList.addAll(GatewayModel.fromJson(data).gateways!);

      getNeededGatewayKeys(data['data']);
      // filter manual payment list
      manualPaymentElementList = [];
      List allList = data['data'];
      var manualList = allList.where((e) => e['id'] > 999).toList();
      // filter the dynamic field data of manual payments
      Map<String, dynamic> fieldList = {};
      for (var i in manualList) {
        fieldList.addAll(i['parameters']);
        fieldList.forEach((key, value) {
          manualPaymentElementList.add(ManualPaymentDynamicFormModel(
            gatewayName: i['name'],
            note: i['note'] ?? "",
            fieldName: value['field_name'],
            fieldLevel: value['field_label'],
            type: value['type'],
            validation: value['validation'],
          ));
        });
      }
      update();
    }
  }

  List<Gateways> searchedGatewayItem = [];
  bool isGatewaySearching = false;
  TextEditingController gatewaySearchCtrl = TextEditingController();
  queryPaymentGateway(String v) {
    searchedGatewayItem = paymentGatewayList
        .where((e) => e.name.toString().toLowerCase().contains(v.toLowerCase()))
        .toList();
    selectedGatewayIndex = -1;
    if (v.isEmpty) {
      isGatewaySearching = false;
      searchedGatewayItem.clear();
      update();
    } else if (v.isNotEmpty) {
      isGatewaySearching = true;
      update();
    }
    update();
  }

  int gatewayId = 0;
  String gatewayName = "";
  String gatewayCode = "";
  dynamic selectedCurrency = "AUD";
  dynamic selectedCryptoCurrency = null;
  String baseCurrency = "";
  List<ReceivableCurrencies> receivableCurrencies = [];
  List<dynamic> supportedCurrencyList = [];

  Future getSelectedGatewayData(index,
      {bool? isFromMoneyTransferPage = true}) async {
    var data = isGatewaySearching == true
        ? searchedGatewayItem[index]
        : paymentGatewayList[index];
    gatewayId = data.id;
    gatewayName = data.name;
    gatewayCode = data.code.toString().trim().toLowerCase();
    if (data.currency_type.toString() == "0") {
      is_crypto = true;
    }
    if (data.currency_type.toString() == "1") {
      is_crypto = false;
    }

    // get the selected payment gateway's currency for getting the min, max, charge
    receivableCurrencies = [];
    if (data.receivableCurrencies != null) {
      receivableCurrencies = data.receivableCurrencies!;
    }
    // get the supported currencies for displaying in the payout page
    supportedCurrencyList = [];
    if (data.supportedCurrency != null) {
      supportedCurrencyList = data.supportedCurrency!;
      if (supportedCurrencyList.isNotEmpty) {
        // MyChautari charges in AUD: prefer it whenever the gateway supports it.
        selectedCurrency = supportedCurrencyList
                .map((e) => e.toString())
                .contains("AUD")
            ? "AUD"
            : supportedCurrencyList[0].toString();
        await getSelectedCurrencyData(selectedCurrency);
        update();
      } else {
        Helpers.showSnackBar(msg: "No supported currency found!");
      }
    }

    update();
  }

  // this value is for send amount of SDK's gateway
  String sendAmount = "0";

  String amountValue = "";

  // get the selected currency data
  String minAmount = "0.00";
  String maxAmount = "0.00";
  String charge = "0.00";
  String conversion_rate = "0.00";
  String percentage = "0";
  Future getSelectedCurrencyData(value) async {
    var selectedCurr = await receivableCurrencies.firstWhere((e) {
      if (e.name != null)
        return e.name == value;
      else {
        return e.currency == value;
      }
    });
    minAmount = selectedCurr.minLimit.toString();
    maxAmount = selectedCurr.maxLimit.toString();
    charge = selectedCurr.fixedCharge.toString();
    conversion_rate = selectedCurr.conversionRate.toString();
    percentage = selectedCurr.percentageCharge.toString();
    await calculatePayableAmount();
    update();
  }

  // calculate total payable amount
  String amountInSelectedCurr = "0.00";
  String amountInSelectedCurrInCrypto = "0.00";
  String payableAmount = "0.00";
  String payableAmountInCrypto = "0.00";
  String amountInBaseCurr = "0.00";
  calculatePayableAmount() {
    try {
      if (amountValue.isNotEmpty && selectedCurrency != null) {
        amountInSelectedCurr = ((double.parse(amountValue.toString())) *
                double.parse(conversion_rate))
            .toStringAsFixed(2);

        sendAmount = amountInSelectedCurr;
        payableAmount =
            ((double.parse(amountInSelectedCurr) + double.parse(charge)))
                .toStringAsFixed(2);
        amountInBaseCurr = (((double.parse(charge.toString())) /
                    double.parse(conversion_rate)) +
                double.parse(amountValue))
            .toStringAsFixed(2);

        // if the gateway type is crypto
        amountInSelectedCurrInCrypto = ((double.parse(amountValue.toString())) *
                double.parse(conversion_rate))
            .toStringAsFixed(5);
        payableAmountInCrypto = ((double.parse(amountInSelectedCurrInCrypto) +
                double.parse(charge)))
            .toStringAsFixed(5);
        update();
      }
    } catch (e) {
      Helpers.showSnackBar(msg: e.toString());
    }
  }

  final formKey = GlobalKey<FormState>();

  //---------------------PAYMENT GATEWAY--------------------//

  // on buy now clicked
  List<ManualPaymentDynamicFormModel> selectedManualPaymentList = [];
  bool isLoadingPaymentSheet = false;
  onBuyNowTapped({required BuildContext context}) async {
    // MyChautari: store builds sell nothing (Apple 3.1.1 / Play Billing).
    if (!AppConstants.paymentsEnabled) return;
    //----if the selected payment type is empty
    if (selectedGatewayType == 0) {
      Helpers.showSnackBar(msg: "Please select a Payment Gateway first.");
    }
    //----manual payment
    else if (selectedGatewayType == 1) {
      selectedManualPaymentList = await manualPaymentElementList
          .where((e) => e.gatewayName == gatewayName)
          .toList();
      Get.to(() => ManualPaymentScreen(title: gatewayName));
      isLoadingPaymentSheet = true;
      update();
      isLoadingPaymentSheet = false;
      update();
    }
    //-----other payment and sdk payment
    else if (selectedGatewayType == 2) {
      // Stripe and every other SDK gateway are paid through the backend's
      // hosted checkout (webview): no third-party payment SDK ships in the app.
      isLoadingPaymentSheet = true;
      update();
      await webviewPayment(trxId: this.trxId);
      isLoadingPaymentSheet = false;
      update();
    }
    //----card payment
    else if (selectedGatewayType == 3) {
      Get.to(() => CardPaymentScreen(gatewayCode: gatewayCode));
    }
    update();
  }

  //------MANUAL PAYMENT
  Color fileColorOfDField = AppColors.mainColor;
  Future manualPayment(
      {required String trxId,
      required Map<String, String> fields,
      required Iterable<http.MultipartFile>? fileList}) async {
    _isLoading = true;
    update();
    http.Response response = await PricingRepo.manualPayment(
        trxid: trxId, fields: fields, fileList: fileList);
    _isLoading = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        Get.offAll(() => PaymentSuccessScreen());
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
    } else {
      Helpers.showSnackBar(msg: '${data['data']}');
    }
  }

  //------PAYMENT REQUEST DONE (this api will be called when add fund)
  String trxId = "";
  Future addPaymentRequest(
      {required Map<String, String> fields,
      required BuildContext context}) async {
    isLoadingPaymentSheet = true;
    update();
    http.Response response = await PricingRepo.addFundRequest(fields: fields);
    isLoadingPaymentSheet = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        trxId = data['data']['trx_id'].toString();
        await onBuyNowTapped(context: context);
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data['data']}');
    }
  }

  //  WEBVIEW PAYMENT
  Future webviewPayment({required String trxId}) async {
    _isLoading = true;
    update();
    http.Response response = await PricingRepo.webviewPayment(trxId: trxId);
    _isLoading = false;
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        if (data['data']['url'] != null) {
          final trx = trxId;
          await Get.to(() => CheckoutWebView(url: data['data']['url']));
          // Never trust the webview URL: ask the API whether it was paid.
          await verifyPayment(trxId: trx);
        }
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
        update();
      }
    } else {
      Helpers.showSnackBar(msg: jsonDecode(response.body)['data']);
      update();
    }
  }

  //------CARD PAYMENT
  Future cardPayment({required Map<String, String> fields}) async {
    _isLoading = true;
    update();
    http.Response response = await PricingRepo.cardPayment(fields: fields);
    _isLoading = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == 'success') {
        Get.offAll(() => PaymentSuccessScreen());
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
      update();
    } else {
      Helpers.showSnackBar(msg: '${data['data']}');
    }
  }

  //------ON PAYMENT DONE
  Future onPaymentDone({required Map<String, String> fields}) async {
    isLoadingPaymentSheet = true;
    update();
    http.Response response = await PricingRepo.onPaymentDone(trxId: this.trxId);
    isLoadingPaymentSheet = false;
    update();
    var data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      if (data['status'] == "success") {
        Get.offAll(() => PaymentSuccessScreen());
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
        Get.offAllNamed(RoutesName.mainDrawerScreen);
      }
    } else {
      Helpers.showSnackBar(msg: '${data['data']}');
    }
  }

  ///-------------------------All key of Payment Gateway--------------------
  /// No gateway needs a client-side key: all SDK gateways go through the
  /// hosted checkout webview.
  getNeededGatewayKeys(List<dynamic> allList) {}

  ///-------------------------Payment verification
  /// Checks with the API whether the deposit [trxId] has been paid. The
  /// transaction list only contains completed deposits.
  Future<bool> isPaymentCompleted(String trxId) async {
    if (trxId.isEmpty) return false;
    final response = await TransactionRepo.getTransactionList(
        page: 1, transaction_id: trxId, date: "", remark: "");
    if (response.statusCode != 200) return false;
    try {
      final data = jsonDecode(response.body);
      if (data['status'] != 'success') return false;
      final list = data['data']?['data'];
      return list is List &&
          list.any((e) => e is Map && e['trx_id']?.toString() == trxId);
    } catch (_) {
      return false;
    }
  }

  bool isVerifyingPayment = false;
  Future<void> verifyPayment({required String trxId}) async {
    if (trxId.isEmpty) return;
    isVerifyingPayment = true;
    update();
    bool paid = await isPaymentCompleted(trxId);
    if (!paid) {
      // Give the gateway callback a moment to reach the server, then retry.
      await Future.delayed(const Duration(seconds: 3));
      paid = await isPaymentCompleted(trxId);
    }
    isVerifyingPayment = false;
    update();
    if (paid) {
      if (Get.isRegistered<PackageController>()) {
        final pkg = PackageController.to;
        pkg.resetDataAfterSearching();
        pkg.getPackageList(
            page: 1, name: "", purchase_date: "", expire_date: "");
      }
      Get.offAll(() => PaymentSuccessScreen());
    } else {
      Get.dialog(AppPaymentFail(
          errorText:
              "We couldn't confirm this payment. If you completed it, your package will appear in My Packages once the payment provider confirms it."));
    }
  }

  // calculate Amount
  calculateAmount(String amount) {
    final doubVal = double.parse(amount);
    // Smallest currency unit (cents), without truncating the cents.
    final calculatedAmount = (doubVal * 100).round();
    return calculatedAmount.toString();
  }

  @override
  void onInit() {
    super.onInit();
    getPackageList();
  }

  @override
  void dispose() {
    super.dispose();
    pricingList.clear();
  }
}

// create a model class for dynamic form list of manual payment gateway
class ManualPaymentDynamicFormModel {
  String note;
  String gatewayName;
  String fieldName;
  String fieldLevel;
  String type;
  String validation;

  ManualPaymentDynamicFormModel({
    required this.note,
    required this.gatewayName,
    required this.fieldName,
    required this.fieldLevel,
    required this.type,
    required this.validation,
  });
}

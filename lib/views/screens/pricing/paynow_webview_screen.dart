import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:listplace/controllers/pricing_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/services/helpers.dart';
import '../../../utils/services/localstorage/hive.dart';
import '../../../utils/services/localstorage/keys.dart';
import '../../widgets/custom_appbar.dart';

/// Hosted payment page (Stripe Checkout, PayPal, ...).
///
/// The page never decides whether a payment succeeded: when the gateway
/// redirects back to our own success/failed page (or the user closes the
/// screen) we pop, and the caller asks the API for the deposit status
/// (see [PricingController.verifyPayment]).
class CheckoutWebView extends StatefulWidget {
  final String? url;

  const CheckoutWebView({super.key, this.url = ""});

  @override
  State<CheckoutWebView> createState() => _CheckoutWebViewState();
}

class _CheckoutWebViewState extends State<CheckoutWebView> {
  bool isLoading = true;
  bool _closed = false;
  late final WebViewController controller;

  /// Hosts the top-level page may navigate to. Subdomains are allowed.
  static const List<String> _gatewayDomains = [
    'stripe.com',
    'stripe.network',
    'razorpay.com',
    'paypal.com',
    'paypalobjects.com',
    'squareup.com',
    'squareupsandbox.com',
    'mollie.com',
    'paystack.co',
    'paystack.com',
    'flutterwave.com',
    'khalti.com',
    'coinbase.com',
    'coingate.com',
    'nowpayments.io',
    'authorize.net',
    'google.com', // Google Pay / reCAPTCHA
    'gstatic.com',
    'hcaptcha.com',
  ];

  static String get _apiHost => Uri.parse(AppConstants.base_url).host;

  static bool _isAllowedHost(String host) {
    host = host.toLowerCase();
    if (host == _apiHost.toLowerCase()) return true;
    return _gatewayDomains.any((d) => host == d || host.endsWith('.$d'));
  }

  /// Our backend's own "payment finished" pages: close and verify via API.
  static bool _isReturnPage(Uri uri) {
    if (uri.host.toLowerCase() != _apiHost.toLowerCase()) return false;
    final path = uri.path.toLowerCase();
    // '/login': the web success page sits behind the website's session auth,
    // which the app user doesn't have; the payment itself is already done.
    return path.endsWith('/success') ||
        path.endsWith('/failed') ||
        path.endsWith('/login');
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  Future<void> _openExternally(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (kDebugMode) debugPrint('Could not open $uri externally: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) setState(() => isLoading = true);
          },
          onPageFinished: (String url) {
            final uri = Uri.tryParse(url);
            if (uri != null && _isReturnPage(uri)) {
              _close();
              return;
            }
            if (mounted) setState(() => isLoading = false);
          },
          onWebResourceError: (WebResourceError error) {
            if (error.isForMainFrame == true) {
              if (kDebugMode) debugPrint("WebView error: ${error.description}");
              Helpers.showSnackBar(msg: error.description);
            }
          },
          onNavigationRequest: (NavigationRequest request) {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            // Sub-frames (e.g. 3-D Secure bank pages) are left alone.
            if (!request.isMainFrame) return NavigationDecision.navigate;
            if (_isReturnPage(uri)) {
              _close();
              return NavigationDecision.prevent;
            }
            final scheme = uri.scheme.toLowerCase();
            if (scheme != 'https' && scheme != 'http') {
              // upi://, intent://, bank apps etc.
              _openExternally(uri);
              return NavigationDecision.prevent;
            }
            if (scheme == 'http' && !kDebugMode) {
              return NavigationDecision.prevent;
            }
            if (_isAllowedHost(uri.host)) return NavigationDecision.navigate;
            _openExternally(uri);
            return NavigationDecision.prevent;
          },
        ),
      );
    final start = Uri.tryParse(widget.url ?? '');
    if (start != null && _isAllowedHost(start.host)) {
      controller.loadRequest(start);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Helpers.showSnackBar(msg: 'Invalid payment address.');
        _close();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var storedLanguage = HiveHelp.read(Keys.languageData) ?? {};
    return GetBuilder<PricingController>(builder: (_) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: CustomAppBar(
          onBackPressed: _close,
          title: storedLanguage['Payment Preview'] ?? "Payment Preview",
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: controller),
            if (isLoading)
              Container(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                color: Colors.white,
                child: const Center(child: CircularProgressIndicator()),
              )
          ],
        ),
      );
    });
  }
}

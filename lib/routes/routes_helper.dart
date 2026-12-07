import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../views/screens/home/dashboard_screen.dart';
import '../views/screens/home/drawer_screen.dart';
import '../views/screens/listing/frontend_listings/author_profile_screen.dart';
import '../views/screens/listing/frontend_listings/dynamic_form_screen.dart';
import '../views/screens/listing/frontend_listings/review_list_screen.dart';
import '../views/screens/listing/frontend_listings/listing_categories_screen.dart';
import '../views/screens/pricing/posting_free_screen.dart';
import '../utils/app_constants.dart';
import 'page_index.dart';
import '../views/screens/post_ad/post_ad_screen.dart';
import '../views/screens/post_ad/ad_posted_screen.dart';
import '../views/screens/post_ad/my_ads_screen.dart';
import '../views/screens/post_ad/messages_screen.dart';
import '../views/screens/auth/email_verify_screen.dart';

class RouteHelper {
  /// Pricing / package / payment screens stay registered, but while the app
  /// is free (AppConstants.paymentsEnabled == false) they show a "Posting is
  /// free" page instead (deep links, stale back stack).
  static Widget _paid(Widget Function() screen) =>
      AppConstants.paymentsEnabled ? screen() : const PostingFreeScreen();

  static List<GetPage> routes() => [
        GetPage(
            name: RoutesName.INITIAL,
            page: () => const SplashScreen(),
            transition: Transition.zoom),
        GetPage(
            name: RoutesName.onbordingScreen,
            page: () => const OnbordingScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.mainDrawerScreen,
            page: () => MainDrawerScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.bottomNavBar,
            page: () => const BottomNavBar(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.homeScreen,
            page: () => HomeScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.loginScreen,
            page: () => LoginScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.signUpScreen,
            page: () => SignUpScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.allListingScreen,
            page: () => AllListingScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.authorProfileScreen,
            page: () => AuthorProfileScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.myListingScreen,
            page: () => const MyAdsScreen(), // MyChautari: old "My Listings" now opens My ads
            transition: Transition.fade),
        GetPage(
            name: RoutesName.reviewListScreen,
            page: () => ReviewListScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.dynamicFormScreen,
            page: () => DynamicFormScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.listingDetailsScreen,
            page: () => ListingDetailsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.productDetailsScreen,
            page: () => ProductDetailsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.profileSettingScreen,
            page: () => ProfileSettingScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.editProfileScreen,
            page: () => EditProfileScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.changePasswordScreen,
            page: () => ChangePasswordScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.addListingScreen,
            page: () => AddListingScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.wishListScreen,
            page: () => WishListScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.transactionScreen,
            page: () => _paid(TransactionScreen.new),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.paymentHistoryScreen,
            page: () => _paid(PaymentHistoryScreen.new),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.myAnalyticsScreen,
            page: () => MyAnalyticsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.myAnalyticsDetailsScreen,
            page: () => MyAnalyticsDetailsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.myPackageScreen,
            page: () => const PostingFreeScreen(), // payment code moved to ../disabled_payments
            transition: Transition.fade),
        GetPage(
            name: RoutesName.productEnquiryScreen,
            page: () => ProductEnquiryScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.productEnquiryInboxScreen,
            page: () => ProductEnquiryInboxScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.createSupportTicketScreen,
            page: () => CreateSupportTicketScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.supportTicketListScreen,
            page: () => SupportTicketListScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.supportTicketViewScreen,
            page: () => SupportTicketViewScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.twoFaVerificationScreen,
            page: () => TwoFaVerificationScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.verificationListScreen,
            page: () => VerificationListScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.notificationPermissionScreen,
            page: () => NotificationPermissionScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.claimBusinessScreen,
            page: () => ClaimBusinessScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.claimBusinessInboxScreen,
            page: () => ClaimBusinessInboxScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.pricingScreen,
            page: () => const PostingFreeScreen(), // payment code moved to ../disabled_payments
            transition: Transition.fade),
        GetPage(
            name: RoutesName.paymentScreen,
            page: () => const PostingFreeScreen(), // payment code moved to ../disabled_payments
            transition: Transition.fade),
        GetPage(
            name: RoutesName.dashboardScreen,
            page: () => DashboardScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.listingCategoryScreen,
            page: () => ListingCategoryScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.deleteAccountScreen,
            page: () => DeleteAccountScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.blockedUsersScreen,
            page: () => const BlockedUsersScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.notificationScreen,
            page: () => NotificationScreen(),
            transition: Transition.fade),
        // MyChautari: simple posting, My ads, messages
        GetPage(
            name: RoutesName.postAdScreen,
            page: () => const PostAdScreen(),
            transition: Transition.rightToLeft),
        GetPage(
            name: RoutesName.adPostedScreen,
            page: () => const AdPostedScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.myAdsScreen,
            page: () => const MyAdsScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.adMessagesScreen,
            page: () => const AdMessagesScreen(),
            transition: Transition.fade),
        GetPage(
            name: RoutesName.emailVerifyScreen,
            page: () => const EmailVerifyScreen(),
            transition: Transition.fade),
      ];
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/models/business_model.dart';
import '../data/repositories/business_repo.dart';
import '../routes/routes_name.dart';
import '../utils/services/localstorage/hive.dart';
import '../utils/services/localstorage/keys.dart';
import 'frontend_listing_controller.dart';
import 'wishlist_controller.dart';

/// MyChautari: one business profile (directory entry). Put with a unique tag
/// per screen, so two profiles on the stack don't share state.
class BusinessProfileController extends GetxController {
  final String slug;
  BusinessProfileController({required this.slug});

  BusinessProfile? profile;
  bool isLoading = false;

  /// Server message when the profile could not be loaded (e.g. "Business not found").
  String? errorMessage;

  bool isBookmarked = false;
  bool isBookmarking = false;

  bool get isLoggedIn => HiveHelp.read(Keys.token) != null;

  /// "Claim this business": not claimed, and this viewer has no pending or approved claim.
  bool get canClaim {
    final p = profile;
    if (p == null) return false;
    return !p.isClaimed && p.myClaimStatus != 0 && p.myClaimStatus != 1;
  }

  bool get claimPending => profile?.myClaimStatus == 0;

  /// Loads the profile. [silent] keeps the current page on screen while re-fetching.
  Future loadProfile({bool silent = false}) async {
    if (!silent) {
      isLoading = true;
      errorMessage = null;
      update();
    }
    http.Response response = await BusinessRepo.profile(slug);
    isLoading = false;
    if (response.statusCode == 200) {
      try {
        var data = jsonDecode(response.body);
        if (data['status'] == 'success' && data['data'] is Map) {
          profile = BusinessProfile.fromJson(
            Map<String, dynamic>.from(data['data'] as Map),
          );
          isBookmarked = profile!.isBookmarked;
          errorMessage = null;
        } else if (!silent) {
          errorMessage = data['data'] is String ? data['data'] : null;
        }
      } catch (_) {
        if (!silent) errorMessage = null;
      }
    }
    update();
  }

  /// Toggles the bookmark through the existing wishlist endpoint (it accepts any listing id).
  Future toggleBookmark() async {
    final p = profile;
    if (p == null || isBookmarking) return;
    if (!isLoggedIn) {
      Get.toNamed(RoutesName.loginScreen);
      return;
    }
    final wishlist = WishlistController.to;
    // Seed the shared saved-ids list from the profile, so the controller's
    // added/removed bookkeeping starts from the server state.
    if (isBookmarked && !wishlist.wishListItem.contains(p.id)) {
      wishlist.wishListItem.add(p.id);
    } else if (!isBookmarked) {
      wishlist.wishListItem.remove(p.id);
    }
    isBookmarking = true;
    update();
    // isFromAllListingPage false: the controller then reloads the Bookmark tab.
    await wishlist.addToWishlist(
      fields: {"listing_id": p.id.toString()},
      listingId: p.id,
    );
    isBookmarked = wishlist.wishListItem.contains(p.id);
    isBookmarking = false;
    update();
  }

  /// Sends the claim through the existing ad-details claim flow. On success that
  /// flow pops [sheetContext] (the claim sheet); the caller then re-fetches.
  Future submitClaim(BuildContext sheetContext) async {
    final p = profile;
    if (p == null) return;
    await FrontendListingController.to.onClaimBusinessSubmit(
      listingId: p.id.toString(),
      context: sheetContext,
    );
  }

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }
}

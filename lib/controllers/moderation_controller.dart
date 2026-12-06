import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/repositories/moderation_repo.dart';
import '../routes/routes_name.dart';
import '../utils/services/helpers.dart';
import '../utils/services/localstorage/hive.dart';
import '../utils/services/localstorage/keys.dart';
import '../views/widgets/listing_ui.dart' show tr;
import 'frontend_listing_controller.dart';

/// A user the logged-in user has blocked.
class BlockedUser {
  final int id;
  final String firstname;
  final String lastname;
  final String username;
  final String? image;
  BlockedUser(
      {required this.id,
      required this.firstname,
      required this.lastname,
      required this.username,
      this.image});

  String get name {
    final n = '$firstname $lastname'.trim();
    return n.isEmpty ? username : n;
  }

  static String _s(dynamic v) =>
      v == null || v.toString() == 'null' ? '' : v.toString();

  factory BlockedUser.fromJson(Map json) => BlockedUser(
        id: int.tryParse(json['id'].toString()) ?? 0,
        firstname: _s(json['firstname']),
        lastname: _s(json['lastname']),
        username: _s(json['username']),
        image: _s(json['image']).isEmpty ? null : _s(json['image']),
      );
}

/// Report reasons accepted by POST /api/report.
const Map<String, String> reportReasons = {
  'spam': 'Spam or misleading',
  'scam': 'Scam or fraud',
  'prohibited': 'Prohibited item or service',
  'offensive': 'Offensive or abusive',
  'wrong_category': 'Wrong category',
  'other': 'Other',
};

/// Report ads/users and block/unblock users (Apple 1.2 / Google Play UGC).
class ModerationController extends GetxController {
  static ModerationController get to => Get.find<ModerationController>();

  bool isSubmittingReport = false;
  bool isBlocking = false;
  bool isLoadingBlocked = false;
  final Set<int> unblocking = {};
  List<BlockedUser> blockedUsers = [];

  static bool get isLoggedIn => HiveHelp.read(Keys.token) != null;

  /// Returns true if logged in; otherwise asks the user to sign in.
  static bool requireLogin() {
    if (isLoggedIn) return true;
    Helpers.showSnackBar(
        msg: tr('Please sign in to continue', 'Please sign in to continue'));
    Get.toNamed(RoutesName.loginScreen);
    return false;
  }

  static bool isMe(dynamic userId) {
    final me = HiveHelp.read(Keys.userId)?.toString();
    return me != null && me.isNotEmpty && me == userId?.toString();
  }

  /// Parses the standard {status, data} envelope. Returns null when the
  /// request failed at the HTTP level (ApiClient already showed a message).
  Map? _decode(http.Response response) {
    if (response.statusCode != 200) return null;
    try {
      final data = jsonDecode(response.body);
      return data is Map ? data : null;
    } catch (_) {
      Helpers.showSnackBar(
          msg: tr('Something went wrong. Please try again.',
              'Something went wrong. Please try again.'));
      return null;
    }
  }

  String? _message(Map data) {
    final m = data['data'] is String || data['data'] is List
        ? data['data']
        : (data['message'] ?? (data['data'] is Map ? data['data']['message'] : null));
    if (m == null) return null;
    if (m is List) return m.join('\n');
    if (m is Map) return m.values.expand((v) => v is List ? v : [v]).join('\n');
    return m.toString();
  }

  bool _handle(Map? data, {required String successFallback}) {
    if (data == null) return false;
    if (data['status'] == 'success') {
      Helpers.showSnackBar(
          title: 'Success', msg: _message(data) ?? successFallback);
      return true;
    }
    Helpers.showSnackBar(
        msg: _message(data) ??
            tr('Something went wrong. Please try again.',
                'Something went wrong. Please try again.'));
    return false;
  }

  /// Report an ad ([listingId]) and/or a user ([reportedUserId]).
  Future<bool> report(
      {int? listingId,
      int? reportedUserId,
      required String reason,
      String? details}) async {
    if (!requireLogin()) return false;
    isSubmittingReport = true;
    update();
    final body = <String, dynamic>{
      'reason': reason,
      if (listingId != null) 'listing_id': listingId,
      if (reportedUserId != null) 'reported_user_id': reportedUserId,
      if (details != null && details.trim().isNotEmpty)
        'details': details.trim(),
    };
    final response = await ModerationRepo.report(data: body);
    isSubmittingReport = false;
    update();
    return _handle(_decode(response),
        successFallback: tr('Thanks. Our team will review your report.',
            'Thanks. Our team will review your report.'));
  }

  Future<bool> blockUser(int userId) async {
    if (!requireLogin()) return false;
    isBlocking = true;
    update();
    final response = await ModerationRepo.blockUser(userId: userId);
    isBlocking = false;
    update();
    final ok = _handle(_decode(response),
        successFallback: tr('User blocked', 'User blocked'));
    if (ok) _refreshListings();
    return ok;
  }

  Future<bool> unblockUser(int userId) async {
    if (!requireLogin()) return false;
    unblocking.add(userId);
    update();
    final response = await ModerationRepo.unblockUser(userId: userId);
    unblocking.remove(userId);
    final ok = _handle(_decode(response),
        successFallback: tr('User unblocked', 'User unblocked'));
    if (ok) {
      blockedUsers.removeWhere((u) => u.id == userId);
      _refreshListings();
    }
    update();
    return ok;
  }

  Future<void> getBlockedUsers() async {
    if (!isLoggedIn) return;
    isLoadingBlocked = true;
    update();
    final response = await ModerationRepo.getBlockedUsers();
    isLoadingBlocked = false;
    final data = _decode(response);
    if (data != null) {
      if (data['status'] == 'success') {
        final list = data['data'] is List
            ? data['data'] as List
            : (data['data'] is Map && data['data']['data'] is List
                ? data['data']['data'] as List
                : const []);
        blockedUsers = list
            .whereType<Map>()
            .map(BlockedUser.fromJson)
            .where((u) => u.id != 0)
            .toList();
      } else {
        Helpers.showSnackBar(
            msg: _message(data) ??
                tr('Something went wrong. Please try again.',
                    'Something went wrong. Please try again.'));
      }
    }
    update();
  }

  /// Blocked users' ads are filtered server-side: reload the feed.
  void _refreshListings() {
    if (Get.isRegistered<FrontendListingController>()) {
      FrontendListingController.to.applyFilters();
    }
  }
}

import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../source/network/api_client.dart';

/// Report content and block users (Apple 1.2 / Google Play UGC policy).
class ModerationRepo {
  /// [data]: {listing_id?, reported_user_id?, reason, details?}
  static Future<http.Response> report(
          {required Map<String, dynamic> data}) async =>
      await ApiClient.post(ENDPOINT_URL: AppConstants.reportUrl, fields: data);

  static Future<http.Response> blockUser({required int userId}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.blockUserUrl, fields: {"user_id": userId});

  static Future<http.Response> unblockUser({required int userId}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.unblockUserUrl,
          fields: {"user_id": userId});

  static Future<http.Response> getBlockedUsers() async =>
      await ApiClient.get(ENDPOINT_URL: AppConstants.blockedUsersUrl);
}

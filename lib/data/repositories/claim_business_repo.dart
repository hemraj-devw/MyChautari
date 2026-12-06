import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../../utils/services/localstorage/hive.dart';
import '../../utils/services/localstorage/keys.dart';
import '../source/network/api_client.dart';

class ClaimBusinessRepo {
  // MyChautari: businesses the site added for their owners to claim.
  static Future<http.Response> getClaimableBusinesses({
    required int page,
    required String search,
  }) async =>
      await ApiClient.get(
          ENDPOINT_URL: (HiveHelp.read(Keys.token) != null
                  ? AppConstants.frontendListingList
                  : AppConstants.frontendListingListWithoutAuth) +
              ApiClient.query({
                'claimable': 1,
                'page': page,
                'search': search,
              }));

  static Future<http.Response> getClaimBusinessList({
    required int page,
    required String from_date,
    required String to_date,
    required String claimType,
  }) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.claimBusiness +
              "/$claimType-claim" +
              ApiClient.query({
                'page': page,
                'from_date': from_date,
                'to_date': to_date,
              }));

  static Future<http.Response> getClaimBusinessConversation({
    required String uuid,
  }) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.claimBusinessConversation + "/$uuid");

  static Future<http.Response> claimBusinessConversationReply({Map<String, dynamic>? fields}) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.claimBusinessConversationReply,fields: fields);
}

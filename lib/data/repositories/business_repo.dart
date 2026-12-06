import 'package:http/http.dart' as http;
import '../../utils/app_constants.dart';
import '../source/network/api_client.dart';

class BusinessRepo {
  // MyChautari: business directory. Guests are allowed on the read endpoints.
  static Future<http.Response> list({
    required int page,
    String search = '',
    int? typeId,
  }) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.businesses +
              ApiClient.query({
                'page': page,
                'search': search,
                if (typeId != null) 'type_id': typeId,
              }));

  static Future<http.Response> types() async =>
      await ApiClient.get(ENDPOINT_URL: AppConstants.businessTypes);

  static Future<http.Response> profile(String slug) async =>
      await ApiClient.get(
          ENDPOINT_URL: "${AppConstants.businesses}/${Uri.encodeComponent(slug)}");

  static Future<http.Response> submitRequest(
          Map<String, dynamic> fields) async =>
      await ApiClient.post(
          ENDPOINT_URL: AppConstants.businessRequests, fields: fields);

  static Future<http.Response> myRequests({required int page}) async =>
      await ApiClient.get(
          ENDPOINT_URL: AppConstants.businessRequests +
              ApiClient.query({'page': page}));
}

import 'package:http/http.dart' as http;

import '../../utils/app_constants.dart';
import '../source/network/api_client.dart';

/// MyChautari: posting, "My ads" and messages (see web API\AdController).
class AdRepo {
  static Future<http.Response> form() =>
      ApiClient.get(ENDPOINT_URL: AppConstants.adForm);

  static Future<http.Response> create(
          {required Map<String, String> fields,
          required List<http.MultipartFile> photos}) =>
      ApiClient.postMultipart(
          ENDPOINT_URL: AppConstants.ads, fields: fields, fileList: photos);

  static Future<http.Response> show(int id) =>
      ApiClient.get(ENDPOINT_URL: '${AppConstants.ads}/$id');

  static Future<http.Response> update(int id,
          {required Map<String, String> fields,
          required List<http.MultipartFile> photos}) =>
      ApiClient.postMultipart(
          ENDPOINT_URL: '${AppConstants.ads}/$id',
          fields: fields,
          fileList: photos);

  static Future<http.Response> close(int id) =>
      ApiClient.post(ENDPOINT_URL: '${AppConstants.ads}/$id/close');

  static Future<http.Response> reopen(int id) =>
      ApiClient.post(ENDPOINT_URL: '${AppConstants.ads}/$id/reopen');

  static Future<http.Response> delete(int id) =>
      ApiClient.delete(ENDPOINT_URL: '${AppConstants.deleteListing}/$id');

  static Future<http.Response> myAds({String? type, int page = 1}) =>
      ApiClient.get(
          ENDPOINT_URL:
              '${AppConstants.myAds}${type == null ? '' : '/$type'}?page=$page');

  static Future<http.Response> messages({int page = 1}) =>
      ApiClient.get(ENDPOINT_URL: '${AppConstants.adMessages}?page=$page');
}

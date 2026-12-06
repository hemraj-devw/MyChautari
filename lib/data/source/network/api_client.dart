import 'dart:async';
import 'dart:convert';
import 'package:get/get.dart' show Get, GetNavigation;
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import '../../../../routes/routes_name.dart';
import '../../../../utils/app_constants.dart';
import '../../../../utils/services/helpers.dart';
import '../../../../utils/services/localstorage/hive.dart';
import '../../../../utils/services/localstorage/keys.dart';
import '../errors/api_error.dart';

class ApiClient {
  static final String _BASE_URL = AppConstants.base_url;

  /// Guards against running the "session expired" flow more than once when
  /// several requests fail with 401 at the same time.
  static bool _handlingUnauthorized = false;

  static Map<String, String> _getHeaders() => <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (HiveHelp.read(Keys.token) != null)
          'Authorization': 'Bearer ${HiveHelp.read(Keys.token)}',
      };

  /// Called for every response before it is processed. If the server says the
  /// token is no longer valid, clear the session and go to the login screen.
  static Future<void> _checkUnauthorized(
      http.Response response, String endpoint) async {
    if (response.statusCode != 401) return;
    if (HiveHelp.read(Keys.token) == null) return; // not logged in: nothing to do
    if (endpoint == AppConstants.loginUrl ||
        endpoint == AppConstants.logoutUrl) {
      return;
    }
    if (_handlingUnauthorized) return;
    _handlingUnauthorized = true;
    try {
      await HiveHelp.clearSession();
      if (Get.currentRoute != RoutesName.loginScreen) {
        Get.offAllNamed(RoutesName.loginScreen);
      }
      Helpers.showSnackBar(
          msg: 'Your session has expired. Please log in again.');
    } finally {
      // Allow the flow again after the navigation has settled.
      Future.delayed(const Duration(seconds: 2), () {
        _handlingUnauthorized = false;
      });
    }
  }

  static Future<http.Response> _request(
      {required String method,
      required String ENDPOINT_URL,
      Map<String, dynamic>? body,
      Map<String, String>? headers}) async {
    Response? response;
    try {
      final uri = Uri.parse(_BASE_URL + ENDPOINT_URL);
      final request = http.Request(method, uri);
      request.headers.addAll(headers ?? _getHeaders());

      if (body != null) {
        request.body = json.encode(body);
      }

      final streamedResponse = await request.send();
      response = await http.Response.fromStream(streamedResponse);
      await _checkUnauthorized(response, ENDPOINT_URL);
      return await ApiResponse.processResponse(response);
    } catch (E) {
      return ApiResponse.handleException(
          E, response == null ? 999 : response.statusCode);
    }
  }

  /// Builds an URL-encoded query string ("?a=1&b=x%26y"). Null values are
  /// sent as empty strings, matching the old hand-built URLs.
  static String query(Map<String, dynamic> params) {
    if (params.isEmpty) return '';
    return '?' +
        Uri(queryParameters: params.map((k, v) => MapEntry(k, '${v ?? ''}')))
            .query;
  }

  static Future<http.Response> get({required String ENDPOINT_URL}) =>
      _request(method: 'GET', ENDPOINT_URL: ENDPOINT_URL);

  static Future<http.Response> post(
          {required String ENDPOINT_URL, Map<String, dynamic>? fields}) =>
      _request(method: 'POST', ENDPOINT_URL: ENDPOINT_URL, body: fields);

  static Future<http.Response> patch(
          {required String ENDPOINT_URL, Map<String, dynamic>? fields}) =>
      _request(method: 'PATCH', ENDPOINT_URL: ENDPOINT_URL, body: fields);

  static Future<http.Response> put(
          {required String ENDPOINT_URL, Map<String, dynamic>? fields}) =>
      _request(method: 'PUT', ENDPOINT_URL: ENDPOINT_URL, body: fields);

  /// DELETE with an optional JSON body (sent with the usual JSON + auth headers).
  static Future<http.Response> delete(
          {required String ENDPOINT_URL, Map<String, dynamic>? fields}) =>
      _request(method: 'DELETE', ENDPOINT_URL: ENDPOINT_URL, body: fields);

  static Future<http.Response> postMultipart(
      {required String ENDPOINT_URL,
      Map<String, String>? fields,
      MultipartFile? files,
      Iterable<MultipartFile>? fileList}) async {
    Response? response;
    try {
      MultipartRequest request =
          http.MultipartRequest('POST', Uri.parse(_BASE_URL + ENDPOINT_URL));
      request.headers.addAll(_getHeaders());
      if (fields != null) {
        request.fields.addAll(fields);
      }

      if (files != null) {
        request.files.add(files);
      }

      if (fileList != null && fileList.isNotEmpty) {
        request.files.addAll(fileList);
      }

      http.StreamedResponse streamedResponse = await request.send();
      response = await http.Response.fromStream(streamedResponse);
      await _checkUnauthorized(response, ENDPOINT_URL);
      return await ApiResponse.processResponse(response);
    } catch (E) {
      return ApiResponse.handleException(
          E, response == null ? 999 : response.statusCode);
    }
  }
}

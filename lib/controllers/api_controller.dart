import 'dart:async';
import 'dart:convert';

import 'package:booknest_exam/constants/app_keys.dart';
import 'package:booknest_exam/models/api_response.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiController extends GetxService {
  final http.Client _client = http.Client();

  static const Duration _requestTimeout = Duration(seconds: 20);

  String? _sessionToken;
  bool _tokenLoaded = false;

  Future<String?> _getToken() async {
    if (_tokenLoaded) return _sessionToken;

    final prefs = await SharedPreferences.getInstance();
    _sessionToken = prefs.getString(AppKeys.tokenKey);
    _tokenLoaded = true;
    return _sessionToken;
  }

  Future<Map<String, String>> _buildHeaders({required bool isSecured}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (isSecured) {
      final token = await _getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<void> saveToken(String token, {required bool rememberMe}) async {
    _sessionToken = token;
    _tokenLoaded = true;

    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString(AppKeys.tokenKey, token);
    } else {
      await prefs.remove(AppKeys.tokenKey);
    }
  }

  Future<void> clearToken() async {
    _sessionToken = null;
    _tokenLoaded = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppKeys.tokenKey);
  }

  Future<ApiResponse> _send({
    required Future<http.Response> Function(Map<String, String> headers)
    request,
    bool isSecured = false,
  }) async {
    try {
      final headers = await _buildHeaders(isSecured: isSecured);
      final response = await request(headers).timeout(_requestTimeout);
      return ApiResponse.fromHttpResponse(response);
    } on TimeoutException {
      return ApiResponse.failure('The request timed out. Please try again.');
    } on http.ClientException {
      return ApiResponse.failure(
        'Unable to connect to the server. Please check your internet connection.',
      );
    } catch (_) {
      return ApiResponse.failure('Something went wrong. Please try again.');
    }
  }

  Future<bool> hasToken() async {
    final token = await _getToken();
    return token != null && token.isNotEmpty;
  }

  Future<ApiResponse> post({
    required String url,
    required Map<String, dynamic> body,
    bool isSecured = false,
  }) {
    return _send(
      isSecured: isSecured,
      request: (headers) => _client.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      ),
    );
  }

  Future<ApiResponse> get({
    required String url,
    bool isSecured = false,
    Map<String, String>? params,
  }) {
    return _send(
      isSecured: isSecured,
      request: (headers) {
        var uri = Uri.parse(url);
        if (params != null) {
          uri = uri.replace(queryParameters: params);
        }
        return _client.get(uri, headers: headers);
      },
    );
  }

  Future<ApiResponse> patch({
    required String url,
    required Map<String, dynamic> body,
    bool isSecured = false,
  }) {
    return _send(
      isSecured: isSecured,
      request: (headers) => _client.patch(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      ),
    );
  }

  Future<ApiResponse> delete({required String url, bool isSecured = false}) {
    return _send(
      isSecured: isSecured,
      request: (headers) => _client.delete(Uri.parse(url), headers: headers),
    );
  }

  @override
  void onClose() {
    _client.close();
    super.onClose();
  }
}

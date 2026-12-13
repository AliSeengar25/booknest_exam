import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiResponse {
  final int? statusCode;
  final Map<String, dynamic>? data;
  final String? message;

  const ApiResponse({this.statusCode, this.data, this.message});

  bool get isSuccess =>
      statusCode != null &&
      statusCode! >= 200 &&
      statusCode! < 300 &&
      data?['success'] == true;

  Map<String, dynamic>? get result {
    final value = data?['data'];
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  factory ApiResponse.fromHttpResponse(http.Response response) {
    Map<String, dynamic>? responseData;
    String? responseMessage;

    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);

        if (decoded is Map) {
          responseData = Map<String, dynamic>.from(decoded);
          responseMessage = decoded['message']?.toString();
        } else {
          responseMessage = 'Unexpected response format from server.';
        }
      } on FormatException {
        responseMessage = 'The server returned an invalid response.';
      }
    }

    return ApiResponse(
      statusCode: response.statusCode,
      data: responseData,
      message: responseMessage,
    );
  }

  factory ApiResponse.failure(String message) {
    return ApiResponse(message: message);
  }
}

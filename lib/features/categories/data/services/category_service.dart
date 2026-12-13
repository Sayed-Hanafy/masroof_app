
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:masroof_app/core/constants/api_constants.dart';

class CategoryService {
  final http.Client? _client;
  final Duration timeoutDuration;

  CategoryService({
    http.Client? client,
    this.timeoutDuration = const Duration(seconds: 10),
  }) : _client = client;

  Future<http.Response> _post(
    Uri url, {
    required Map<String, String> headers,
    required String body,
  }) {
    if (_client != null) {
      return _client.post(url, headers: headers, body: body);
    }

    return http.post(url, headers: headers, body: body);
  }

  Future<Map<String, dynamic>> getCategories({
    required String type,
  }) async {
    final url = Uri.parse(ApiConstants.getCategory);

    try {
      final response = await _post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'type': type}),
      ).timeout(timeoutDuration);

      final decodedResponse = jsonDecode(response.body);

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        return Map<String, dynamic>.from(decodedResponse);
      } else {
        final message = decodedResponse['message'] ??
            decodedResponse['error'] ??
            'حدث خطأ أثناء جلب الفئات';

        throw Exception(message);
      }
    } catch (e) {
      debugPrint('CategoryService ERROR: $e');
      rethrow;
    }
  }
}

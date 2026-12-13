import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:masroof_app/core/constants/api_constants.dart';

class AuthService {
  final http.Client? _client;
  final Duration timeoutDuration;

  AuthService({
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

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse(ApiConstants.login);

      final response = await _post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      ).timeout(timeoutDuration);

      final decodedResponse = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return decodedResponse;
      } else {
        final message =
            decodedResponse['message'] ??
            decodedResponse['error'] ??
            'حدث خطأ أثناء تسجيل الدخول';
        throw Exception(message);
      }
    } catch (e) {
      debugPrint('AuthService Login ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse(ApiConstants.register);

      final response = await _post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      ).timeout(timeoutDuration);

      final decodedResponse = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return decodedResponse;
      } else {
        final message =
            decodedResponse['message'] ??
            decodedResponse['error'] ??
            'حدث خطأ أثناء إنشاء الحساب';
        throw Exception(message);
      }
    } catch (e) {
      debugPrint('AuthService Register ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String token,
  }) async {
    try {
      final url = Uri.parse(ApiConstants.updateProfile);

      final response = await _post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'name': name, 'email': email}),
      ).timeout(timeoutDuration);

      final decodedResponse = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return decodedResponse;
      } else {
        final message =
            decodedResponse['message'] ??
            decodedResponse['error'] ??
            'حدث خطأ أثناء تحديث بيانات المستخدم';
        throw Exception(message);
      }
    } catch (e) {
      debugPrint('AuthService Update Profile ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
    required String token,
  }) async {
    try {
      final url = Uri.parse(ApiConstants.changePassword);

      final response = await _post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      ).timeout(timeoutDuration);

      final decodedResponse = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return decodedResponse;
      } else {
        final message =
            decodedResponse['message'] ??
            decodedResponse['error'] ??
            'حدث خطأ أثناء تغيير كلمة المرور';
        throw Exception(message);
      }
    } catch (e) {
      debugPrint('AuthService Change Password ERROR: $e');
      rethrow;
    }
  }


Future<Map<String, dynamic>> logout({
  required String token,
}) async {
  try {
    final url = Uri.parse(ApiConstants.logout);

    final response = await _post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({}),
    ).timeout(timeoutDuration);

    final decodedResponse = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return decodedResponse;
    } else {
      final message =
          decodedResponse['message'] ??
          decodedResponse['error'] ??
          'حدث خطأ أثناء تسجيل الخروج';

      throw Exception(message);
    }
  } catch (e) {
    debugPrint('AuthService Logout ERROR: $e');
    rethrow;
  }
}

}

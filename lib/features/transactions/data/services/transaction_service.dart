import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:masroof_app/core/constants/api_constants.dart';
import 'package:masroof_app/features/transactions/data/models/transaction_model.dart';
import 'package:masroof_app/features/auth/data/local/auth_local_data_source.dart';
import 'package:masroof_app/core/errors/session_expired_exception.dart';

class TransactionService {
  final http.Client? _client;
  final Duration timeoutDuration;
  final AuthLocalDataSource authLocalDataSource;

  TransactionService({
    http.Client? client,
    required this.authLocalDataSource,
    this.timeoutDuration = const Duration(seconds: 15),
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

  Future<http.Response> _get(Uri url, {required Map<String, String> headers}) {
    if (_client != null) {
      return _client.get(url, headers: headers);
    }

    return http.get(url, headers: headers);
  }

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await authLocalDataSource.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token is required');
    }

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<Map<String, dynamic>> createTransaction(
    TransactionModel transaction,
  ) async {
    final url = Uri.parse(ApiConstants.createTransaction);

    try {
      final headers = await _getAuthHeaders();

      final response = await _post(
        url,
        headers: headers,
        body: jsonEncode(transaction.toJson()),
      ).timeout(timeoutDuration);

      final decodedResponse = jsonDecode(response.body);

      if (decodedResponse is Map &&
          decodedResponse['message'] == 'Invalid or expired token') {
        throw SessionExpiredException();
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Map<String, dynamic>.from(decodedResponse);
      } else {
        final message =
            decodedResponse['message'] ??
            decodedResponse['error'] ??
            'حدث خطأ أثناء إضافة العملية';

        throw Exception(message);
      }
    } catch (e) {
      debugPrint('TransactionService Create ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getTransactions() async {
    final url = Uri.parse(ApiConstants.getTransactions);

    try {
      final headers = await _getAuthHeaders();

      final response = await _get(
        url,
        headers: headers,
      ).timeout(timeoutDuration);

      final decodedResponse = jsonDecode(response.body);
      if (decodedResponse is Map &&
          decodedResponse['message'] == 'Invalid or expired token') {
        throw SessionExpiredException();
      }

      if (response.statusCode == 200) {
        return Map<String, dynamic>.from(decodedResponse);
      } else {
        final message =
            decodedResponse['message'] ??
            decodedResponse['error'] ??
            'حدث خطأ أثناء جلب العمليات';

        throw Exception(message);
      }
    } catch (e) {
      debugPrint('TransactionService Get ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateTransaction(
    int transactionId,
    TransactionModel transaction,
  ) async {
    final url = Uri.parse(ApiConstants.updateTransaction);

    try {
      final data = transaction.toJson();
      data['transaction_id'] = transactionId;

      final headers = await _getAuthHeaders();

      final response = await _post(
        url,
        headers: headers,
        body: jsonEncode(data),
      ).timeout(timeoutDuration);

      Map<String, dynamic>? decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        decodedResponse = null;
      }

      if (decodedResponse != null &&
          decodedResponse['message'] == 'Invalid or expired token') {
        throw SessionExpiredException();
      }

      if (response.statusCode == 200 && decodedResponse != null) {
        return decodedResponse;
      } else {
        final message =
            decodedResponse?['message'] ??
            decodedResponse?['error'] ??
            'حدث خطأ أثناء تحديث العملية';

        throw Exception(message);
      }
    } catch (e) {
      debugPrint('TransactionService Update ERROR: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deleteTransaction(int transactionId) async {
    final url = Uri.parse(ApiConstants.deleteTransaction);

    try {
      final headers = await _getAuthHeaders();

      final response = await _post(
        url,
        headers: headers,
        body: jsonEncode({'transaction_id': transactionId}),
      ).timeout(timeoutDuration);

      Map<String, dynamic>? decodedResponse;

      try {
        decodedResponse = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        decodedResponse = null;
      }

      if (decodedResponse != null &&
          decodedResponse['message'] == 'Invalid or expired token') {
        throw SessionExpiredException();
      }

      if (response.statusCode == 200 && decodedResponse != null) {
        return decodedResponse;
      } else {
        final message =
            decodedResponse?['message'] ??
            decodedResponse?['error'] ??
            'حدث خطأ أثناء حذف العملية';

        throw Exception(message);
      }
    } catch (e) {
      debugPrint('TransactionService Delete ERROR: $e');
      rethrow;
    }
  }
}

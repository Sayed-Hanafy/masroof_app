import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:masroof_app/core/constants/api_constants.dart';
import 'package:masroof_app/features/transactions/data/services/transaction_service.dart';
import 'package:masroof_app/features/transactions/data/models/transaction_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:masroof_app/features/auth/data/local/auth_local_data_source.dart';

class FakeAuthLocalDataSource extends AuthLocalDataSource {
  FakeAuthLocalDataSource({required super.preferences});

  @override
  Future<String?> getToken() async {
    return 'test_token_123';
  }
}

Future<TransactionService> createTestService(MockClient mockClient) async {
  SharedPreferences.setMockInitialValues({});

  final preferences = await SharedPreferences.getInstance();

  final authLocalDataSource = FakeAuthLocalDataSource(preferences: preferences);

  return TransactionService(
    client: mockClient,
    authLocalDataSource: authLocalDataSource,
  );
}

void main() {
  group('TransactionService Tests', () {
    test('Get transactions succeeds', () async {
      final mockClient = MockClient((request) async {
        expect(request.url, Uri.parse(ApiConstants.getTransactions));

        expect(request.headers['authorization'], 'Bearer test_token_123');

        return http.Response(jsonEncode({'status': true, 'data': []}), 200);
      });

      final service = await createTestService(mockClient);

      final response = await service.getTransactions();

  expect(response['status'], true);
expect(response['data'], isEmpty);

      mockClient.close();
    });

    test('Get transactions throws exception on server error', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'status': false,
            'message': 'Failed to get transactions',
          }),
          500,
        );
      });

      final service = await createTestService(mockClient);

      await expectLater(service.getTransactions(), throwsException);

      mockClient.close();
    });

    test('Get transactions handles network exception', () async {
      final mockClient = MockClient((request) async {
        throw http.ClientException('No internet connection');
      });

      final service = await createTestService(mockClient);

      await expectLater(
        service.getTransactions(),
        throwsA(isA<http.ClientException>()),
      );

      mockClient.close();
    });
  });

  // نموذج عملية مالية للاختبار
  final transaction = TransactionModel(
    userId: 17,
    categoryId: 2,
    amount: 150.0,
    type: 'expense',
    description: 'Test transaction',
    transactionDate: DateTime(2026, 12, 1),
  );

  test('Create transaction succeeds', () async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url, Uri.parse(ApiConstants.createTransaction));

      final body = jsonDecode(request.body);

      expect(body['user_id'], 17);
      expect(body['category_id'], 2);
      expect(body['amount'], 150.0);

      return http.Response(
        jsonEncode({
          'status': true,
          'message': 'Transaction added successfully',
        }),
        201,
      );
    });

    final service = await createTestService(mockClient);

    final response = await service.createTransaction(transaction);

    expect(response['status'], true);
    expect(response['message'], 'Transaction added successfully');

    mockClient.close();
  });

  test('Create transaction throws exception on server error', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': false,
          'message': 'Failed to create transaction',
        }),
        500,
      );
    });

    final service = await createTestService(mockClient);

    await expectLater(service.createTransaction(transaction), throwsException);

    mockClient.close();
  });

  test('Update transaction succeeds', () async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url, Uri.parse(ApiConstants.updateTransaction));

      final body = jsonDecode(request.body);

      expect(body['transaction_id'], 10);
      expect(body['user_id'], 17);

      return http.Response(
        jsonEncode({
          'status': true,
          'message': 'Transaction updated successfully',
        }),
        200,
      );
    });

    final service = await createTestService(mockClient);

    final response = await service.updateTransaction(10, transaction);

    expect(response['status'], true);
    expect(response['message'], 'Transaction updated successfully');

    mockClient.close();
  });

  test('Update transaction throws exception on server error', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': false,
          'message': 'Failed to update transaction',
        }),
        500,
      );
    });

    final service = await createTestService(mockClient);

    await expectLater(
      service.updateTransaction(10, transaction),
      throwsException,
    );

    mockClient.close();
  });

  test('Delete transaction succeeds', () async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url, Uri.parse(ApiConstants.deleteTransaction));

      final body = jsonDecode(request.body);

      expect(body['transaction_id'], 10);
     

      return http.Response(
        jsonEncode({
          'status': true,
          'message': 'Transaction deleted successfully',
        }),
        200,
      );
    });

    final service = await createTestService(mockClient);

    final response = await service.deleteTransaction(10);

    expect(response['status'], true);
    expect(response['message'], 'Transaction deleted successfully');

    mockClient.close();
  });

  test('Delete transaction throws exception on server error', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': false,
          'message': 'Failed to delete transaction',
        }),
        500,
      );
    });

    final service = await createTestService(mockClient);

    await expectLater(service.deleteTransaction(10), throwsException);

    mockClient.close();
  });
}

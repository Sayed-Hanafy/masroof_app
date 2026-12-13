
import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:masroof_app/core/constants/api_constants.dart';
import 'package:masroof_app/features/categories/data/services/category_service.dart';

void main() {
  group('CategoryService Tests', () {

    test('Get categories succeeds', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url, Uri.parse(ApiConstants.getCategory));

        final body = jsonDecode(request.body);
        expect(body['type'], 'expense');

        return http.Response(
          jsonEncode({
            'status': true,
            'categories': [
              {'id': 1, 'name': 'Food'},
              {'id': 2, 'name': 'Transport'},
            ],
          }),
          200,
        );
      });

      final service = CategoryService(client: mockClient);

      final response = await service.getCategories(
        type: 'expense',
      );

      expect(response['status'], true);
      expect(response['categories'], isA<List>());
      expect(response['categories'].length, 2);

      mockClient.close();
    });

    test('Get categories throws exception on server error', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'status': false,
            'message': 'Failed to get categories',
          }),
          500,
        );
      });

      final service = CategoryService(client: mockClient);

      await expectLater(
        service.getCategories(type: 'expense'),
        throwsException,
      );

      mockClient.close();
    });

    test('Get categories handles network exception', () async {
      final mockClient = MockClient((request) async {
        throw http.ClientException('No internet connection');
      });

      final service = CategoryService(client: mockClient);

      await expectLater(
        service.getCategories(type: 'expense'),
        throwsA(isA<http.ClientException>()),
      );

      mockClient.close();
    });

    test('Get categories handles timeout', () async {
      final completer = Completer<http.Response>();

      final mockClient = MockClient((request) {
        return completer.future;
      });

      final service = CategoryService(
        client: mockClient,
        timeoutDuration: const Duration(milliseconds: 100),
      );

      await expectLater(
        service.getCategories(type: 'income'),
        throwsA(isA<TimeoutException>()),
      );

      mockClient.close();
    });

    test('Get categories accepts status code 201', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'status': true,
            'categories': [],
          }),
          201,
        );
      });

      final service = CategoryService(client: mockClient);

      final response = await service.getCategories(
        type: 'income',
      );

      expect(response['status'], true);
      expect(response['categories'], isEmpty);

      mockClient.close();
    });
  });
}

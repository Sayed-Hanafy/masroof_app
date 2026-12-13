import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:masroof_app/core/constants/api_constants.dart';
import 'package:masroof_app/features/auth/data/services/auth_service.dart';

void main() {
  group('AuthService Login Tests', () {
    test('Login succeeds with status code 200', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'status': true, 'message': 'Login successful'}),
          200,
        );
      });

      final service = AuthService(client: mockClient);

      final response = await service.login(
        email: 'test@test.com',
        password: '12345678',
      );

      expect(response['status'], true);
      expect(response['message'], 'Login successful');

      mockClient.close();
    });

    test('Login sends correct request data', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url, Uri.parse(ApiConstants.login));
        expect(request.headers['content-type'], 'application/json');

        final body = jsonDecode(request.body);

        expect(body['email'], 'test@test.com');
        expect(body['password'], '12345678');

        return http.Response(
          jsonEncode({'status': true, 'message': 'Success'}),
          200,
        );
      });

      final service = AuthService(client: mockClient);

      await service.login(email: 'test@test.com', password: '12345678');

      mockClient.close();
    });

    test('Login throws exception when server rejects request', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'status': false, 'message': 'Invalid credentials'}),
          401,
        );
      });

      final service = AuthService(client: mockClient);

      await expectLater(
        service.login(email: 'wrong@test.com', password: 'wrong'),
        throwsException,
      );
      mockClient.close();
    });
  });


group('AuthService Register Tests', () {
  test('Register succeeds with status code 201', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': true,
          'message': 'Account created successfully',
        }),
        201,
      );
    });

    final service = AuthService(client: mockClient);

    final response = await service.register(
      name: 'Test User',
      email: 'test@test.com',
      password: '12345678',
    );

    expect(response['status'], true);
    expect(response['message'], 'Account created successfully');

    mockClient.close();
  });

  test('Register sends correct request data', () async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url, Uri.parse(ApiConstants.register));

      final body = jsonDecode(request.body);

      expect(body['name'], 'Test User');
      expect(body['email'], 'test@test.com');
      expect(body['password'], '12345678');

      return http.Response(
        jsonEncode({'status': true, 'message': 'Success'}),
        200,
      );
    });

    final service = AuthService(client: mockClient);

    await service.register(
      name: 'Test User',
      email: 'test@test.com',
      password: '12345678',
    );

    mockClient.close();
  });

  test('Register throws exception when server rejects request', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': false,
          'message': 'Email already exists',
        }),
        422,
      );
    });

    final service = AuthService(client: mockClient);

    await expectLater(
      service.register(
        name: 'Test User',
        email: 'test@test.com',
        password: '12345678',
      ),
      throwsException,
    );

    mockClient.close();
  });
});


group('AuthService Update Profile Tests', () {
  test('Update profile succeeds with status code 200', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': true,
          'message': 'Profile updated successfully',
          'user': {
            'id': 17,
            'name': 'Updated User',
            'email': 'updated@test.com',
          },
        }),
        200,
      );
    });

    final service = AuthService(client: mockClient);

    final response = await service.updateProfile(
      name: 'Updated User',
      email: 'updated@test.com',
      token: 'test_token',
    );

    expect(response['status'], true);
    expect(response['message'], 'Profile updated successfully');
    expect(response['user']['name'], 'Updated User');

    mockClient.close();
  });

  test('Update profile sends correct headers and data', () async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url, Uri.parse(ApiConstants.updateProfile));
      expect(request.headers['content-type'], 'application/json');
      expect(request.headers['authorization'], 'Bearer test_token');

      final body = jsonDecode(request.body);

      expect(body['name'], 'Updated User');
      expect(body['email'], 'updated@test.com');

      return http.Response(
        jsonEncode({'status': true, 'message': 'Success'}),
        200,
      );
    });

    final service = AuthService(client: mockClient);

    await service.updateProfile(
      name: 'Updated User',
      email: 'updated@test.com',
      token: 'test_token',
    );

    mockClient.close();
  });

  test('Update profile throws exception when server rejects request', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': false,
          'message': 'Email already exists',
        }),
        409,
      );
    });

    final service = AuthService(client: mockClient);

    await expectLater(
      service.updateProfile(
        name: 'Updated User',
        email: 'existing@test.com',
        token: 'test_token',
      ),
      throwsException,
    );

    mockClient.close();
  });
});

group('AuthService Change Password Tests', () {
  test('Change password succeeds with status code 200', () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': true,
          'message': 'Password changed successfully',
        }),
        200,
      );
    });

    final service = AuthService(client: mockClient);

    final response = await service.changePassword(
      currentPassword: 'OldPassword123',
      newPassword: 'NewPassword123',
      token: 'test_token',
    );

    expect(response['status'], true);
    expect(response['message'], 'Password changed successfully');

    mockClient.close();
  });

  test('Change password sends correct headers and data', () async {
    final mockClient = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url, Uri.parse(ApiConstants.changePassword));
      expect(request.headers['content-type'], 'application/json');
      expect(request.headers['authorization'], 'Bearer test_token');

      final body = jsonDecode(request.body);

      expect(body['current_password'], 'OldPassword123');
      expect(body['new_password'], 'NewPassword123');

      return http.Response(
        jsonEncode({'status': true, 'message': 'Success'}),
        200,
      );
    });

    final service = AuthService(client: mockClient);

    await service.changePassword(
      currentPassword: 'OldPassword123',
      newPassword: 'NewPassword123',
      token: 'test_token',
    );

    mockClient.close();
  });

  test('Change password throws exception when server rejects request',
      () async {
    final mockClient = MockClient((request) async {
      return http.Response(
        jsonEncode({
          'status': false,
          'message': 'Current password is incorrect',
        }),
        400,
      );
    });

    final service = AuthService(client: mockClient);

    await expectLater(
      service.changePassword(
        currentPassword: 'WrongPassword',
        newPassword: 'NewPassword123',
        token: 'test_token',
      ),
      throwsException,
    );

    mockClient.close();
  });
});


group('AuthService Network Tests', () {
  test('Login handles network exception', () async {
    final mockClient = MockClient((request) async {
      throw http.ClientException('No internet connection');
    });

    final service = AuthService(client: mockClient);

    await expectLater(
      service.login(
        email: 'test@test.com',
        password: '12345678',
      ),
      throwsA(isA<http.ClientException>()),
    );

    mockClient.close();
  });

  test('Register handles network exception', () async {
    final mockClient = MockClient((request) async {
      throw http.ClientException('Connection failed');
    });

    final service = AuthService(client: mockClient);

    await expectLater(
      service.register(
        name: 'Test User',
        email: 'test@test.com',
        password: '12345678',
      ),
      throwsA(isA<http.ClientException>()),
    );

    mockClient.close();
  });
});



test('Login handles timeout exception', () async {
  final mockClient = MockClient((request) async {
    await Future.delayed(const Duration(seconds: 2));

    return http.Response(
      jsonEncode({'status': true, 'message': 'Success'}),
      200,
    );
  });

  final service = AuthService(
  client: mockClient,
  timeoutDuration: const Duration(milliseconds: 200),
);

  await expectLater(
    service.login(
      email: 'test@test.com',
      password: '12345678',
    ),
    throwsA(isA<TimeoutException>()),
  );

  mockClient.close();
});





}

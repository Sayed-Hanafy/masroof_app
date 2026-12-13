import 'package:flutter_test/flutter_test.dart';

import 'package:masroof_app/features/auth/data/models/user_model.dart';
import 'package:masroof_app/features/auth/data/repositories/auth_repository.dart';
import 'package:masroof_app/features/auth/data/services/auth_service.dart';
import 'package:masroof_app/features/auth/data/local/auth_local_data_source.dart';

// Fake AuthService
class FakeAuthService implements AuthService {
  Map<String, dynamic>? loginResponse;
  bool shouldThrow = false;
  Map<String, dynamic>? registerResponse;
  Map<String, dynamic>? updateProfileResponse;
  Map<String, dynamic>? changePasswordResponse;


  @override
Future<Map<String, dynamic>> changePassword({
  required String currentPassword,
  required String newPassword,
  required String token,
}) async {
  if (shouldThrow) {
    throw Exception('Network error');
  }

  return changePasswordResponse!;
}

  @override
  Future<Map<String, dynamic>> updateProfile({
    required String name,
    required String email,
    required String token,
  }) async {
    if (shouldThrow) {
      throw Exception('Network error');
    }

    return updateProfileResponse!;
  }

  @override
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (shouldThrow) {
      throw Exception('Network error');
    }

    return registerResponse!;
  }

  @override
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    if (shouldThrow) {
      throw Exception('Network error');
    }

    return loginResponse!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

// Fake AuthLocalDataSource
class FakeAuthLocalDataSource implements AuthLocalDataSource {
  UserModel? savedUser;
  String? savedToken;

  bool loggedIn = false;
  bool failTokenVerification = false;

  @override
  Future<void> saveUser(UserModel user) async {
    savedUser = user;
    loggedIn = true;
  }

  @override
  Future<void> saveToken(String token) async {
    savedToken = token;
  }

  @override
  Future<String?> getToken() async {
    if (failTokenVerification) {
      return null;
    }

    return savedToken;
  }

  @override
  UserModel? getUser() {
    return savedUser;
  }

  @override
  bool isLoggedIn() {
    return loggedIn;
  }

  @override
  Future<void> logOut() async {
    savedUser = null;
    savedToken = null;
    loggedIn = false;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

void main() {
  group('AuthRepository Login Tests', () {
    late FakeAuthService fakeAuthService;
    late FakeAuthLocalDataSource fakeLocalDataSource;
    late AuthRepository authRepository;

    setUp(() {
      fakeAuthService = FakeAuthService();
      fakeLocalDataSource = FakeAuthLocalDataSource();

      authRepository = AuthRepository(
        authService: fakeAuthService,
        authLocalDataSource: fakeLocalDataSource,
      );
    });

    test('يجب حفظ المستخدم و Token عند نجاح تسجيل الدخول', () async {
      fakeAuthService.loginResponse = {
        'status': true,
        'message': 'Login successful',
        'user': {'id': 1, 'name': 'Test User', 'email': 'test@email.com'},
        'token': 'test_token_123',
      };

      final response = await authRepository.login(
        email: 'test@email.com',
        password: '12345678',
      );

      expect(response.status, isTrue);
      expect(response.user?.name, 'Test User');
      expect(fakeLocalDataSource.savedUser?.id, 1);
      expect(fakeLocalDataSource.savedToken, 'test_token_123');
      expect(fakeLocalDataSource.loggedIn, isTrue);
    });

    test('يجب عدم حفظ المستخدم عند فشل تسجيل الدخول', () async {
      fakeAuthService.loginResponse = {
        'status': false,
        'message': 'Invalid email or password',
      };

      final response = await authRepository.login(
        email: 'wrong@email.com',
        password: 'wrong_password',
      );

      expect(response.status, isFalse);
      expect(fakeLocalDataSource.savedUser, isNull);
      expect(fakeLocalDataSource.savedToken, isNull);
    });

    test('يجب إصدار Exception عند غياب Token رغم نجاح تسجيل الدخول', () async {
      fakeAuthService.loginResponse = {
        'status': true,
        'message': 'Login successful',
        'user': {'id': 1, 'name': 'Test User', 'email': 'test@email.com'},
      };

      expect(
        () =>
            authRepository.login(email: 'test@email.com', password: '12345678'),
        throwsException,
      );
    });

    test('يجب إصدار Exception إذا فشل حفظ Token', () async {
      fakeAuthService.loginResponse = {
        'status': true,
        'message': 'Login successful',
        'user': {'id': 1, 'name': 'Test User', 'email': 'test@email.com'},
        'token': 'test_token_123',
      };

      fakeLocalDataSource.failTokenVerification = true;

      expect(
        () =>
            authRepository.login(email: 'test@email.com', password: '12345678'),
        throwsException,
      );
    });

    test('يجب تمرير الاستثناء عند فشل AuthService', () async {
      fakeAuthService.shouldThrow = true;

      expect(
        () =>
            authRepository.login(email: 'test@email.com', password: '12345678'),
        throwsException,
      );
    });

    group('AuthRepository Register Tests', () {
      test('يجب إرجاع استجابة ناجحة عند نجاح التسجيل', () async {
        fakeAuthService.registerResponse = {
          'status': true,
          'message': 'Registration successful',
        };

        final response = await authRepository.register(
          name: 'Test User',
          email: 'test@email.com',
          password: '12345678',
        );

        expect(response.status, isTrue);
        expect(response.message, 'Registration successful');
        expect(fakeLocalDataSource.savedUser, isNull);
        expect(fakeLocalDataSource.savedToken, isNull);
      });

      test('يجب إرجاع رسالة الخطأ عند فشل التسجيل', () async {
        fakeAuthService.registerResponse = {
          'status': false,
          'message': 'Email already exists',
        };

        final response = await authRepository.register(
          name: 'Test User',
          email: 'existing@email.com',
          password: '12345678',
        );

        expect(response.status, isFalse);
        expect(response.message, 'Email already exists');
      });

      test('يجب تمرير الاستثناء عند حدوث خطأ في AuthService', () async {
        fakeAuthService.shouldThrow = true;

        expect(
          () => authRepository.register(
            name: 'Test User',
            email: 'test@email.com',
            password: '12345678',
          ),
          throwsException,
        );
      });
    });

    group('AuthRepository UpdateProfile Tests', () {
      test('يجب حفظ بيانات المستخدم الجديدة عند نجاح التحديث', () async {
        fakeLocalDataSource.savedToken = 'test_token_123';

        fakeAuthService.updateProfileResponse = {
          'status': true,
          'message': 'Profile updated successfully',
          'user': {
            'id': 1,
            'name': 'Updated User',
            'email': 'updated@email.com',
          },
        };

        final response = await authRepository.updateProfile(
          name: 'Updated User',
          email: 'updated@email.com',
        );

        expect(response.status, isTrue);
        expect(fakeLocalDataSource.savedUser?.name, 'Updated User');
        expect(fakeLocalDataSource.savedUser?.email, 'updated@email.com');
      });

      test('يجب عدم تغيير البيانات المحلية عند فشل التحديث', () async {
        final oldUser = UserModel(
          id: 1,
          name: 'Old User',
          email: 'old@email.com',
        );

        fakeLocalDataSource.savedUser = oldUser;
        fakeLocalDataSource.savedToken = 'test_token_123';

        fakeAuthService.updateProfileResponse = {
          'status': false,
          'message': 'Email already exists',
        };

        final response = await authRepository.updateProfile(
          name: 'New User',
          email: 'existing@email.com',
        );

        expect(response.status, isFalse);
        expect(fakeLocalDataSource.savedUser?.name, 'Old User');
        expect(fakeLocalDataSource.savedUser?.email, 'old@email.com');
      });

      test('يجب إصدار Exception عند غياب Token', () async {
        expect(
          () => authRepository.updateProfile(
            name: 'Updated User',
            email: 'updated@email.com',
          ),
          throwsException,
        );
      });

      test('يجب تمرير الاستثناء عند حدوث خطأ في AuthService', () async {
        fakeLocalDataSource.savedToken = 'test_token_123';
        fakeAuthService.shouldThrow = true;

        expect(
          () => authRepository.updateProfile(
            name: 'Updated User',
            email: 'updated@email.com',
          ),
          throwsException,
        );
      });
    });

group('AuthRepository ChangePassword Tests', () {
  test('يجب إرجاع استجابة ناجحة عند تغيير كلمة المرور', () async {
    fakeLocalDataSource.savedToken = 'test_token_123';

    fakeAuthService.changePasswordResponse = {
      'status': true,
      'message': 'Password changed successfully',
    };

    final response = await authRepository.changePassword(
      currentPassword: '12345678',
      newPassword: '87654321',
    );

    expect(response.status, isTrue);
    expect(response.message, 'Password changed successfully');
  });

  test('يجب إرجاع رسالة الخطأ عند رفض تغيير كلمة المرور', () async {
    fakeLocalDataSource.savedToken = 'test_token_123';

    fakeAuthService.changePasswordResponse = {
      'status': false,
      'message': 'Current password is incorrect',
    };

    final response = await authRepository.changePassword(
      currentPassword: 'wrong_password',
      newPassword: '87654321',
    );

    expect(response.status, isFalse);
    expect(response.message, 'Current password is incorrect');
  });

  test('يجب إصدار Exception عند غياب Token', () async {
    expect(
      () => authRepository.changePassword(
        currentPassword: '12345678',
        newPassword: '87654321',
      ),
      throwsException,
    );
  });

  test('يجب تمرير الاستثناء عند حدوث خطأ في AuthService', () async {
    fakeLocalDataSource.savedToken = 'test_token_123';
    fakeAuthService.shouldThrow = true;

    expect(
      () => authRepository.changePassword(
        currentPassword: '12345678',
        newPassword: '87654321',
      ),
      throwsException,
    );
  });
});


group('AuthRepository Local Methods Tests', () {
  test('getUser should return the saved user', () {
    final user = UserModel(
      id: 1,
      name: 'Test User',
      email: 'test@example.com',
    );

    fakeLocalDataSource.savedUser = user;

    final result = authRepository.getUser();

    expect(result, isNotNull);
    expect(result!.id, 1);
    expect(result.name, 'Test User');
    expect(result.email, 'test@example.com');
  });

  test('isLoggedIn should return true when user is logged in', () {
    fakeLocalDataSource.loggedIn = true;

    expect(authRepository.isLoggedIn(), true);
  });

  test('isLoggedIn should return false when user is not logged in', () {
    fakeLocalDataSource.loggedIn = false;

    expect(authRepository.isLoggedIn(), false);
  });

  test('hasToken should return true when token exists', () async {
    fakeLocalDataSource.savedToken = 'test_token';

    final result = await authRepository.hasToken();

    expect(result, true);
  });

  test('hasToken should return false when token is null', () async {
    fakeLocalDataSource.savedToken = null;

    final result = await authRepository.hasToken();

    expect(result, false);
  });

  test('hasToken should return false when token is empty', () async {
    fakeLocalDataSource.savedToken = '';

    final result = await authRepository.hasToken();

    expect(result, false);
  });

  test('logout should call local data source logout', () async {
    await authRepository.logout();

    expect(fakeLocalDataSource.loggedIn, false);
    expect(fakeLocalDataSource.savedToken, isNull);
  });
});


  });
}

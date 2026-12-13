import 'package:flutter_test/flutter_test.dart';
import 'package:masroof_app/features/auth/data/models/auth_response_model.dart';
import 'package:masroof_app/features/auth/data/models/user_model.dart';
import 'package:masroof_app/features/auth/data/repositories/auth_repository.dart';
import 'package:masroof_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:masroof_app/features/auth/presentation/cubit/auth_state.dart';

// Fake Repository لاختبار AuthCubit دون الاتصال بالسيرفر
class FakeAuthRepository implements AuthRepository {
  AuthResponseModel? loginResponse;
  bool shouldThrow = false;
  AuthResponseModel? registerResponse;
  bool loggedIn = false;
  bool tokenExists = false;
  UserModel? savedUser;
  bool logoutCalled = false;
  bool clearLocalSessionCalled = false;
  AuthResponseModel? updateProfileResponse;
  AuthResponseModel? changePasswordResponse;

  @override
Future<void> clearLocalSession() async {
  clearLocalSessionCalled = true;
}

  @override
  Future<AuthResponseModel> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (shouldThrow) {
      throw Exception('Network error');
    }

    return changePasswordResponse!;
  }

  @override
  Future<AuthResponseModel> updateProfile({
    required String name,
    required String email,
  }) async {
    if (shouldThrow) {
      throw Exception('Network error');
    }

    return updateProfileResponse!;
  }

  @override
  bool isLoggedIn() => loggedIn;

  @override
  UserModel? getUser() => savedUser;

  @override
  Future<bool> hasToken() async => tokenExists;

  @override
  @override
  Future<void> logout() async {
    if (shouldThrow) {
      throw Exception('Network error');
    }

    logoutCalled = true;
  }

  @override
  Future<AuthResponseModel> register({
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
  Future<AuthResponseModel> login({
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

void main() {
  group('AuthCubit Login Tests', () {
    late FakeAuthRepository fakeRepository;
    late AuthCubit authCubit;

    setUp(() {
      fakeRepository = FakeAuthRepository();
      authCubit = AuthCubit(authRepository: fakeRepository);
    });

    tearDown(() async {
      await authCubit.close();
    });

    test('يجب أن ينتقل إلى authenticated عند نجاح تسجيل الدخول', () async {
      final user = UserModel(id: 1, name: 'Test User', email: 'test@email.com');

      fakeRepository.loginResponse = AuthResponseModel(
        status: true,
        message: 'Login successful',
        user: user,
        token: 'test_token',
      );

      final expectation = expectLater(
        authCubit.stream,
        emitsInOrder([
          const AuthState(status: EnumAuthStatus.loading),
          AuthState(status: EnumAuthStatus.authenticated, user: user),
        ]),
      );

      await authCubit.login(email: 'test@email.com', password: '12345678');

      await expectation;
    });

    test('يجب أن ينتقل إلى failure عند فشل تسجيل الدخول', () async {
      fakeRepository.loginResponse = AuthResponseModel(
        status: false,
        message: 'Invalid email or password',
      );

      final expectation = expectLater(
        authCubit.stream,
        emitsInOrder([
          const AuthState(status: EnumAuthStatus.loading),
          const AuthState(
            status: EnumAuthStatus.failure,
            message: 'Invalid email or password',
          ),
        ]),
      );

      await authCubit.login(
        email: 'wrong@email.com',
        password: 'wrong_password',
      );

      await expectation;
    });

    test('يجب أن ينتقل إلى failure عند حدوث استثناء', () async {
      fakeRepository.shouldThrow = true;

      final expectation = expectLater(
        authCubit.stream,
        emitsInOrder([
          const AuthState(status: EnumAuthStatus.loading),
          const AuthState(
            status: EnumAuthStatus.failure,
            message: 'Something went wrong. Please try again.',
          ),
        ]),
      );

      await authCubit.login(email: 'test@email.com', password: '12345678');

      await expectation;
    });

    group('Register Tests', () {
      test('يجب أن ينتقل إلى success عند نجاح التسجيل', () async {
        fakeRepository.registerResponse = AuthResponseModel(
          status: true,
          message: 'Registration successful',
        );

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.loading),
            const AuthState(
              status: EnumAuthStatus.success,
              message: 'Registration successful',
            ),
          ]),
        );

        await authCubit.register(
          name: 'Test User',
          email: 'test@email.com',
          password: '12345678',
        );

        await expectation;
      });

      test('يجب أن ينتقل إلى failure عند فشل التسجيل', () async {
        fakeRepository.registerResponse = AuthResponseModel(
          status: false,
          message: 'Email already exists',
        );

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.loading),
            const AuthState(
              status: EnumAuthStatus.failure,
              message: 'Email already exists',
            ),
          ]),
        );

        await authCubit.register(
          name: 'Test User',
          email: 'test@email.com',
          password: '12345678',
        );

        await expectation;
      });

      test('يجب أن ينتقل إلى failure عند حدوث استثناء', () async {
        fakeRepository.shouldThrow = true;

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.loading),
            const AuthState(
              status: EnumAuthStatus.failure,
              message: 'Something went wrong. Please try again.',
            ),
          ]),
        );

        await authCubit.register(
          name: 'Test User',
          email: 'test@email.com',
          password: '12345678',
        );

        await expectation;
      });
    });

    group('CheckAuthStatus Tests', () {
      test(
        'يجب أن تكون الحالة authenticated عند وجود مستخدم و Token',
        () async {
          final user = UserModel(
            id: 1,
            name: 'Test User',
            email: 'test@email.com',
          );

          fakeRepository.loggedIn = true;
          fakeRepository.tokenExists = true;
          fakeRepository.savedUser = user;

          final expectation = expectLater(
            authCubit.stream,
            emitsInOrder([
              const AuthState(status: EnumAuthStatus.checking),
              AuthState(status: EnumAuthStatus.authenticated, user: user),
            ]),
          );

          await authCubit.checkAuthStatus();
          await expectation;
        },
      );

      test('يجب أن تكون الحالة unauthenticated عند عدم تسجيل الدخول', () async {
        fakeRepository.loggedIn = false;

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.checking),
            const AuthState(status: EnumAuthStatus.unauthenticated),
          ]),
        );

        await authCubit.checkAuthStatus();
        await expectation;
      });

      test('يجب تنفيذ clearLocalSession عند وجود مستخدم دون Token', () async {
        final user = UserModel(
          id: 1,
          name: 'Test User',
          email: 'test@email.com',
        );

        fakeRepository.loggedIn = true;
        fakeRepository.tokenExists = false;
        fakeRepository.savedUser = user;

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.checking),
            const AuthState(status: EnumAuthStatus.unauthenticated),
          ]),
        );

        await authCubit.checkAuthStatus();
        await expectation;

        expect(fakeRepository.clearLocalSessionCalled, isTrue);
      });

      test('يجب أن تكون الحالة unauthenticated عند حدوث استثناء', () async {
        fakeRepository.shouldThrow = true;
        fakeRepository.loggedIn = true;
        fakeRepository.tokenExists = true;

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.checking),
            const AuthState(status: EnumAuthStatus.unauthenticated),
          ]),
        );

        await authCubit.checkAuthStatus();
        await expectation;
      });
    });

    group('UpdateProfile Tests', () {
      test('يجب تحديث بيانات المستخدم عند نجاح العملية', () async {
        final updatedUser = UserModel(
          id: 1,
          name: 'Updated User',
          email: 'updated@email.com',
        );

        fakeRepository.updateProfileResponse = AuthResponseModel(
          status: true,
          message: 'Profile updated successfully',
          user: updatedUser,
        );

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.loading),
            AuthState(
              status: EnumAuthStatus.authenticated,
              user: updatedUser,
              message: 'Profile updated successfully',
            ),
          ]),
        );

        await authCubit.updateProfile(
          name: 'Updated User',
          email: 'updated@email.com',
        );

        await expectation;

        expect(authCubit.state.user?.name, 'Updated User');
        expect(authCubit.state.user?.email, 'updated@email.com');
      });

      test('يجب الانتقال إلى failure عند رفض التحديث', () async {
        fakeRepository.updateProfileResponse = AuthResponseModel(
          status: false,
          message: 'Email already exists',
        );

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.loading),
            const AuthState(
              status: EnumAuthStatus.failure,
              message: 'Email already exists',
            ),
          ]),
        );

        await authCubit.updateProfile(
          name: 'Updated User',
          email: 'existing@email.com',
        );

        await expectation;
      });

      test('يجب الانتقال إلى failure عند حدوث استثناء', () async {
        fakeRepository.shouldThrow = true;

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.loading),
            const AuthState(
              status: EnumAuthStatus.failure,
              message: 'حدث خطأ أثناء تحديث بيانات المستخدم',
            ),
          ]),
        );

        await authCubit.updateProfile(
          name: 'Updated User',
          email: 'updated@email.com',
        );

        await expectation;
      });
    });

    group('Logout Tests', () {
      test('يجب الانتقال إلى unauthenticated عند نجاح تسجيل الخروج', () async {
        final user = UserModel(
          id: 1,
          name: 'Test User',
          email: 'test@email.com',
        );

        authCubit.emit(
          AuthState(status: EnumAuthStatus.authenticated, user: user),
        );

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            AuthState(status: EnumAuthStatus.loading, user: user),
            const AuthState(status: EnumAuthStatus.unauthenticated),
          ]),
        );

        await authCubit.logout();
        await expectation;

        expect(fakeRepository.logoutCalled, isTrue);
        expect(authCubit.state.user, isNull);
      });

      test(
        'يجب الانتقال إلى failure عند حدوث استثناء أثناء تسجيل الخروج',
        () async {
          fakeRepository.shouldThrow = true;

          final expectation = expectLater(
            authCubit.stream,
            emitsInOrder([
              const AuthState(status: EnumAuthStatus.loading),
              const AuthState(
                status: EnumAuthStatus.failure,
                message: 'Something went wrong. Please try again.',
              ),
            ]),
          );

          await authCubit.logout();
          await expectation;
        },
      );
    });

    group('ChangePassword Tests', () {
      test(
        'يجب الانتقال إلى authenticated عند نجاح تغيير كلمة المرور',
        () async {
          fakeRepository.changePasswordResponse = AuthResponseModel(
            status: true,
            message: 'Password changed successfully',
          );

          final expectation = expectLater(
            authCubit.stream,
            emitsInOrder([
              const AuthState(status: EnumAuthStatus.loading),
              const AuthState(
                status: EnumAuthStatus.authenticated,
                message: 'Password changed successfully',
              ),
            ]),
          );

          await authCubit.changePassword(
            currentPassword: '12345678',
            newPassword: '87654321',
          );

          await expectation;
        },
      );

      test('يجب الانتقال إلى failure عند رفض تغيير كلمة المرور', () async {
        fakeRepository.changePasswordResponse = AuthResponseModel(
          status: false,
          message: 'Current password is incorrect',
        );

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.loading),
            const AuthState(
              status: EnumAuthStatus.failure,
              message: 'Current password is incorrect',
            ),
          ]),
        );

        await authCubit.changePassword(
          currentPassword: 'wrong_password',
          newPassword: '87654321',
        );

        await expectation;
      });

      test('يجب الانتقال إلى failure عند حدوث استثناء', () async {
        fakeRepository.shouldThrow = true;

        final expectation = expectLater(
          authCubit.stream,
          emitsInOrder([
            const AuthState(status: EnumAuthStatus.loading),
            const AuthState(
              status: EnumAuthStatus.failure,
              message: 'حدث خطأ أثناء تغيير كلمة المرور',
            ),
          ]),
        );

        await authCubit.changePassword(
          currentPassword: '12345678',
          newPassword: '87654321',
        );

        await expectation;
      });
    });
  });
}

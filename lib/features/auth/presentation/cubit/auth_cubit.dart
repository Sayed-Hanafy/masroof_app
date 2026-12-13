import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:masroof_app/features/auth/data/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository authRepository;

  AuthCubit({required this.authRepository}) : super(const AuthState());

  Future<void> login({required String email, required String password}) async {
    emit(state.copyWith(status: EnumAuthStatus.loading, message: null));

    try {
      final response = await authRepository.login(
        email: email,
        password: password,
      );

      if (response.status && response.user != null) {
        emit(
          state.copyWith(
            status: EnumAuthStatus.authenticated,
            user: response.user,
            message: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: EnumAuthStatus.failure,
            message: response.message,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: EnumAuthStatus.failure,
          message: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: EnumAuthStatus.loading, message: null));

    try {
      final response = await authRepository.register(
        name: name,
        email: email,
        password: password,
      );

      if (response.status) {
        emit(
          state.copyWith(
            status: EnumAuthStatus.success,
            message: response.message,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: EnumAuthStatus.failure,
            message: response.message,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: EnumAuthStatus.failure,
          message: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  Future<void> checkAuthStatus() async {
    emit(state.copyWith(status: EnumAuthStatus.checking));

    try {
      final isLoggedIn = authRepository.isLoggedIn();

      if (!isLoggedIn) {
        emit(state.copyWith(status: EnumAuthStatus.unauthenticated));
        return;
      }

      final user = authRepository.getUser();
      final hasToken = await authRepository.hasToken();

      if (user != null && hasToken) {
        emit(
          state.copyWith(
            status: EnumAuthStatus.authenticated,
            user: user,
            message: null,
          ),
        );
      } else {
        await authRepository.clearLocalSession();

        emit(
          state.copyWith(
            status: EnumAuthStatus.unauthenticated,
            user: null,
            message: null,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: EnumAuthStatus.unauthenticated,
          user: null,
          message: null,
        ),
      );
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
  }) async {
    emit(state.copyWith(status: EnumAuthStatus.loading, message: null));

    try {
      final response = await authRepository.updateProfile(
        name: name,
        email: email,
      );

      if (response.status && response.user != null) {
        emit(
          state.copyWith(
            status: EnumAuthStatus.authenticated,
            user: response.user,
            message: response.message,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: EnumAuthStatus.failure,
            message: response.message,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: EnumAuthStatus.failure,
          message: 'حدث خطأ أثناء تحديث بيانات المستخدم',
        ),
      );
    }
  }

  Future<void> logout({String? message}) async {
    emit(state.copyWith(status: EnumAuthStatus.loading));

    try {
      await authRepository.logout();

      emit(
        state.copyWith(
          status: EnumAuthStatus.unauthenticated,
          user: null,
          message: message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: EnumAuthStatus.failure,
          message: 'Something went wrong. Please try again.',
        ),
      );
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(state.copyWith(status: EnumAuthStatus.loading, message: null));

    try {
      final response = await authRepository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      if (response.status) {
        emit(
          state.copyWith(
            status: EnumAuthStatus.authenticated,
            message: response.message,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: EnumAuthStatus.failure,
            message: response.message,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: EnumAuthStatus.failure,
          message: 'حدث خطأ أثناء تغيير كلمة المرور',
        ),
      );
    }
  }
}

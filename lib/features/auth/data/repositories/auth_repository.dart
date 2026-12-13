import 'package:masroof_app/features/auth/data/local/auth_local_data_source.dart';
import 'package:masroof_app/features/auth/data/models/auth_response_model.dart';
import 'package:masroof_app/features/auth/data/models/user_model.dart';
import 'package:masroof_app/features/auth/data/services/auth_service.dart';

class AuthRepository {
  final AuthService authService;
  final AuthLocalDataSource authLocalDataSource;

  AuthRepository({
    required this.authService,
    required this.authLocalDataSource,
  });

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    // 1. Send login request to API
    final response = await authService.login(email: email, password: password);

    // 2. Convert JSON response to AuthResponseModel
    final authResponse = AuthResponseModel.fromJson(response);

    // 3. Save user data and token if login is successful
    if (authResponse.status && authResponse.user != null) {
      // Make sure token exists
      final token = authResponse.token;

      if (token == null || token.isEmpty) {
        throw Exception('Authentication token is missing');
      }

      // Save user data in SharedPreferences
      await authLocalDataSource.saveUser(authResponse.user!);

      // Save token securely
      await authLocalDataSource.saveToken(token);
      final savedToken = await authLocalDataSource.getToken();

      if (savedToken != token) {
        throw Exception('Failed to save authentication token');
      }
    }

    // 4. Return authentication response
    return authResponse;
  }

  UserModel? getUser() {
    return authLocalDataSource.getUser();
  }

  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await authService.register(
      name: name,
      email: email,
      password: password,
    );

    final authResponse = AuthResponseModel.fromJson(response);

    return authResponse;
  }

  bool isLoggedIn() {
    return authLocalDataSource.isLoggedIn();
  }

  Future<bool> hasToken() async {
    final token = await authLocalDataSource.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    final token = await authLocalDataSource.getToken();

    if (token == null || token.isEmpty) {
      await authLocalDataSource.logOut();
      return;
    }

    final response = await authService.logout(token: token);

    if (response['status'] != true) {
      throw Exception(response['message'] ?? 'حدث خطأ أثناء تسجيل الخروج');
    }

    await authLocalDataSource.logOut();
  }

  // Clear local session only
Future<void> clearLocalSession() async {
  await authLocalDataSource.logOut();
}

  // Temporary method for testing
  Future<String?> getTokenForTesting() async {
    return await authLocalDataSource.getToken();
  }

  Future<AuthResponseModel> updateProfile({
    required String name,
    required String email,
  }) async {
    final token = await authLocalDataSource.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token is missing');
    }

    final response = await authService.updateProfile(
      name: name,
      email: email,
      token: token,
    );

    final authResponse = AuthResponseModel.fromJson(response);

    if (authResponse.status && authResponse.user != null) {
      await authLocalDataSource.saveUser(authResponse.user!);
    }

    return authResponse;
  }

  Future<AuthResponseModel> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await authLocalDataSource.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Authentication token is missing');
    }

    final response = await authService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      token: token,
    );

    return AuthResponseModel.fromJson(response);
  }
}

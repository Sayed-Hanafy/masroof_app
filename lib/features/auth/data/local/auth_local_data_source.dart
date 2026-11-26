
import 'package:masroof_app/features/auth/data/models/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';

class AuthLocalDataSource {
  final SharedPreferences preferences;
  final FlutterSecureStorage secureStorage;

  Future<String?> getTokenForTest()async{
    return  secureStorage.read(key: 'authToken');
  }


  // Test authentication token storage
Future<bool> testTokenStorage() async {
  const testToken = 'masroof_test_token_123';

  await saveToken(testToken);

  final savedToken = await getToken();

  return savedToken == testToken;
}

  AuthLocalDataSource({
    required this.preferences,
    FlutterSecureStorage? secureStorage,
  }) : secureStorage = secureStorage ?? const FlutterSecureStorage();

  // Save user data
  Future<void> saveUser(UserModel user) async {
    await preferences.setBool('isLoggedIn', true);
    await preferences.setInt('userId', user.id);
    await preferences.setString('userName', user.name);
    await preferences.setString('userEmail', user.email);
  }

  // Save authentication token securely
  Future<void> saveToken(String token) async {
    await secureStorage.write(
      key: 'authToken',
      value: token,
    );
  }

  // Get authentication token
  Future<String?> getToken() async {
    return await secureStorage.read(key: 'authToken');
  }

  // Delete authentication token
  Future<void> deleteToken() async {
    await secureStorage.delete(key: 'authToken');
  }

  // Check login status
  bool isLoggedIn() {
    return preferences.getBool('isLoggedIn') ?? false;
  }

  // Get saved user data
  UserModel? getUser() {
    final userId = preferences.getInt('userId');
    final userName = preferences.getString('userName');
    final userEmail = preferences.getString('userEmail');

    if (userId == null || userName == null || userEmail == null) {
      return null;
    }

    return UserModel(
      id: userId,
      name: userName,
      email: userEmail,
    );
  }

  // Logout
  Future<void> logOut() async {
    await preferences.remove('isLoggedIn');
    await preferences.remove('userId');
    await preferences.remove('userName');
    await preferences.remove('userEmail');

    await deleteToken();
  }



Future<String?> getTokenHashForTesting() async {
  final token = await getToken();

  if (token == null || token.isEmpty) {
    return null;
  }

  return sha256.convert(utf8.encode(token)).toString();
}
}

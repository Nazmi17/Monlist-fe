// lib/services/auth_service.dart
import '../constants/api_constants.dart';
import '../models/user.dart';
import '../models/auth_response.dart';
import 'api_service.dart';
import 'storage_service.dart';

class AuthService {
  final ApiService _apiService;
  final StorageService _storageService;

  AuthService({
    required ApiService apiService,
    required StorageService storageService,
  }) : _apiService = apiService,
       _storageService = storageService;

  // Register new user
  Future<User> register({
    required String email,
    required String username,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.register,
        body: {'email': email, 'username': username, 'password': password},
        includeAuth: false,
      );

      return User.fromJson(response['user']);
    } catch (e) {
      rethrow;
    }
  }

  // Login
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        ApiConstants.login,
        body: {'email': email, 'password': password},
        includeAuth: false,
      );

      final authResponse = AuthResponse.fromJson(response);

      // Save token and user info
      await _storageService.saveToken(authResponse.token);
      await _storageService.saveUserInfo(authResponse.user);

      // Set token in API service
      _apiService.setToken(authResponse.token);

      return authResponse;
    } catch (e) {
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    await _storageService.clearAll();
    _apiService.setToken(null);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await _storageService.getToken();
    if (token != null) {
      _apiService.setToken(token);
      return true;
    }
    return false;
  }

  // Get current user info from storage
  Future<User?> getCurrentUser() async {
    return await _storageService.getUserInfo();
  }

  // Initialize auth state (call on app start)
  Future<void> initializeAuth() async {
    final token = await _storageService.getToken();
    if (token != null) {
      _apiService.setToken(token);
    }
  }
}

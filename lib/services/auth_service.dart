import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/user_model.dart';

class AuthResult {
  final bool success;
  final UserModel? user;
  final String? errorMessage;

  const AuthResult({
    required this.success,
    this.user,
    this.errorMessage,
  });
}

class DemoAccount {
  final String username;
  final String password;
  final UserModel user;

  const DemoAccount({
    required this.username,
    required this.password,
    required this.user,
  });
}

class AuthService {
  static const String _sessionKey = 'paw_rescue_user_session';
  static const String _registeredUsersKey = 'paw_rescue_registered_users';

  static const List<DemoAccount> demoAccounts = [
    DemoAccount(
      username: 'idayati',
      password: 'password123',
      user: UserModel(
        userId: '2',
        fullName: 'Idayati Mazlan',
        username: 'idayati',
        email: 'idayati.mazlan@pawrescue.org',
        role: 'Community Rescuer',
        memberSince: 'January 2026',
        totalReports: 15,
        animalsRescued: 12,
      ),
    ),
    DemoAccount(
      username: 'ahmad',
      password: 'password123',
      user: UserModel(
        userId: '3',
        fullName: 'Ahmad Faizal',
        username: 'ahmad',
        email: 'ahmad.faizal@pawrescue.org',
        role: 'Field Volunteer',
        memberSince: 'March 2026',
        totalReports: 9,
        animalsRescued: 7,
      ),
    ),
  ];

  /// Restores the logged-in user if an active session was saved previously.
  static Future<UserModel?> getSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_sessionKey);
    if (rawJson == null || rawJson.isEmpty) return null;

    try {
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      return UserModel.fromJson(decoded);
    } catch (_) {
      await prefs.remove(_sessionKey);
      return null;
    }
  }

  /// Authenticates against the PHP + MySQL server when reachable,
  /// falling back seamlessly to built-in demo / local accounts when offline.
  static Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    final cleanUsername = username.trim().toLowerCase();

    // 1. Attempt live PHP + MySQL login
    try {
      final url = await ApiConfig.endpoint('login.php');
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': cleanUsername,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['status'] == 'success' && data['user'] != null) {
          final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
          await saveSession(user);
          return AuthResult(success: true, user: user);
        }
      } else if (response.statusCode == 401) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return AuthResult(
          success: false,
          errorMessage:
              (data['message'] ?? 'Invalid username or password.').toString(),
        );
      }
    } catch (_) {
      // Server unreachable; fall back cleanly to local demo authentication.
    }

    // 2. Offline / Demo login fallback
    for (final account in demoAccounts) {
      if (account.username.toLowerCase() == cleanUsername &&
          account.password == password) {
        await saveSession(account.user);
        return AuthResult(success: true, user: account.user);
      }
    }

    final registered = await _getRegisteredAccounts();
    for (final entry in registered) {
      final storedUsername = (entry['username'] ?? '').toString().toLowerCase();
      final storedPassword = (entry['password'] ?? '').toString();
      if (storedUsername == cleanUsername && storedPassword == password) {
        final user = UserModel.fromJson(entry);
        await saveSession(user);
        return AuthResult(success: true, user: user);
      }
    }

    return const AuthResult(
      success: false,
      errorMessage:
          'Invalid username or password. Try a demo account or create a new account.',
    );
  }

  /// Registers a new account on the PHP server if reachable, otherwise locally.
  static Future<AuthResult> registerLocalAccount({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    final cleanUsername = username.trim().toLowerCase();

    // 1. Try remote PHP + MySQL registration first
    try {
      final url = await ApiConfig.endpoint('register.php');
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'full_name': fullName.trim(),
              'username': cleanUsername,
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['status'] == 'success' && data['user'] != null) {
          final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
          await saveSession(user);
          return AuthResult(success: true, user: user);
        }
      } else if (response.statusCode == 409 || response.statusCode == 400) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return AuthResult(
          success: false,
          errorMessage: (data['message'] ?? 'Registration failed.').toString(),
        );
      }
    } catch (_) {
      // Fall back to local account registration
    }

    final existsInDemo = demoAccounts.any(
      (account) => account.username.toLowerCase() == cleanUsername,
    );
    final registered = await _getRegisteredAccounts();
    final existsInLocal = registered.any(
      (entry) =>
          (entry['username'] ?? '').toString().toLowerCase() == cleanUsername,
    );

    if (existsInDemo || existsInLocal) {
      return const AuthResult(
        success: false,
        errorMessage: 'That username is already taken. Please choose another.',
      );
    }

    final newUser = UserModel(
      userId: DateTime.now().millisecondsSinceEpoch.toString(),
      fullName: fullName.trim(),
      username: cleanUsername,
      email: email.trim(),
      role: 'Community Rescuer',
      memberSince: 'December 2026',
      totalReports: 0,
      animalsRescued: 0,
    );

    final record = {
      ...newUser.toJson(),
      'password': password,
    };
    registered.add(record);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_registeredUsersKey, jsonEncode(registered));
    await saveSession(newUser);

    return AuthResult(success: true, user: newUser);
  }

  /// Refreshes the user's live Total Reports and Animals Rescued from the server if reachable.
  static Future<UserModel> refreshUserProfile(UserModel current) async {
    try {
      final url = await ApiConfig.endpoint(
        'profile.php?username=${Uri.encodeQueryComponent(current.username)}',
      );
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        if (data['status'] == 'success' && data['user'] != null) {
          final updated =
              UserModel.fromJson(data['user'] as Map<String, dynamic>);
          await saveSession(updated);
          return updated;
        }
      }
    } catch (_) {
      // Keep current profile when offline
    }
    return current;
  }

  static Future<List<Map<String, dynamic>>> _getRegisteredAccounts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_registeredUsersKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveSession(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(user.toJson()));
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}

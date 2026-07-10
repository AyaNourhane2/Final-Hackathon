import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // For Android Emulator
  static const String baseUrl = 'http://10.0.2.2:8000';

  // For iOS Simulator
  // static const String baseUrl = 'http://127.0.0.1:8000';

  // For Physical Device (replace with your IP)
  // static const String baseUrl = 'http://192.168.1.100:8000';

  static const String registerEndpoint = '$baseUrl/api/auth/register/';
  static const String loginEndpoint = '$baseUrl/api/auth/login/';
  static const String logoutEndpoint = '$baseUrl/api/auth/logout/';
  static const String userEndpoint = '$baseUrl/api/user/profile/';
  static const String currentUserEndpoint = '$baseUrl/api/user/current/'; // ✅ NOUVEAU

  // SharedPreferences keys
  static const String _tokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userRoleKey = 'user_role';
  static const String _userEmailKey = 'user_email';
  static const String _userNameKey = 'user_name';
  static const String _userDataKey = 'user_data'; // ✅ NOUVEAU

  // Save tokens and user data after login/registration
  Future<void> _saveUserData(Map<String, dynamic> user, String accessToken, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
    await prefs.setString(_userRoleKey, user['role'] ?? 'player');
    await prefs.setString(_userEmailKey, user['email'] ?? '');
    await prefs.setString(_userNameKey, user['full_name'] ?? '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}');
    await prefs.setString(_userDataKey, jsonEncode(user)); // ✅ Sauvegarder toutes les données utilisateur
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  // Get user role
  Future<String?> getUserRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userRoleKey);
  }

  // Get user email
  Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  // Get user name
  Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  // Get access token
  Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // Get full user data
  Future<Map<String, dynamic>?> getUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString(_userDataKey);
      if (userDataString != null && userDataString.isNotEmpty) {
        return jsonDecode(userDataString);
      }

      // Si pas de données en cache, les récupérer depuis l'API
      final token = await getAccessToken();
      if (token != null && token.isNotEmpty) {
        final userData = await _getUserProfile(token);
        if (userData.isNotEmpty) {
          await prefs.setString(_userDataKey, jsonEncode(userData));
          return userData;
        }
      }
      return null;
    } catch (e) {
      print('Get user data error: $e');
      return null;
    }
  }

  // Clear all user data (logout)
  Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userRoleKey);
    await prefs.remove(_userEmailKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userDataKey);
  }

  Future<Map<String, dynamic>> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String role,
    String? phone, // ✅ AJOUTÉ
  }) async {
    try {
      final Map<String, dynamic> requestBody = {
        'username': email.split('@')[0],
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'password': password,
        'password2': password,
        'role': role,
      };

      // ✅ Ajouter le téléphone si fourni
      if (phone != null && phone.isNotEmpty) {
        requestBody['phone'] = phone;
      }

      final response = await http.post(
        Uri.parse(registerEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      print('Registration Response Status: ${response.statusCode}');
      print('Registration Response Body: ${response.body}');

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final user = data['user'] ?? {};

        // Store user role
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userRoleKey, role);

        // ✅ Sauvegarder les données utilisateur
        if (user.isNotEmpty) {
          await prefs.setString(_userDataKey, jsonEncode(user));
          await prefs.setString(_userEmailKey, user['email'] ?? '');
          await prefs.setString(_userNameKey, user['full_name'] ?? '${user['first_name'] ?? ''} ${user['last_name'] ?? ''}');
        }

        return {
          'success': true,
          'data': data,
          'user': user,
          'message': 'Registration successful!',
        };
      } else {
        String errorMessage = 'Registration failed';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData is Map) {
            if (errorData.containsKey('email')) {
              errorMessage = errorData['email'].join(', ');
            } else if (errorData.containsKey('password')) {
              errorMessage = errorData['password'].join(', ');
            } else if (errorData.containsKey('non_field_errors')) {
              errorMessage = errorData['non_field_errors'].join(', ');
            } else {
              errorMessage = errorData.toString();
            }
          }
        } catch (e) {
          errorMessage = 'Server error: ${response.statusCode}';
        }
        return {
          'success': false,
          'error': errorMessage,
        };
      }
    } catch (e) {
      print('Registration Error: $e');
      return {
        'success': false,
        'error': 'Connection error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse(loginEndpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      print('Login Response Status: ${response.statusCode}');
      print('Login Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String? accessToken = data.containsKey('access') ? data['access'] : null;
        String? refreshToken = data.containsKey('refresh') ? data['refresh'] : null;

        Map<String, dynamic> user = {};
        if (data.containsKey('user')) {
          user = data['user'];
        } else if (accessToken != null) {
          user = await _getUserProfile(accessToken);
        }

        // Save user data and tokens
        if (accessToken != null && refreshToken != null) {
          await _saveUserData(user, accessToken, refreshToken);
        }

        return {
          'success': true,
          'user': user,
          'access_token': accessToken,
          'refresh_token': refreshToken,
        };
      } else {
        String errorMessage = 'Invalid credentials';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData is Map && errorData.containsKey('non_field_errors')) {
            errorMessage = errorData['non_field_errors'].join(', ');
          } else if (errorData is Map && errorData.containsKey('detail')) {
            errorMessage = errorData['detail'];
          }
        } catch (e) {
          errorMessage = 'Login failed';
        }
        return {
          'success': false,
          'error': errorMessage,
        };
      }
    } catch (e) {
      print('Login Error: $e');
      return {
        'success': false,
        'error': 'Connection error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> _getUserProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse(userEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return {};
    } catch (e) {
      print('Get user profile error: $e');
      return {};
    }
  }

  // ✅ NOUVEAU: Récupérer les données utilisateur depuis l'API
  Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final token = await getAccessToken();
      if (token == null || token.isEmpty) {
        print('❌ Pas de token disponible');
        return null;
      }

      final response = await http.get(
        Uri.parse(currentUserEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 Get current user status: ${response.statusCode}');
      print('📡 Get current user response: ${response.body}');

      if (response.statusCode == 200) {
        final userData = jsonDecode(response.body);
        // Mettre à jour le cache
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userDataKey, jsonEncode(userData));
        await prefs.setString(_userRoleKey, userData['role'] ?? 'player');
        await prefs.setString(_userEmailKey, userData['email'] ?? '');
        await prefs.setString(_userNameKey, userData['full_name'] ?? '${userData['first_name'] ?? ''} ${userData['last_name'] ?? ''}');
        return userData;
      }
      return null;
    } catch (e) {
      print('❌ Get current user error: $e');
      return null;
    }
  }

  // ✅ NOUVEAU: Mettre à jour le profil utilisateur
  Future<Map<String, dynamic>?> updateUserProfile(Map<String, dynamic> data) async {
    try {
      final token = await getAccessToken();
      if (token == null || token.isEmpty) {
        print('❌ Pas de token disponible');
        return null;
      }

      final response = await http.put(
        Uri.parse('$baseUrl/api/user/profile/update/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(data),
      );

      print('📡 Update profile status: ${response.statusCode}');
      print('📡 Update profile response: ${response.body}');

      if (response.statusCode == 200) {
        final updatedData = jsonDecode(response.body);
        // Mettre à jour le cache
        final prefs = await SharedPreferences.getInstance();
        final currentUserData = await getUserData();
        if (currentUserData != null) {
          currentUserData.addAll(data);
          await prefs.setString(_userDataKey, jsonEncode(currentUserData));
          if (data.containsKey('first_name') || data.containsKey('last_name')) {
            await prefs.setString(_userNameKey, '${data['first_name'] ?? currentUserData['first_name']} ${data['last_name'] ?? currentUserData['last_name']}');
          }
          if (data.containsKey('phone')) {
            await prefs.setString(_userEmailKey, data['phone'] ?? currentUserData['email'] ?? '');
          }
        }
        return updatedData;
      }
      return null;
    } catch (e) {
      print('❌ Update profile error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>> getCoachDashboard() async {
    try {
      final token = await getAccessToken();
      if (token == null || token.isEmpty) {
        return {
          'success': false,
          'error': 'Not authenticated',
        };
      }

      final response = await http.get(
        Uri.parse('$baseUrl/api/coach/dashboard/'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': jsonDecode(response.body),
        };
      }
      return {
        'success': false,
        'error': 'Failed to load dashboard',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Connection error: $e',
      };
    }
  }

  Future<void> logout() async {
    await clearUserData();
    print('Logging out...');
  }

  // ============================================================
  // SAUVEGARDER SESSION ADMIN
  // ============================================================
  Future<void> saveAdminSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, 'admin_session_token');
    await prefs.setString(_refreshTokenKey, 'admin_refresh_token');
    await prefs.setString(_userRoleKey, 'admin');
    await prefs.setString(_userEmailKey, 'admin@gmail.com');
    await prefs.setString(_userNameKey, 'Admin');

    final adminData = {
      'id': 999,
      'email': 'admin@gmail.com',
      'first_name': 'Admin',
      'last_name': 'HoopFlow',
      'role': 'admin',
      'phone': '',
    };
    await prefs.setString(_userDataKey, jsonEncode(adminData));
  }

  // ============================================================
  // VÉRIFIER SI L'UTILISATEUR EST ADMIN
  // ============================================================
  Future<bool> isAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString(_userRoleKey);
    return role == 'admin';
  }

  // ============================================================
  // VÉRIFIER SI L'UTILISATEUR EST COACH
  // ============================================================
  Future<bool> isCoach() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString(_userRoleKey);
    return role == 'coach';
  }

  // ============================================================
  // VÉRIFIER SI L'UTILISATEUR EST PLAYER
  // ============================================================
  Future<bool> isPlayer() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString(_userRoleKey);
    return role == 'player';
  }

  // ============================================================
  // RÉCUPÉRER LE PROFIL COMPLET DE L'UTILISATEUR (PLAYER OU COACH)
  // ============================================================
  Future<Map<String, dynamic>?> getFullProfile() async {
    try {
      final token = await getAccessToken();
      if (token == null || token.isEmpty) return null;

      final role = await getUserRole();
      String endpoint = '';

      if (role == 'player') {
        endpoint = '$baseUrl/api/user/player/profile/';
      } else if (role == 'coach') {
        endpoint = '$baseUrl/api/user/coach/profile/';
      } else {
        return await getUserData();
      }

      final response = await http.get(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('❌ Get full profile error: $e');
      return null;
    }
  }
}
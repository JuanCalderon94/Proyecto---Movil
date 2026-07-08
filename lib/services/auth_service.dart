import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../core/config.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _refreshTokenKey = 'refresh_token';

  /// Registro de usuario con Laravel backend, guarda token y datos del usuario en SharedPreferences
  Future<Map<String, dynamic>> signUp({
    required String nombre,
    required String email,
    required String password,
    required String passwordConfirm,
  }) async {
    try {
      final baseUrl = kApiBaseUrl;
      final url = Uri.parse('$baseUrl/register');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'nombre': nombre,
          'correo': email,
          'password': password,
          'password_confirmation': passwordConfirm,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint("REGISTER:");
        debugPrint(data.toString());

        // Guardar token si se retorna
        if (data['token'] != null) {
          await _saveToken(data['token']);
        }
        if (data['refresh_token'] != null) {
          await _saveRefreshToken(data['refresh_token']);
        }

        final user = data['user'] ?? {};
        // El backend puede devolver el nombre bajo distintas llaves según
        // cómo esté armado; probamos varias para no quedar en blanco.
        final displayName = user['nombre'] ?? user['name'];

        if (user is Map) {
          await _saveUser(Map<String, dynamic>.from(user));
        }

        return {
          'success': true,
          'message': data['message'] ?? 'Registro exitoso',
          'user': {
            ...Map<String, dynamic>.from(user),
            'name': displayName,
            'email': user['email'] ?? email,
          },
          'token': data['token'],
          'refresh_token': data['refresh_token'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Error en el registro',
          'errors': errorData['errors'],
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// Login con Laravel backend, guarda token y datos del usuario en SharedPreferences
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final baseUrl = kApiBaseUrl;
      final url = Uri.parse('$baseUrl/login');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'correo': email, 'password': password}),
      );

      debugPrint('LOGIN STATUS: ${response.statusCode}');
      debugPrint('LOGIN BODY: ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('LOGIN BODY: ${response.body}');

        final user = data['user'] ?? {};
        final displayName =
            user['nombre'] ??
            user['name'] ??
            '${user['nombre'] ?? ''} ${user['apellido'] ?? ''}'.trim();
        final normalizedUser = {
          if (user is Map) ...Map<String, dynamic>.from(user),
          'name': (displayName is String && displayName.isNotEmpty)
              ? displayName
              : email,
          'email': user['email'] ?? email,
        };

        // Guardar token y datos del usuario
        if (data['token'] != null) {
          await _saveToken(data['token']);
          if (user is Map) {
            await _saveUser(normalizedUser); // guarda todo en 'user_data'
            // guardado adicional por compatibilidad con UserScreen:
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('user_name', normalizedUser['name'] ?? '');
            await prefs.setString('user_email', normalizedUser['email'] ?? '');
          }

          return {
            'success': true,
            'message': data['message'] ?? 'Login exitoso',
            'user': normalizedUser,
            'token': data['token'],
          };
        }
        // Usuario inactivo
        return {
          'success': false,
          'inactive': true,
          'message': data['message'] ?? 'Usuario no verificado',
          'correo': data['correo'],
        };
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Credenciales inválidas',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// Validacion del codigo para activar la cuenta del usuario
  Future<Map<String, dynamic>> verifyCode({
    required String correo,
    required String codigo,
  }) async {
    try {
      final baseUrl = kApiBaseUrl;
      final url = Uri.parse(
        '$baseUrl/verify-code',
      ); // ajusta ruta si es necesario

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'correo': correo, 'codigo': codigo}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'success': true,
          'message': data['message'] ?? 'Cuenta verificada',
        };
      }

      final errorData = jsonDecode(response.body);
      return {
        'success': false,
        'message': errorData['message'] ?? 'Código inválido',
      };
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// Login de administrador con Laravel backend, guarda token y datos del usuario en SharedPreferences
  Future<Map<String, dynamic>> adminLogin({
    required String email,
    required String password,
  }) async {
    try {
      final baseUrl = kApiBaseUrl;
      final url = Uri.parse(
        '$baseUrl/admin/login',
      ); // ajusta la ruta si tu backend usa otra

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'correo': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        if (data['token'] != null) {
          await _saveToken(data['token']);
        }

        final user = data['user'] ?? {};
        final normalizedUser = {
          if (user is Map) ...Map<String, dynamic>.from(user),
          'email': user['correo'] ?? email,
          'name': user['nombre'] ?? email,
        };
        await _saveUser(normalizedUser);

        return {
          'success': true,
          'message': data['message'] ?? 'Login de administrador exitoso',
          'user': normalizedUser,
          'token': data['token'],
        };
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Error en el login de administrador',
      };
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// Logout the current user
  Future<void> logout() async {
    try {
      final baseUrl = kApiBaseUrl;
      final token = await getToken();

      if (token != null) {
        await http.post(
          Uri.parse('$baseUrl/logout'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      }
    } catch (e) {
      debugPrint('Error durante logout: $e');
    }

    // Limpiar datos locales en cualquier caso
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_refreshTokenKey);
  }

  /// Get the current authentication token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Get the current logged-in user data
  Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData == null) return null;
    return jsonDecode(userData);
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Save token to local storage
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Save refresh token to local storage
  Future<void> _saveRefreshToken(String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_refreshTokenKey, refreshToken);
  }

  /// Save user data to local storage
  Future<void> _saveUser(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(userData));
  }
}

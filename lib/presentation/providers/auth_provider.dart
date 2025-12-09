import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tramite_front/data/services/api_service.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Proveedor de estado para gestionar la autenticación de usuarios.
class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final _storage = const FlutterSecureStorage();

  bool _isLoading = false;
  String? _token;
  String? _username;
  bool _isGuest = true;
  bool _isInitializing = true;

  // Getters para acceder al estado
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null;
  String? get username => _username;
  bool get isGuest => _isGuest;
  bool get isInitializing => _isInitializing;

  /// Inicializa el proveedor verificando si hay una sesión guardada o crea una sesión de invitado.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = await _storage.read(key: 'token');
    _username = prefs.getString('username');

    // Inicializa ID de invitado si no existe
    if (!prefs.containsKey('guestId')) {
      await prefs.setString(
        'guestId',
        'guest_${DateTime.now().millisecondsSinceEpoch}',
      );
    }

    _isGuest = _token == null;
    _isInitializing = false;
    notifyListeners();
  }

  /// Inicia sesión con nombre de usuario y contraseña.
  Future<void> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post('/auth/login', {
        'username': username,
        'password': password,
      });

      _token = response['token'];
      _username = response['username'];
      _isGuest = false;

      final prefs = await SharedPreferences.getInstance();
      await _storage.write(key: 'token', value: _token!);
      await prefs.setString('username', _username!);

      notifyListeners();
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Registra un nuevo usuario.
  Future<void> register(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _api.post('/auth/register', {
        'username': username,
        'password': password,
      });
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Cierra la sesión del usuario actual y vuelve al modo invitado.
  Future<void> logout() async {
    _token = null;
    _username = null;
    _isGuest = true;

    final prefs = await SharedPreferences.getInstance();
    await _storage.delete(key: 'token');
    await prefs.remove('username');

    notifyListeners();
  }
}

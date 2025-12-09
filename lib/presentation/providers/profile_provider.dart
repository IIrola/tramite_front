import 'package:flutter/material.dart';
import 'package:tramite_front/data/services/api_service.dart';

/// Proveedor de estado para gestionar el perfil del usuario y sus archivos.
class ProfileProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  String? _fullName;
  String? _birthDate;
  List<Map<String, dynamic>> _files = [];
  bool _isLoading = false;

  String? get fullName => _fullName;
  String? get birthDate => _birthDate;
  List<Map<String, dynamic>> get files => _files;
  bool get isLoading => _isLoading;

  /// Carga los datos del perfil del usuario.
  Future<void> loadProfile() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.get('/user/profile');
      if (response != null) {
        _fullName = response['full_name'];
        _birthDate = response['birth_date'];
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Actualiza la información del perfil del usuario.
  Future<void> updateProfile(String name, String date) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _api.post('/user/profile', {'fullName': name, 'birthDate': date});
      _fullName = name;
      _birthDate = date;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Carga los archivos subidos por el usuario.
  Future<void> loadFiles() async {
    try {
      final response = await _api.get('/user/files');
      if (response is List) {
        _files = List<Map<String, dynamic>>.from(response);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading files: $e');
    }
  }

  /// Sube un nuevo archivo al servidor.
  Future<void> uploadFile(String filePath) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _api.postMultipart('/user/upload', filePath);
      await loadFiles(); // Recarga la lista después de subir
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

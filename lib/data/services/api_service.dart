import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Servicio encargado de gestionar las peticiones HTTP a la API backend.
class ApiService {
  static const String _baseUrl =
      'https://agentgeniadeploy258569-h6dxa4f0fjadbbd2.canadacentral-01.azurewebsites.net/api';
  final _storage = const FlutterSecureStorage();

  /// Construye las cabeceras para las peticiones, incluyendo el token de autenticación o ID de invitado.
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = await _storage.read(key: 'token');
    final guestId = prefs.getString('guestId');

    final headers = <String, String>{'Content-Type': 'application/json'};

    if (token != null) {
      headers['Authorization'] = 'Bearer $token'; // Usuario autenticado
    } else if (guestId != null) {
      headers['x-guest-session-id'] = guestId; // Usuario invitado
    }

    return headers;
  }

  /// Realiza una petición GET al endpoint especificado.
  Future<dynamic> get(String endpoint) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$_baseUrl$endpoint'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  /// Realiza una petición POST al endpoint especificado con un cuerpo JSON.
  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  /// Realiza una petición POST enviando un archivo (multipart/form-data).
  Future<dynamic> postMultipart(String endpoint, String filePath) async {
    final headers = await _getHeaders();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl$endpoint'),
    );

    request.headers.addAll(headers);
    request.files.add(await http.MultipartFile.fromPath('file', filePath));

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(responseBody);
    } else {
      throw Exception('Error ${response.statusCode}: $responseBody');
    }
  }

  /// Procesa la respuesta HTTP y maneja errores básicos.
  dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else {
      throw Exception('Error ${response.statusCode}: ${response.body}');
    }
  }
}

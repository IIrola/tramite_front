import 'package:flutter/material.dart';
import 'package:tramite_front/data/services/api_service.dart';
import 'package:tramite_front/domain/models/chat_message.dart';

/// Proveedor de estado para gestionar la lógica del chat.
class ChatProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  List<ChatMessage> get messages => _messages;
  bool get isLoading => _isLoading;

  /// Carga el historial de chat del usuario desde el servidor.
  Future<void> loadHistory() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.get('/user/history');
      if (response is List) {
        _messages.clear();
        for (var item in response) {
          _messages.add(ChatMessage.fromJson(item));
        }
      }
    } catch (e) {
      debugPrint('Error loading history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Envía un mensaje al bot y procesa la respuesta.
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    // Agrega mensaje del usuario localmente
    _messages.add(ChatMessage(content: text, role: 'user'));
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post('/chat', {'message': text});

      if (response != null) {
        final content = response['response'] ?? 'Error: No response';
        final chips = response['chips'] != null
            ? List<String>.from(response['chips'])
            : null;
        final googleMaps = response['GoogleMaps'];

        // Agrega respuesta del asistente
        _messages.add(
          ChatMessage(
            content: content,
            role: 'assistant',
            chips: chips,
            googleMaps: googleMaps,
          ),
        );
      }
    } catch (e) {
      _messages.add(ChatMessage(content: 'Error: $e', role: 'assistant'));
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Limpia la lista de mensajes actual.
  void clearChat() {
    _messages.clear();
    notifyListeners();
  }
}

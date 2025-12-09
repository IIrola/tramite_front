/// Modelo que representa un mensaje individual en el chat.
class ChatMessage {
  final String content; // Contenido del mensaje
  final String role; // Rol del remitente: 'user' o 'assistant'
  final List<String>? chips; // Sugerencias rápidas (opcional)
  final String? googleMaps; // Enlace de Google Maps (opcional)

  ChatMessage({
    required this.content,
    required this.role,
    this.chips,
    this.googleMaps,
  });

  /// Crea una instancia de ChatMessage desde un mapa JSON.
  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      content: json['content'] ?? '',
      role: json['role'] ?? 'assistant',
      chips: json['chips'] != null ? List<String>.from(json['chips']) : null,
      googleMaps: json['GoogleMaps'],
    );
  }

  /// Verifica si el mensaje fue enviado por el usuario.
  bool get isUser => role == 'user';
}

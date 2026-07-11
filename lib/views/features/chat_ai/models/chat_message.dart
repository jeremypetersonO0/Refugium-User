// lib/features/chat_ai/models/chat_message.dart
class ChatMessage {
  final String text;
  final bool isUser; // true = user, false = AI
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
// lib/features/chat_ai/chat_ai_page.dart
import 'package:flutter/material.dart';
import 'models/chat_message.dart';
import 'services/gemini_service.dart';
import 'widgets/message_bubble.dart';
import 'widgets/message_input.dart';

class ChatAIPage extends StatefulWidget {
  const ChatAIPage({super.key});

  @override
  State<ChatAIPage> createState() => _ChatAIPageState();
}

class _ChatAIPageState extends State<ChatAIPage> {
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  void _sendMessage(String text) async {
    // Tambahkan pesan user
    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
      _isLoading = true;
    });

    // Panggil Gemini API
    final aiResponse = await GeminiService.sendMessage(text);

    // Tambahkan pesan AI
    setState(() {
      _messages.add(ChatMessage(
        text: aiResponse,
        isUser: false,
        timestamp: DateTime.now(),
      ));
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A5276),
        foregroundColor: Colors.white,
        title: const Text(
          'Refugium AI',
          style: TextStyle(
            fontFamily: 'Belanosima',
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff8AAEE0), Color(0xffffffff)],
          ),
        ),
        child: Column(
          children: [
            // ========== LIST PESAN ==========
            Expanded(
              child: _messages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chat_bubble_outline,
                              size: 60,
                              color: Color(0xFF1A5276),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Mulai chat dengan Refugium AI',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Belanosima',
                              color: Color(0xFF1A5276),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tanyakan tentang keamanan digital, pelecehan, atau bullying',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'AnticDidone',
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        return MessageBubble(
                          message: _messages[index],
                        );
                      },
                    ),
            ),

            // ========== LOADING INDICATOR ==========
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: Color(0xFF1A5276),
                      child: Text(
                        'AI',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF1A5276),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'AI sedang mengetik...',
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'AnticDidone',
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

            // ========== INPUT PESAN ==========
            MessageInput(onSend: _sendMessage),
          ],
        ),
      ),
    );
  }
}
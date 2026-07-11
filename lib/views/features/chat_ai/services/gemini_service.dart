import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  static final GenerativeModel _model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: dotenv.env['GEMINI_API_KEY']!,
  );

  static Future<String> sendMessage(String userMessage) async {
    try {
      final response = await _model.generateContent([
        Content.text(userMessage),
      ]);

      return response.text ?? 'Maaf, saya tidak bisa menjawab.';
    } catch (e) {
      return 'Terjadi kesalahan: $e';
    }
  }
}
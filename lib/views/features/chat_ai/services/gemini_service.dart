import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class GeminiService {
  static final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';

  // Daftar model yang akan dicoba (urutan prioritas)
  static final List<String> _modelNames = [
    'gemini-3.1-pro',
    'gemini-3.5-flash',
    'gemini-pro',        // Paling stabil
    'gemini-2.5-flash',
    'gemini-2.5-pro',
    'gemini-1.5-pro',    // Versi terbaru
    'gemini-1.5-flash',  // Versi cepat

  ];

  // ============================================================
  // KIRIM PESAN KE GEMINI
  // ============================================================
  static Future<String> sendMessage(String userMessage) async {
    // 1. Cek API Key
    if (_apiKey.isEmpty) {
      return _offlineResponse(
        userMessage,
        reason: 'API Key tidak ditemukan. Cek file .env!',
      );
    }

    // 2. Cek apakah kuota sedang habis (dari SharedPreferences)
    if (await _isQuotaExceeded()) {
      return _offlineResponse(
        userMessage,
        reason: 'Kuota API sedang habis. Gunakan mode offline.',
      );
    }

    // 3. Coba semua model satu per satu
    for (String modelName in _modelNames) {
      try {
        final url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$modelName:generateContent?key=$_apiKey',
        );

        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            "contents": [
              {
                "parts": [
                  {"text": userMessage}
                ]
              }
            ]
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final reply = data["candidates"][0]["content"]["parts"][0]["text"];
          // Berhasil, reset counter kuota
          await _resetQuotaCounter();
          return reply;
        } else if (response.statusCode == 429) {
          // Kuota habis, simpan timestamp
          await _saveQuotaExceeded();
          return _offlineResponse(
            userMessage,
            reason: 'Kuota API habis. Tunggu beberapa saat atau buat API Key baru.',
          );
        } else if (response.statusCode == 404) {
          // Model tidak ditemukan, coba model berikutnya
          print('Model $modelName tidak ditemukan (404), coba model lain...');
          continue;
        } else {
          // Error lain, coba model berikutnya
          print('Model $modelName error ${response.statusCode}: ${response.body}');
          continue;
        }
      } catch (e) {
        print('Model $modelName exception: $e');
        continue;
      }
    }

    // 4. Semua model gagal
    return _offlineResponse(
      userMessage,
      reason: 'Layanan AI sedang tidak tersedia. Coba lagi nanti.',
    );
  }

  // ============================================================
  // OFFLINE RESPONSE (FALLBACK)
  // ============================================================
  static String _offlineResponse(String message, {String reason = ''}) {
    final String lower = message.toLowerCase();

    // Deteksi kata kunci
    final List<String> bullyingKeywords = [
      'bodoh', 'tolol', 'bego', 'idiot', 'goblok', 'jelek',
      'benci', 'sampah', 'pecundang', 'anjing', 'babi', 'asu'
    ];
    bool isBullying = bullyingKeywords.any((kata) => lower.contains(kata));

    final List<String> pelecehanKeywords = [
      'seks', 'bugil', 'telanjang', 'cabul', 'pelecehan',
      'sentuh', 'rayu', 'porno', 'mesum', 'nudes'
    ];
    bool isPelecehan = pelecehanKeywords.any((kata) => lower.contains(kata));

    final List<String> ancamanKeywords = [
      'mati', 'bunuh', 'habisi', 'bacok', 'tusuk', 'awas',
      'kill', 'bunuh diri'
    ];
    bool isAncaman = ancamanKeywords.any((kata) => lower.contains(kata));

    final List<String> phishingKeywords = [
      'klik link', 'password', 'otp', 'login', 'verifikasi',
      'hadiah', 'gratis', 'voucher', 'transfer', 'rekening'
    ];
    bool isPhishing = phishingKeywords.any((kata) => lower.contains(kata));

    String response = '🤖 **AI Refugium (Mode Offline)**\n\n';

    if (reason.isNotEmpty) {
      response += '📌 *$reason*\n\n';
    }

    if (isBullying) {
      response += '⚠️ **Pesan ini terindikasi BULLYING!**\n\n'
          '📌 Jangan balas dengan emosi.\n'
          '📌 Simpan screenshot sebagai bukti.\n'
          '📌 Blokir akun pelaku.\n'
          '📌 Laporkan ke guru, orang tua, atau melalui fitur Lapor di Refugium.\n\n'
          'Kamu tidak sendirian, ada orang yang peduli padamu. ❤️';
    } else if (isPelecehan) {
      response += '⚠️ **Pesan ini terindikasi PELECEHAN!**\n\n'
          '📌 Jangan melanjutkan percakapan.\n'
          '📌 Simpan semua bukti.\n'
          '📌 Blokir pelaku.\n'
          '📌 Laporkan ke Refugium atau pihak berwenang.\n\n'
          'Kamu berhak merasa aman. 🤗';
    } else if (isAncaman) {
      response += '⚠️ **Pesan ini terindikasi ANCAMAN!**\n\n'
          '📌 Jangan dianggap enteng.\n'
          '📌 Simpan semua bukti.\n'
          '📌 Segera laporkan ke orang tua/guru.\n'
          '📌 Jika darurat, hubungi polisi (110).\n\n'
          'Keselamatanmu adalah yang utama! 🛡️';
    } else if (isPhishing) {
      response += '⚠️ **Pesan ini terindikasi PHISHING!**\n\n'
          '📌 JANGAN KLIK tautan apapun.\n'
          '📌 Jangan berikan OTP/password.\n'
          '📌 Laporkan sebagai spam.\n'
          '📌 Aktifkan autentikasi dua faktor.\n\n'
          'Hati-hati dengan modus penipuan digital! 🎣';
    } else {
      response += '✅ **Pesan ini tergolong AMAN.**\n\n'
          '📌 Tidak terdeteksi kata-kata berbahaya.\n'
          '📌 Tetap waspada dan jangan bagikan data pribadi.\n\n'
          'Terus jaga keamanan digitalmu! 😊';
    }

    if (reason.contains('kuota') || reason.contains('429')) {
      response += '\n\n💡 *Tips: Buat API Key baru di https://ai.dev untuk mendapatkan kuota gratis.*';
    }

    return response;
  }

  // ============================================================
  // CEK APAKAH KUOTA SEDANG HABIS
  // ============================================================
  static Future<bool> _isQuotaExceeded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastError = prefs.getInt('gemini_quota_error_time') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - lastError < 5 * 60 * 1000) return true;
      return false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _saveQuotaExceeded() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('gemini_quota_error_time', DateTime.now().millisecondsSinceEpoch);
    } catch (_) {}
  }

  static Future<void> _resetQuotaCounter() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('gemini_quota_error_time');
    } catch (_) {}
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/surah_info.dart';

class AyahAudio {
  final int numberInSurah;
  final String text;
  final String audioUrl;

  AyahAudio({
    required this.numberInSurah,
    required this.text,
    required this.audioUrl,
  });
}

class QuranApiService {
  static Future<List<AyahAudio>> fetchSurahAyahs(
    int surahNumber,
    String edition,
  ) async {
    final uri = Uri.parse(
      'https://api.alquran.cloud/v1/surah/$surahNumber/$edition',
    );
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('تعذر تحميل السورة');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final ayahs = (data['data']['ayahs'] as List<dynamic>);
    return ayahs.map((a) {
      return AyahAudio(
        numberInSurah: a['numberInSurah'] as int,
        text: a['text'] as String,
        audioUrl: a['audio'] as String,
      );
    }).toList();
  }

  /// يجلب رابط السورة كاملة من API mp3quran.net إن توفر القارئ، أو يعود لـ CDN alquran.cloud
  static Future<String> resolveFullSurahAudioUrl(
    int surahNumber,
    ReciterInfo reciter,
  ) async {
    final padded = surahNumber.toString().padLeft(3, '0');
    try {
      final uri = Uri.parse('https://mp3quran.net/api/v3/reciters?language=ar');
      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final reciters = json['reciters'] as List<dynamic>? ?? [];
        for (final r in reciters) {
          final name = (r['name'] ?? '').toString();
          if (name.contains(reciter.mp3QuranSearchName)) {
            final moshaf = (r['moshaf'] as List<dynamic>?)?.firstOrNull;
            if (moshaf != null && moshaf['server'] != null) {
              final server = moshaf['server'].toString();
              return '$server$padded.mp3';
            }
          }
        }
      }
    } catch (_) {
      // Fallback below
    }
    return 'https://cdn.islamic.network/quran/audio-surah/128/${reciter.alquranEdition}/$surahNumber.mp3';
  }
}

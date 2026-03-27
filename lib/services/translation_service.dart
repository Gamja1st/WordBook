import 'dart:convert';
import 'package:http/http.dart' as http;

class TranslationService {
  /// Translates [text] from English to Korean using Google Translate unofficial API.
  Future<String> translateToKorean(String text) async {
    final uri = Uri.parse(
      'https://translate.googleapis.com/translate_a/single'
      '?client=gtx&sl=en&tl=ko&dt=t&q=${Uri.encodeComponent(text)}',
    );

    final response = await http.get(
      uri,
      headers: {
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      // Response structure: [[[translated, original, ...], ...], ...]
      final buffer = StringBuffer();
      for (final segment in data[0]) {
        if (segment[0] != null) buffer.write(segment[0]);
      }
      return buffer.toString();
    } else {
      throw Exception('번역 실패 (${response.statusCode})');
    }
  }
}

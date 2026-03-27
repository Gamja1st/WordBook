import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/dictionary_entry.dart';

class DictionaryService {
  static const _baseUrl = 'https://api.dictionaryapi.dev/api/v2/entries/en';

  Future<List<DictionaryEntry>> lookup(String word) async {
    final uri = Uri.parse('$_baseUrl/${Uri.encodeComponent(word.trim())}');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => DictionaryEntry.fromJson(e)).toList();
    } else if (response.statusCode == 404) {
      throw Exception('단어를 찾을 수 없습니다: $word');
    } else {
      throw Exception('사전 검색 실패 (${response.statusCode})');
    }
  }
}

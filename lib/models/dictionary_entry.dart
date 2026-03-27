class DictionaryEntry {
  final String word;
  final String? phonetic;
  final List<Meaning> meanings;

  DictionaryEntry({required this.word, this.phonetic, required this.meanings});

  factory DictionaryEntry.fromJson(Map<String, dynamic> json) {
    final meanings = (json['meanings'] as List<dynamic>)
        .map((m) => Meaning.fromJson(m))
        .toList();
    return DictionaryEntry(
      word: json['word'] as String,
      phonetic: json['phonetic'] as String?,
      meanings: meanings,
    );
  }
}

class Meaning {
  final String partOfSpeech;
  final List<Definition> definitions;

  Meaning({required this.partOfSpeech, required this.definitions});

  factory Meaning.fromJson(Map<String, dynamic> json) {
    final defs = (json['definitions'] as List<dynamic>)
        .take(3)
        .map((d) => Definition.fromJson(d))
        .toList();
    return Meaning(
      partOfSpeech: json['partOfSpeech'] as String,
      definitions: defs,
    );
  }
}

class Definition {
  final String definition;
  final String? example;

  Definition({required this.definition, this.example});

  factory Definition.fromJson(Map<String, dynamic> json) {
    return Definition(
      definition: json['definition'] as String,
      example: json['example'] as String?,
    );
  }
}

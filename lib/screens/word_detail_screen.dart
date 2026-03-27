import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/dictionary_entry.dart';
import '../services/translation_service.dart';
import '../services/settings_service.dart';
import '../db/database_helper.dart';

class WordDetailScreen extends StatefulWidget {
  final String word;
  final List<DictionaryEntry> entries;

  const WordDetailScreen({
    super.key,
    required this.word,
    required this.entries,
  });

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  final _translationService = TranslationService();
  final _settingsService = SettingsService();
  final _db = DatabaseHelper.instance;
  final _summaryController = TextEditingController();

  // Map<definitionText, translatedText?>
  final Map<String, String?> _translations = {};
  final Map<String, bool> _translating = {};

  int _searchCount = 0;
  SearchPeriod _period = SearchPeriod.lastMonth;
  bool _savingSummary = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _summaryController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final period = await _settingsService.getSearchPeriod();
    final count = await _db.getSearchCount(widget.word, period.fromDate);
    final summary = await _db.getSummary(widget.word);
    setState(() {
      _period = period;
      _searchCount = count;
      if (summary != null) _summaryController.text = summary;
    });
  }

  Future<void> _translate(String definitionText) async {
    if (_translations[definitionText] != null) {
      // Toggle off if already shown
      setState(() => _translations[definitionText] = null);
      return;
    }
    setState(() => _translating[definitionText] = true);
    try {
      final translated = await _translationService.translateToKorean(
        definitionText,
      );
      setState(() {
        _translations[definitionText] = translated;
        _translating[definitionText] = false;
      });
    } catch (e) {
      setState(() => _translating[definitionText] = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('번역 오류: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _saveSummary() async {
    final text = _summaryController.text.trim();
    if (text.isEmpty) return;
    setState(() => _savingSummary = true);
    await _db.updateSummary(widget.word, text);
    setState(() => _savingSummary = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('메모가 저장되었습니다.'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        title: Text(
          widget.word,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_period.label} · $_searchCount회',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: cs.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Phonetic
          if (widget.entries.isNotEmpty &&
              widget.entries.first.phonetic != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                widget.entries.first.phonetic!,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

          // Meanings
          for (final entry in widget.entries)
            for (final meaning in entry.meanings) ...[
              _PartOfSpeechChip(label: meaning.partOfSpeech),
              const SizedBox(height: 8),
              for (final def in meaning.definitions)
                _DefinitionCard(
                  definition: def,
                  translation: _translations[def.definition],
                  isTranslating: _translating[def.definition] ?? false,
                  onTranslate: () => _translate(def.definition),
                ),
              const SizedBox(height: 16),
            ],

          // Summary / Memo section
          const Divider(),
          const SizedBox(height: 12),
          Text(
            '나만의 요약 메모',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: cs.primary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _summaryController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: '이 단어를 어떻게 기억할지 메모해보세요...',
              filled: true,
              fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _savingSummary ? null : _saveSummary,
              icon: _savingSummary
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_rounded, size: 18),
              label: const Text('저장'),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _PartOfSpeechChip extends StatelessWidget {
  final String label;
  const _PartOfSpeechChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: cs.onSecondaryContainer,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _DefinitionCard extends StatelessWidget {
  final Definition definition;
  final String? translation;
  final bool isTranslating;
  final VoidCallback onTranslate;

  const _DefinitionCard({
    required this.definition,
    required this.translation,
    required this.isTranslating,
    required this.onTranslate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isShowing = translation != null;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    definition.definition,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 30,
                  child: isTranslating
                      ? const Padding(
                          padding: EdgeInsets.all(6),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : OutlinedButton(
                          onPressed: onTranslate,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            side: BorderSide(
                              color: isShowing ? cs.primary : cs.outlineVariant,
                            ),
                            foregroundColor: isShowing
                                ? cs.primary
                                : cs.onSurfaceVariant,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            '한글',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                ),
              ],
            ),
            if (definition.example != null) ...[
              const SizedBox(height: 4),
              Text(
                '"${definition.example}"',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
            if (isShowing) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  translation!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

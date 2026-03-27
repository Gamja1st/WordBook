import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settingsService = SettingsService();
  SearchPeriod _selectedPeriod = SearchPeriod.lastMonth;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final period = await _settingsService.getSearchPeriod();
    setState(() {
      _selectedPeriod = period;
      _loading = false;
    });
  }

  Future<void> _onChanged(SearchPeriod? value) async {
    if (value == null) return;
    await _settingsService.setSearchPeriod(value);
    setState(() => _selectedPeriod = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('설정'), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '검색 횟수 집계 기간',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    children: SearchPeriod.values.map((period) {
                      final isLast = period == SearchPeriod.values.last;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RadioListTile<SearchPeriod>(
                            title: Text(period.label),
                            value: period,
                            groupValue: _selectedPeriod,
                            activeColor: theme.colorScheme.primary,
                            onChanged: _onChanged,
                          ),
                          if (!isLast)
                            Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                              color: theme.colorScheme.outlineVariant
                                  .withValues(alpha: 0.5),
                            ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '단어 상세 화면에서 해당 기간 내 검색 횟수를 표시합니다.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
    );
  }
}

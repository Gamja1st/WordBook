import 'package:shared_preferences/shared_preferences.dart';

enum SearchPeriod {
  lastMonth,
  last6Months,
  lastYear,
  thisMonth,
  thisYear,
  allTime,
}

extension SearchPeriodExtension on SearchPeriod {
  String get label {
    switch (this) {
      case SearchPeriod.lastMonth:
        return '지난 1달';
      case SearchPeriod.last6Months:
        return '지난 6개월';
      case SearchPeriod.lastYear:
        return '지난 1년';
      case SearchPeriod.thisMonth:
        return '이번달';
      case SearchPeriod.thisYear:
        return '올해';
      case SearchPeriod.allTime:
        return '전체기간';
    }
  }

  DateTime? get fromDate {
    final now = DateTime.now();
    switch (this) {
      case SearchPeriod.lastMonth:
        return DateTime(now.year, now.month - 1, now.day);
      case SearchPeriod.last6Months:
        return DateTime(now.year, now.month - 6, now.day);
      case SearchPeriod.lastYear:
        return DateTime(now.year - 1, now.month, now.day);
      case SearchPeriod.thisMonth:
        return DateTime(now.year, now.month, 1);
      case SearchPeriod.thisYear:
        return DateTime(now.year, 1, 1);
      case SearchPeriod.allTime:
        return null;
    }
  }
}

class SettingsService {
  static const _keyPeriod = 'search_period';

  Future<SearchPeriod> getSearchPeriod() async {
    final prefs = await SharedPreferences.getInstance();
    final index = prefs.getInt(_keyPeriod) ?? SearchPeriod.lastMonth.index;
    return SearchPeriod.values[index];
  }

  Future<void> setSearchPeriod(SearchPeriod period) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyPeriod, period.index);
  }
}

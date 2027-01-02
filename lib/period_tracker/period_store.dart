import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'period_models.dart';

class PeriodStore extends ChangeNotifier {
  PeriodStore([this._prefs]);

  static const _periodDatesKey = 'period_tracker_dates_v1';
  static const _dayLogsKey = 'period_tracker_day_logs_v1';
  static const _userNameKey = 'period_tracker_user_name_v1';
  static const _cycleLengthKey = 'period_tracker_cycle_length_v1';
  static const _periodLengthKey = 'period_tracker_period_length_v1';
  static const _planningPregnancyKey = 'period_tracker_planning_pregnancy_v1';
  static const _seenOnboardingKey = 'period_tracker_seen_onboarding_v1';

  SharedPreferences? _prefs;
  bool _loaded = false;

  final Set<String> _periodDates = {};
  final Map<String, PeriodDayLog> _dayLogs = {};
  String _userName = 'Friend';
  int _averageCycleLength = 28;
  int _defaultPeriodLength = 5;
  bool _planningPregnancy = false;
  bool _hasSeenOnboarding = false;

  bool get isLoaded => _loaded;
  String get userName => _userName;
  int get averageCycleLength => _averageCycleLength;
  int get defaultPeriodLength => _defaultPeriodLength;
  bool get planningPregnancy => _planningPregnancy;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  Set<String> get periodDates => Set.unmodifiable(_periodDates);
  Map<String, PeriodDayLog> get dayLogs => Map.unmodifiable(_dayLogs);

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime parseKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static String monthName(int month) {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return names[(month - 1).clamp(0, 11)];
  }

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();

    final rawDates = _prefs!.getStringList(_periodDatesKey);
    _periodDates
      ..clear()
      ..addAll(rawDates ?? const []);

    final rawLogs = _prefs!.getString(_dayLogsKey);
    _dayLogs.clear();
    if (rawLogs != null && rawLogs.isNotEmpty) {
      final decoded = jsonDecode(rawLogs) as Map<String, dynamic>;
      decoded.forEach((key, value) {
        _dayLogs[key] = PeriodDayLog.fromJson(value as Map<String, dynamic>);
      });
    }

    _userName = _prefs!.getString(_userNameKey) ?? 'Friend';
    _averageCycleLength = _prefs!.getInt(_cycleLengthKey) ?? 28;
    _defaultPeriodLength = _prefs!.getInt(_periodLengthKey) ?? 5;
    _planningPregnancy = _prefs!.getBool(_planningPregnancyKey) ?? false;
    _hasSeenOnboarding = _prefs!.getBool(_seenOnboardingKey) ?? false;

    _loaded = true;
    notifyListeners();
  }

  bool isPeriodDay(DateTime date) => _periodDates.contains(dateKey(date));

  PeriodDayLog logForDate(DateTime date) =>
      _dayLogs[dateKey(date)] ?? const PeriodDayLog();

  bool hasLogForDate(DateTime date) {
    final log = _dayLogs[dateKey(date)];
    return log != null && !log.isEmpty;
  }

  /// Groups sorted logged period dates into contiguous ranges (cycles).
  List<PeriodRange> get periodRanges {
    if (_periodDates.isEmpty) return const [];
    final dates = _periodDates.map(parseKey).toList()..sort();
    final ranges = <PeriodRange>[];
    var start = dates.first;
    var end = dates.first;
    for (var i = 1; i < dates.length; i++) {
      final d = dates[i];
      if (d.difference(end).inDays <= 1) {
        end = d;
      } else {
        ranges.add(PeriodRange(start: start, end: end));
        start = d;
        end = d;
      }
    }
    ranges.add(PeriodRange(start: start, end: end));
    return ranges;
  }

  PeriodRange? get latestPeriodRange {
    final ranges = periodRanges;
    return ranges.isEmpty ? null : ranges.last;
  }

  /// Effective cycle length: difference between last two period starts if available.
  int get effectiveCycleLength {
    final ranges = periodRanges;
    if (ranges.length >= 2) {
      final prev = ranges[ranges.length - 2].start;
      final curr = ranges.last.start;
      final diff = curr.difference(prev).inDays;
      if (diff >= 15 && diff <= 60) return diff;
    }
    return _averageCycleLength;
  }

  /// Returns 1-based cycle day relative to the most recent period start on or before [date].
  int? cycleDayFor(DateTime date) {
    final target = dateOnly(date);
    final ranges = periodRanges;
    PeriodRange? active;
    for (final range in ranges) {
      if (!range.start.isAfter(target)) {
        active = range;
      } else {
        break;
      }
    }
    if (active == null) return null;
    return target.difference(active.start).inDays + 1;
  }

  /// Returns 1-based day inside the period range if [date] is a logged period day.
  int? periodDayNumberFor(DateTime date) {
    final target = dateOnly(date);
    for (final range in periodRanges) {
      if (!target.isBefore(range.start) && !target.isAfter(range.end)) {
        return target.difference(range.start).inDays + 1;
      }
    }
    return null;
  }

  DateTime? get nextPredictedPeriodStart {
    final latest = latestPeriodRange;
    if (latest == null) return null;
    return latest.start.add(Duration(days: effectiveCycleLength));
  }

  int? daysUntilNextPeriod(DateTime from) {
    final next = nextPredictedPeriodStart;
    if (next == null) return null;
    return next.difference(dateOnly(from)).inDays;
  }

  bool isPredictedPeriodDay(DateTime date) {
    final latest = latestPeriodRange;
    if (latest == null) return false;
    final target = dateOnly(date);
    if (isPeriodDay(target)) return false;

    final cycleLen = effectiveCycleLength;
    for (var cycle = 1; cycle <= 3; cycle++) {
      final start = latest.start.add(Duration(days: cycleLen * cycle));
      final end = start.add(Duration(days: _defaultPeriodLength - 1));
      if (!target.isBefore(start) && !target.isAfter(end)) {
        return true;
      }
    }
    return false;
  }

  bool isFertileDay(DateTime date) {
    final latest = latestPeriodRange;
    if (latest == null) return false;
    final target = dateOnly(date);
    final cycleLen = effectiveCycleLength;
    final ovulationOffset = (cycleLen - 14).clamp(8, 30);

    for (var cycle = 0; cycle <= 2; cycle++) {
      final ovulation =
          latest.start.add(Duration(days: cycleLen * cycle + ovulationOffset));
      final windowStart = ovulation.subtract(const Duration(days: 4));
      final windowEnd = ovulation.add(const Duration(days: 1));
      if (!target.isBefore(windowStart) && !target.isAfter(windowEnd)) {
        return true;
      }
    }
    return false;
  }

  bool isOvulationDay(DateTime date) {
    final latest = latestPeriodRange;
    if (latest == null) return false;
    final target = dateOnly(date);
    final cycleLen = effectiveCycleLength;
    final ovulationOffset = (cycleLen - 14).clamp(8, 30);

    for (var cycle = 0; cycle <= 2; cycle++) {
      final ovulation =
          latest.start.add(Duration(days: cycleLen * cycle + ovulationOffset));
      if (target == ovulation) return true;
    }
    return false;
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    await _prefs?.setBool(_seenOnboardingKey, true);
    notifyListeners();
  }

  Future<void> setUserName(String name) async {
    final trimmed = name.trim();
    _userName = trimmed.isEmpty ? 'Friend' : trimmed;
    await _prefs?.setString(_userNameKey, _userName);
    notifyListeners();
  }

  Future<void> setCycleSettings({
    int? averageCycleLength,
    int? defaultPeriodLength,
  }) async {
    if (averageCycleLength != null) {
      _averageCycleLength = averageCycleLength.clamp(20, 45);
      await _prefs?.setInt(_cycleLengthKey, _averageCycleLength);
    }
    if (defaultPeriodLength != null) {
      _defaultPeriodLength = defaultPeriodLength.clamp(2, 10);
      await _prefs?.setInt(_periodLengthKey, _defaultPeriodLength);
    }
    notifyListeners();
  }

  Future<void> setPlanningPregnancy(bool value) async {
    _planningPregnancy = value;
    await _prefs?.setBool(_planningPregnancyKey, value);
    notifyListeners();
  }

  Future<bool> togglePeriodDate(DateTime date) async {
    final key = dateKey(date);
    final added = _periodDates.add(key);
    if (!added) {
      _periodDates.remove(key);
    }
    await _saveDates();
    notifyListeners();
    return added;
  }

  Future<void> setPeriodRange(DateTime start, DateTime end) async {
    var s = dateOnly(start);
    var e = dateOnly(end);
    if (e.isBefore(s)) {
      final tmp = s;
      s = e;
      e = tmp;
    }
    for (var d = s; !d.isAfter(e); d = d.add(const Duration(days: 1))) {
      _periodDates.add(dateKey(d));
    }
    await _saveDates();
    notifyListeners();
  }

  Future<void> startPeriodOn(DateTime startDate, {int? days}) async {
    final len = days ?? _defaultPeriodLength;
    final start = dateOnly(startDate);
    final end = start.add(Duration(days: len - 1));
    await setPeriodRange(start, end);
  }

  Future<void> saveDayLog(DateTime date, PeriodDayLog log) async {
    final key = dateKey(date);
    if (log.isEmpty) {
      _dayLogs.remove(key);
    } else {
      _dayLogs[key] = log;
    }
    await _saveLogs();
    notifyListeners();
  }

  Future<void> _saveDates() async {
    final sorted = _periodDates.toList()..sort();
    await _prefs?.setStringList(_periodDatesKey, sorted);
  }

  Future<void> _saveLogs() async {
    final encoded = <String, dynamic>{};
    _dayLogs.forEach((key, value) {
      encoded[key] = value.toJson();
    });
    await _prefs?.setString(_dayLogsKey, jsonEncode(encoded));
  }
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stores user-selected date, time and timezone offset (by minutes).
/// Exposes a ValueNotifier to rebuild UIs when changes occur.
class TimeSettingsStore {
  TimeSettingsStore._internal();
  static final TimeSettingsStore instance = TimeSettingsStore._internal();

  final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  DateTime? _customDate; // Only date part used
  TimeOfDay? _customTime; // Only time part used
  int _timezoneOffsetMinutes = 0; // Offset from device timezone in minutes
  String _countryLabel = 'Device time';

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final dateMillis = prefs.getInt('ts_date');
    final hour = prefs.getInt('ts_hour');
    final minute = prefs.getInt('ts_minute');
    _timezoneOffsetMinutes = prefs.getInt('ts_tz_offset') ?? 0;
    _countryLabel = prefs.getString('ts_country_label') ?? 'Device time';
    if (dateMillis != null) _customDate = DateTime.fromMillisecondsSinceEpoch(dateMillis);
    if (hour != null && minute != null) _customTime = TimeOfDay(hour: hour, minute: minute);
  }

  // Derived current DateTime based on settings
  DateTime now() {
    final deviceNow = DateTime.now();
    final baseDate = _customDate != null
        ? DateTime(_customDate!.year, _customDate!.month, _customDate!.day)
        : DateTime(deviceNow.year, deviceNow.month, deviceNow.day);
    final baseTime = _customTime != null
        ? Duration(hours: _customTime!.hour, minutes: _customTime!.minute)
        : Duration(hours: deviceNow.hour, minutes: deviceNow.minute, seconds: deviceNow.second);
    final combined = baseDate.add(baseTime);
    return combined.add(Duration(minutes: _timezoneOffsetMinutes));
  }

  String get countryLabel => _countryLabel;

  Future<void> setCountryAndOffset({required String label, required int offsetMinutes}) async {
    _countryLabel = label;
    _timezoneOffsetMinutes = offsetMinutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ts_country_label', label);
    await prefs.setInt('ts_tz_offset', offsetMinutes);
    notifier.value++;
  }

  Future<void> setDate(DateTime date) async {
    _customDate = DateTime(date.year, date.month, date.day);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ts_date', _customDate!.millisecondsSinceEpoch);
    notifier.value++;
  }

  Future<void> setTime(TimeOfDay time) async {
    _customTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('ts_hour', time.hour);
    await prefs.setInt('ts_minute', time.minute);
    notifier.value++;
  }

  String formattedDate() {
    final d = now();
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const weekdays = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return '${d.day.toString().padLeft(2, '0')}\n${months[d.month-1]}\n${weekdays[d.weekday-1]}';
  }

  String formattedTimeRange() {
    final d = now();
    final start = TimeOfDay(hour: d.hour, minute: d.minute);
    final end = TimeOfDay(hour: (d.hour + 1) % 24, minute: d.minute);
    return '${_fmt(start)}-${_fmt(end)}';
  }

  String _fmt(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}







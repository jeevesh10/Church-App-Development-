import 'package:flutter/material.dart';

/// Centralized calendar event store so Calendar and Home can stay in sync.
///
/// Keys are normalized dates: DateTime(year, month, day) with no time component.
class CalendarEventStore {
  CalendarEventStore._internal();
  static final CalendarEventStore instance = CalendarEventStore._internal();

  /// Notifies listeners whenever events map changes.
  final ValueNotifier<int> notifier = ValueNotifier<int>(0);

  final Map<DateTime, List<Map<String, dynamic>>> _eventsByDate = {};

  Map<DateTime, List<Map<String, dynamic>>> get eventsByDate => _eventsByDate;

  DateTime normalize(DateTime d) => DateTime(d.year, d.month, d.day);

  void addEvent({
    required DateTime date,
    required String title,
    String? time,
    String? location,
    Color color = const Color(0xFF2E6AFE),
    String? groupCode,
    String? createdBy,
  }) {
    final key = normalize(date);
    _eventsByDate.putIfAbsent(key, () => <Map<String, dynamic>>[]);
    _eventsByDate[key]!.add({
      'title': title,
      'time': time ?? '',
      'location': location ?? '',
      'color': color,
      'groupCode': groupCode,
      'createdBy': createdBy,
    });
    notifier.value++;
  }

  void deleteEvent(DateTime date, int index) {
    final key = normalize(date);
    if (!_eventsByDate.containsKey(key)) return;
    final list = _eventsByDate[key]!;
    if (index < 0 || index >= list.length) return;
    list.removeAt(index);
    if (list.isEmpty) _eventsByDate.remove(key);
    notifier.value++;
  }

  /// Returns a flattened list of upcoming events from [fromDate] (inclusive),
  /// sorted by date ascending. Each item has keys: date (DateTime), title, time, location, color.
  List<Map<String, dynamic>> upcomingEvents({DateTime? fromDate}) {
    final today = normalize(fromDate ?? DateTime.now());
    final entries = _eventsByDate.entries
        .where((e) => !e.key.isBefore(today))
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final List<Map<String, dynamic>> flattened = [];
    for (final e in entries) {
      final date = e.key;
      for (final ev in e.value) {
        flattened.add({
          'date': date,
          ...ev,
        });
      }
    }
    return flattened;
  }

  /// Returns events visible to the user (personal + group events they're member of)
  List<Map<String, dynamic>> getVisibleEvents(String currentUser, List<String> memberGroupCodes) {
    final List<Map<String, dynamic>> visible = [];
    for (final entry in _eventsByDate.entries) {
      final date = entry.key;
      for (final event in entry.value) {
        final groupCode = event['groupCode'] as String?;
        // Personal event (no group) or group event where user is a member
        if (groupCode == null || memberGroupCodes.contains(groupCode)) {
          visible.add({'date': date, ...event});
        }
      }
    }
    return visible;
  }

  /// Returns events for a specific group
  List<Map<String, dynamic>> getGroupEvents(String groupCode) {
    final List<Map<String, dynamic>> groupEvents = [];
    for (final entry in _eventsByDate.entries) {
      final date = entry.key;
      for (final event in entry.value) {
        if (event['groupCode'] == groupCode) {
          groupEvents.add({'date': date, ...event});
        }
      }
    }
    return groupEvents;
  }
}




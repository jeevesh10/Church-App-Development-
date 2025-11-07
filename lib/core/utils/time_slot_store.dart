import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

class TimeSlotModel {
  final String id;
  final String title;
  final String description;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String status; // Active | Inactive | Pending
  final bool isRecurring;
  final String? groupCode; // If set, this time slot belongs to a group
  final String? createdBy; // User who created the time slot

  TimeSlotModel({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.isRecurring,
    this.groupCode,
    this.createdBy,
  });

  TimeSlotModel copyWith({
    String? id,
    String? title,
    String? description,
    TimeOfDay? startTime,
    TimeOfDay? endTime,
    String? status,
    bool? isRecurring,
    String? groupCode,
    String? createdBy,
  }) {
    return TimeSlotModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      isRecurring: isRecurring ?? this.isRecurring,
      groupCode: groupCode ?? this.groupCode,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}

class TimeSlotStore {
  TimeSlotStore._internal();
  static final TimeSlotStore instance = TimeSlotStore._internal();

  final ValueNotifier<int> notifier = ValueNotifier<int>(0);
  final List<TimeSlotModel> _timeSlots = [];

  List<TimeSlotModel> get timeSlots => List.unmodifiable(_timeSlots);

  void initialize() {
    if (_timeSlots.isEmpty) {
      _timeSlots.add(
        TimeSlotModel(
          id: const Uuid().v4(),
          title: 'Morning Practice',
          description: 'Worship team rehearsal',
          startTime: const TimeOfDay(hour: 9, minute: 0),
          endTime: const TimeOfDay(hour: 10, minute: 0),
          status: 'Active',
          isRecurring: true,
        ),
      );
      notifier.value++;
    }
  }

  void addTimeSlot({
    required String title,
    required String description,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required String status,
    required bool isRecurring,
    String? groupCode,
    String? createdBy,
  }) {
    _timeSlots.add(
      TimeSlotModel(
        id: const Uuid().v4(),
        title: title,
        description: description,
        startTime: startTime,
        endTime: endTime,
        status: status,
        isRecurring: isRecurring,
        groupCode: groupCode,
        createdBy: createdBy,
      ),
    );
    notifier.value++;
  }

  void updateTimeSlot({
    required String id,
    required String title,
    required String description,
    required TimeOfDay startTime,
    required TimeOfDay endTime,
    required String status,
    required bool isRecurring,
  }) {
    final index = _timeSlots.indexWhere((t) => t.id == id);
    if (index != -1) {
      _timeSlots[index] = _timeSlots[index].copyWith(
        title: title,
        description: description,
        startTime: startTime,
        endTime: endTime,
        status: status,
        isRecurring: isRecurring,
      );
      notifier.value++;
    }
  }

  void deleteTimeSlot(String id) {
    _timeSlots.removeWhere((t) => t.id == id);
    notifier.value++;
  }

  /// Returns time slots visible to the user (personal + group time slots they're member of)
  List<TimeSlotModel> getVisibleTimeSlots(String currentUser, List<String> memberGroupCodes) {
    return _timeSlots.where((slot) {
      // Personal time slot (no group)
      if (slot.groupCode == null) return true;
      // Group time slot where user is a member
      return memberGroupCodes.contains(slot.groupCode);
    }).toList();
  }

  /// Returns time slots for a specific group
  List<TimeSlotModel> getGroupTimeSlots(String groupCode) {
    return _timeSlots.where((slot) => slot.groupCode == groupCode).toList();
  }
}








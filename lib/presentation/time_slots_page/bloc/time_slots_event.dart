part of 'time_slots_bloc.dart';

abstract class TimeSlotsEvent extends Equatable {
  const TimeSlotsEvent();

  @override
  List<Object?> get props => [];
}

class TimeSlotsInitialEvent extends TimeSlotsEvent {}

class AddTimeSlotEvent extends TimeSlotsEvent {
  final String title;
  final String description;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String status;
  final bool isRecurring;

  const AddTimeSlotEvent({
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.isRecurring,
  });

  @override
  List<Object?> get props => [title, description, startTime, endTime, status, isRecurring];
}

class UpdateTimeSlotEvent extends TimeSlotsEvent {
  final String timeSlotId;
  final String title;
  final String description;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String status;
  final bool isRecurring;

  const UpdateTimeSlotEvent({
    required this.timeSlotId,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.isRecurring,
  });

  @override
  List<Object?> get props => [timeSlotId, title, description, startTime, endTime, status, isRecurring];
}

class DeleteTimeSlotEvent extends TimeSlotsEvent {
  final String timeSlotId;

  const DeleteTimeSlotEvent({required this.timeSlotId});

  @override
  List<Object> get props => [timeSlotId];
}




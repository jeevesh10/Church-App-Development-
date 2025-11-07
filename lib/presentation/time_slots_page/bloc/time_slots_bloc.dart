import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../models/time_slot_model.dart';

part 'time_slots_event.dart';
part 'time_slots_state.dart';

class TimeSlotsBloc extends Bloc<TimeSlotsEvent, TimeSlotsState> {
  TimeSlotsBloc(TimeSlotsState initialState) : super(initialState) {
    on<TimeSlotsInitialEvent>(_onInitialize);
    on<AddTimeSlotEvent>(_onAddTimeSlot);
    on<UpdateTimeSlotEvent>(_onUpdateTimeSlot);
    on<DeleteTimeSlotEvent>(_onDeleteTimeSlot);
  }

  void _onInitialize(
    TimeSlotsInitialEvent event,
    Emitter<TimeSlotsState> emit,
  ) {
    // Initialize with some sample time slots
    final sampleTimeSlots = [
      TimeSlotModel(
        id: const Uuid().v4(),
        title: 'Morning Service',
        description: 'Regular Sunday morning service',
        startTime: const TimeOfDay(hour: 9, minute: 0),
        endTime: const TimeOfDay(hour: 11, minute: 0),
        status: 'Active',
        isRecurring: true,
        createdAt: DateTime.now(),
      ),
      TimeSlotModel(
        id: const Uuid().v4(),
        title: 'Evening Prayer',
        description: 'Evening prayer session',
        startTime: const TimeOfDay(hour: 18, minute: 0),
        endTime: const TimeOfDay(hour: 19, minute: 0),
        status: 'Active',
        isRecurring: true,
        createdAt: DateTime.now(),
      ),
    ];
    emit(state.copyWith(timeSlots: sampleTimeSlots));
  }

  void _onAddTimeSlot(
    AddTimeSlotEvent event,
    Emitter<TimeSlotsState> emit,
  ) {
    final newTimeSlot = TimeSlotModel(
      id: const Uuid().v4(),
      title: event.title,
      description: event.description,
      startTime: event.startTime,
      endTime: event.endTime,
      status: event.status,
      isRecurring: event.isRecurring,
      createdAt: DateTime.now(),
    );

    final updatedTimeSlots = List<TimeSlotModel>.from(state.timeSlots)..add(newTimeSlot);
    emit(state.copyWith(timeSlots: updatedTimeSlots));
  }

  void _onUpdateTimeSlot(
    UpdateTimeSlotEvent event,
    Emitter<TimeSlotsState> emit,
  ) {
    final updatedTimeSlots = state.timeSlots.map((timeSlot) {
      if (timeSlot.id == event.timeSlotId) {
        return timeSlot.copyWith(
          title: event.title,
          description: event.description,
          startTime: event.startTime,
          endTime: event.endTime,
          status: event.status,
          isRecurring: event.isRecurring,
        );
      }
      return timeSlot;
    }).toList();

    emit(state.copyWith(timeSlots: updatedTimeSlots));
  }

  void _onDeleteTimeSlot(
    DeleteTimeSlotEvent event,
    Emitter<TimeSlotsState> emit,
  ) {
    final updatedTimeSlots = state.timeSlots.where((timeSlot) => timeSlot.id != event.timeSlotId).toList();
    emit(state.copyWith(timeSlots: updatedTimeSlots));
  }
}




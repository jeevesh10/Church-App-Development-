part of 'time_slots_bloc.dart';

class TimeSlotsState extends Equatable {
  final List<TimeSlotModel> timeSlots;
  final bool isLoading;

  const TimeSlotsState({
    this.timeSlots = const [],
    this.isLoading = false,
  });

  TimeSlotsState copyWith({
    List<TimeSlotModel>? timeSlots,
    bool? isLoading,
  }) {
    return TimeSlotsState(
      timeSlots: timeSlots ?? this.timeSlots,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object> get props => [timeSlots, isLoading];
}




part of 'activity_overview_bloc.dart';

class ActivityOverviewState extends Equatable {
  final ActivityOverviewModel? activityOverviewModelObj;
  final int selectedTabIndex;
  final int selectedBottomNavIndex;

  ActivityOverviewState({
    this.activityOverviewModelObj,
    this.selectedTabIndex = 0,
    this.selectedBottomNavIndex = 0,
  });

  @override
  List<Object?> get props => [activityOverviewModelObj, selectedTabIndex, selectedBottomNavIndex];

  ActivityOverviewState copyWith({
    ActivityOverviewModel? activityOverviewModelObj,
    int? selectedTabIndex,
    int? selectedBottomNavIndex,
  }) {
    return ActivityOverviewState(
      activityOverviewModelObj:
          activityOverviewModelObj ?? this.activityOverviewModelObj,
      selectedTabIndex: selectedTabIndex ?? this.selectedTabIndex,
      selectedBottomNavIndex: selectedBottomNavIndex ?? this.selectedBottomNavIndex,
    );
  }
}

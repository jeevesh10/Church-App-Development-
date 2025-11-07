import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_image_view.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../core/utils/time_settings_store.dart';
import '../../core/utils/calendar_event_store.dart';
import '../../core/utils/task_store.dart';
import '../../core/utils/time_slot_store.dart';
import '../../core/utils/note_store.dart';
import '../../core/utils/service_store.dart';
import '../../core/services/song_search_service.dart';
import './bloc/activity_overview_bloc.dart';
import './widgets/song_item_widget.dart';

class ActivityOverviewInitialPage extends StatelessWidget {
  const ActivityOverviewInitialPage({Key? key}) : super(key: key);

  static Widget builder(BuildContext context) {
    return ActivityOverviewInitialPage();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActivityOverviewBloc, ActivityOverviewState>(
      builder: (context, state) {
        return Scaffold(
          appBar: CustomProfileAppBar(
            profileImagePath: ImageConstant.imgEllipse1,
      username: ProfileService.instance.userEmail,
            statusText:
                'Today you have ${CalendarEventStore.instance.upcomingEvents().where((event) {
              final eventDate = event['date'] as DateTime;
              final today = DateTime.now();
              return eventDate.year == today.year &&
                  eventDate.month == today.month &&
                  eventDate.day == today.day;
            }).length} events, ${TaskStore.instance.getTodayTasks().length} tasks, ${TimeSlotStore.instance.timeSlots.length} time slots, ${NoteStore.instance.notes.length} notes',
            actionIconPath: ImageConstant.imgMoreHoriz,
            onActionTap: () {
              NavigatorService.pushNamed(AppRoutes.profilePage);
            },
            backgroundColor: appTheme.whiteCustom,
          ),
          backgroundColor: appTheme.white_A700,
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddServiceRequestDialog(context),
            backgroundColor: const Color(0xFF2E6AFE),
            child: const Icon(Icons.add, color: Colors.white),
          ),
          body: Container(
            width: double.infinity,
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(horizontal: 4.h, vertical: 4.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(top: 14.h, left: 4.h),
                        width: MediaQuery.of(context).size.width * 0.68,
                        child: Text(
                          'Overview of your activities',
                          style: TextStyleHelper.instance.headline32BoldAlmarai
                              .copyWith(height: 1.19),
                        ),
                      ),
                      Container(
                        margin: EdgeInsets.only(
                          top: 4.h,
                          left: 4.h,
                          right: 4.h,
                        ),
                        child: _buildTabBar(context),
                      ),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 4.h),
                          child: _buildTabBarView(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return BlocBuilder<ActivityOverviewBloc, ActivityOverviewState>(
      builder: (context, state) {
        return Row(
          children: [
            _buildTabItem(
              context,
              'Today',
              state.selectedTabIndex == 0,
              () => context.read<ActivityOverviewBloc>().add(
                    TabChangedEvent(tabIndex: 0),
                  ),
            ),
            _buildTabItem(
              context,
              'Tasks',
              state.selectedTabIndex == 1,
              () => context.read<ActivityOverviewBloc>().add(
                    TabChangedEvent(tabIndex: 1),
                  ),
            ),
            _buildTabItem(
              context,
              'Time',
              state.selectedTabIndex == 2,
              () => context.read<ActivityOverviewBloc>().add(
                    TabChangedEvent(tabIndex: 2),
                  ),
            ),
            _buildTabItem(
              context,
              'Notes',
              state.selectedTabIndex == 3,
              () => context.read<ActivityOverviewBloc>().add(
                    TabChangedEvent(tabIndex: 3),
                  ),
            ),
            _buildTabItem(
              context,
              'Files',
              state.selectedTabIndex == 4,
              () => context.read<ActivityOverviewBloc>().add(
                    TabChangedEvent(tabIndex: 4),
                  ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTabItem(
    BuildContext context,
    String title,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.h, vertical: 2.h),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF2E6AFE) : appTheme.transparentCustom,
          borderRadius: BorderRadius.circular(10.h),
        ),
        child: Text(
          title,
          style: TextStyleHelper.instance.body12BoldAlmarai.copyWith(
            color: isSelected ? Color(0xFFFFFFFF) : appTheme.black_900,
            height: 1.17,
          ),
        ),
      ),
    );
  }

  Widget _buildTabBarView(BuildContext context) {
    return BlocBuilder<ActivityOverviewBloc, ActivityOverviewState>(
      builder: (context, state) {
        switch (state.selectedTabIndex) {
          case 0: // Today
            return SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.only(top: 4.h),
                child: Column(
                  children: [
                    _buildMeetingEventCard(context),
                    SizedBox(height: 4.h),
                    _buildSongSearchCard(context),
                    SizedBox(height: 6.h),
                    _buildUpcomingEventsCard(context),
                  ],
                ),
              ),
            );
          case 1: // Tasks
            return _buildTasksTab(context);
          case 2: // Time
            return _buildTimeTab(context);
          case 3: // Notes
            return _buildNotesTab(context);
          case 4: // Files
            return _buildFilesTab(context);
          default:
            return SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.only(top: 4.h),
                child: Column(
                  children: [
                    _buildMeetingEventCard(context),
                    SizedBox(height: 6.h),
                    _buildSongSearchCard(context),
                  ],
                ),
              ),
            );
        }
      },
    );
  }

  // Removed High Priority card per requirements

  Widget _buildUpcomingEventsCard(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: CalendarEventStore.instance.notifier,
      builder: (context, _, __) {
        return ValueListenableBuilder<int>(
          valueListenable: ServiceStore.instance.notifier,
          builder: (context, _, __) {
            final upcomingEvents = CalendarEventStore.instance.upcomingEvents();
            final upcomingServices = ServiceStore.instance.getUpcomingServices();
            
            // Combine events and services
            final allUpcoming = [
              ...upcomingEvents,
              ...upcomingServices.map((service) => service.toCalendarEvent()),
            ];
            
            // Sort by date
            allUpcoming.sort((a, b) {
              final dateA = a['date'] as DateTime;
              final dateB = b['date'] as DateTime;
              return dateA.compareTo(dateB);
            });
            
            final todayEvents = allUpcoming.where((event) {
              final eventDate = event['date'] as DateTime;
              final today = DateTime.now();
              return eventDate.year == today.year &&
                  eventDate.month == today.month &&
                  eventDate.day == today.day;
            }).toList();

            return Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 14.h, vertical: 16.h),
              decoration: BoxDecoration(
                color: appTheme.whiteCustom,
                borderRadius: BorderRadius.circular(10.h),
                boxShadow: [
                  BoxShadow(
                    color: appTheme.blackCustom.withAlpha(26),
                    blurRadius: 4.h,
                    offset: Offset(0, 2.h),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Upcoming events of meeting',
                    style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
                      height: 1.13,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Meetings and services which are coming up',
                    style: TextStyleHelper.instance.body12RegularActor.copyWith(
                      height: 1.25,
                    ),
                  ),
                  if (todayEvents.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    ...todayEvents
                        .take(3)
                        .map((event) => _buildEventItem(event))
                        .toList(),
                  ] else if (allUpcoming.isNotEmpty) ...[
                    SizedBox(height: 12.h),
                    ...allUpcoming
                        .take(3)
                        .map((event) => _buildEventItem(event))
                        .toList(),
                  ] else ...[
                    SizedBox(height: 8.h),
                    Text(
                      'No upcoming events',
                      style: TextStyleHelper.instance.body12RegularActor.copyWith(
                        color: appTheme.blue_gray_300,
                        height: 1.25,
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEventItem(Map<String, dynamic> event) {
    final date = event['date'] as DateTime;
    final title = event['title'] as String;
    final time = event['time'] as String;
    final color = event['color'] as Color? ?? const Color(0xFF2E6AFE);

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.h),
        border: Border.all(color: color.withOpacity(0.3), width: 1.h),
      ),
      child: Row(
        children: [
          Container(
            width: 4.h,
            height: 40.h,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2.h),
            ),
          ),
          SizedBox(width: 12.h),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyleHelper.instance.body14RegularActor.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (time.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    time,
                    style: TextStyleHelper.instance.body12RegularActor.copyWith(
                      color: appTheme.blue_gray_300,
                    ),
                  ),
                ],
                SizedBox(height: 2.h),
                Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: TextStyleHelper.instance.body12RegularActor.copyWith(
                    color: appTheme.blue_gray_300,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeetingEventCard(BuildContext context) {
    final now = TimeSettingsStore.instance.now();
    final day = now.day.toString().padLeft(2, '0');
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final monthLabel = months[now.month - 1];
    final weekdayLabel = weekdays[now.weekday - 1];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Text(
              day,
              style: TextStyleHelper
                  .instance.headline24MediumAlimamaFangYuanTiVF
                  .copyWith(height: 1.21),
            ),
            SizedBox(height: 4.h),
            Text(
              monthLabel,
              style: TextStyleHelper.instance.body12SemiBoldAlimamaFangYuanTiVF
                  .copyWith(height: 1.25),
            ),
            Text(
              weekdayLabel,
              style: TextStyleHelper.instance.label10MediumAlimamaFangYuanTiVF
                  .copyWith(height: 1.3),
            ),
          ],
        ),
        SizedBox(width: 38.h),
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 6.h),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: appTheme.color330000, width: 1.h),
              ),
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            TimeSettingsStore.instance.formattedTimeRange(),
                            style: TextStyleHelper
                                .instance.label10RegularAlimamaFangYuanTiVF
                                .copyWith(height: 1.3),
                          ),
                          // Removed meeting title; only time range remains
                        ],
                      ),
                    ),
                    // Removed three-dot menu in the date section as requested
                  ],
                ),
                SizedBox(height: 14.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox.shrink(),
                    // Removed trailing participant image in date row as requested
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSongSearchCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF2E6AFE).withOpacity(0.1),
            const Color(0xFF2E6AFE).withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16.h),
        border: Border.all(
          color: const Color(0xFF2E6AFE).withOpacity(0.2),
          width: 1.h,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E6AFE).withOpacity(0.1),
            blurRadius: 10.h,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.h),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E6AFE).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.h),
                ),
                child: Icon(
                  Icons.music_note,
                  color: const Color(0xFF2E6AFE),
                  size: 20.h,
                ),
              ),
              SizedBox(width: 12.h),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Search Songs',
                      style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
                        color: const Color(0xFF2E6AFE),
                        height: 1.13,
                      ),
                    ),
                    Text(
                      'Find your favorite worship songs',
                      style: TextStyleHelper.instance.body12RegularActor.copyWith(
                        color: appTheme.blue_gray_300,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          _buildSongSearchBar(context),
        ],
      ),
    );
  }

  Widget _buildSongSearchBar(BuildContext context) {
    return _SongSearchBar();
  }

  void _showAddServiceRequestDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    String selectedService = 'Drums';
    DateTime? selectedDate = DateTime.now();
    TimeOfDay? selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Service Request'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Service Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16.h),
                DropdownButtonFormField<String>(
                  value: selectedService,
                  decoration: const InputDecoration(
                    labelText: 'Service Type',
                    border: OutlineInputBorder(),
                  ),
                  items:
                      ['Drums', 'Guitar', 'Piano', 'Vocals', 'Sound', 'Visuals']
                          .map((service) => DropdownMenuItem(
                                value: service,
                                child: Text(service),
                              ))
                          .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedService = value!;
                    });
                  },
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Additional Notes',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                SizedBox(height: 16.h),
                ListTile(
                  title: Text(selectedDate == null
                      ? 'Select Date'
                      : 'Date: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() {
                        selectedDate = date;
                      });
                    }
                  },
                ),
                ListTile(
                  title: Text(selectedTime == null
                      ? 'Select Time'
                      : 'Time: ${selectedTime!.format(context)}'),
                  trailing: const Icon(Icons.access_time),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: selectedTime ?? TimeOfDay.now(),
                    );
                    if (time != null) {
                      setState(() {
                        selectedTime = time;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a service title')),
                  );
                  return;
                }
                
                if (selectedDate != null && selectedTime != null) {
                  // Create service request
                  final serviceRequest = ServiceRequest(
                    id: const Uuid().v4(),
                    title: titleController.text.trim(),
                    serviceType: selectedService,
                    description: descriptionController.text.trim(),
                    date: selectedDate!,
                    time: selectedTime!,
                    createdAt: DateTime.now(),
                  );
                  
                  // Add to service store
                  ServiceStore.instance.addServiceRequest(serviceRequest);
                  
                  // Also add to calendar events
                  final eventDateTime = DateTime(
                    serviceRequest.date.year,
                    serviceRequest.date.month,
                    serviceRequest.date.day,
                    serviceRequest.time.hour,
                    serviceRequest.time.minute,
                  );
                  CalendarEventStore.instance.addEvent(
                    date: eventDateTime,
                    title: '${serviceRequest.serviceType} Service - ${serviceRequest.title}',
                    time: '${serviceRequest.time.hour}:${serviceRequest.time.minute.toString().padLeft(2, '0')}',
                  );
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Service request for $selectedService created successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E6AFE)),
              child: const Text('Create Request'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTasksTab(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: TaskStore.instance.notifier,
      builder: (context, _, __) {
        final tasks = TaskStore.instance.tasks;
        final stats = TaskStore.instance.getTaskStats();
        print('Home screen tasks tab rebuilding with ${tasks.length} tasks');

        return Container(
          margin: EdgeInsets.only(top: 4.h),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.h),
      decoration: BoxDecoration(
        color: appTheme.whiteCustom,
        borderRadius: BorderRadius.circular(10.h),
        boxShadow: [
          BoxShadow(
            color: appTheme.blackCustom.withAlpha(26),
            blurRadius: 4.h,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
                    Text(
                      'Quick Task Overview',
                      style:
                          TextStyleHelper.instance.title16BoldAlmarai.copyWith(
                        height: 1.13,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Manage your tasks efficiently',
                      style:
                          TextStyleHelper.instance.body12RegularActor.copyWith(
                        height: 1.25,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTaskStatCard(
                            'Total',
                            stats['total']!.toString(),
                            Icons.assignment,
                            const Color(0xFF2E6AFE),
                          ),
                        ),
                        SizedBox(width: 8.h),
                        Expanded(
                          child: _buildTaskStatCard(
                            'Completed',
                            stats['completed']!.toString(),
                            Icons.check_circle,
                            const Color(0xFF00C48C),
                          ),
                        ),
                        SizedBox(width: 8.h),
                        Expanded(
                          child: _buildTaskStatCard(
                            'Pending',
                            stats['pending']!.toString(),
                            Icons.pending,
                            const Color(0xFFFF6B6B),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: () {
                        NavigatorService.pushNamed(AppRoutes.tasksPage);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E6AFE),
                        padding: EdgeInsets.symmetric(
                            horizontal: 24.h, vertical: 12.h),
                      ),
            child: Text(
                        'Open Tasks',
                        style: TextStyleHelper.instance.body14RegularActor
                            .copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (tasks.isNotEmpty) ...[
                SizedBox(height: 16.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.h),
                  decoration: BoxDecoration(
                    color: appTheme.whiteCustom,
                    borderRadius: BorderRadius.circular(10.h),
                    boxShadow: [
                      BoxShadow(
                        color: appTheme.blackCustom.withAlpha(26),
                        blurRadius: 4.h,
                        offset: Offset(0, 2.h),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recent Tasks',
                        style: TextStyleHelper.instance.title16BoldAlmarai
                            .copyWith(
                          height: 1.13,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      ...tasks
                          .take(3)
                          .map((task) => _buildTaskPreview(task))
                          .toList(),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildTaskStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.h),
        border: Border.all(color: color.withOpacity(0.3), width: 1.h),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20.h),
          SizedBox(height: 4.h),
          Text(
            value,
              style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
              color: color,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            title,
            style: TextStyleHelper.instance.body12RegularActor.copyWith(
              color: appTheme.blue_gray_300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskPreview(TaskModel task) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.h),
      decoration: BoxDecoration(
        color: task.isCompleted
            ? const Color(0xFF00C48C).withOpacity(0.1)
            : appTheme.whiteCustom,
        borderRadius: BorderRadius.circular(8.h),
        border: Border.all(
            color: task.isCompleted
                ? const Color(0xFF00C48C).withOpacity(0.3)
                : appTheme.blue_gray_300.withOpacity(0.3),
            width: 1.h),
      ),
      child: Row(
        children: [
          Container(
            width: 20.h,
            height: 20.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: task.isCompleted
                  ? const Color(0xFF00C48C)
                  : Colors.transparent,
              border: Border.all(
                color: task.isCompleted
                    ? const Color(0xFF00C48C)
                    : appTheme.blue_gray_300,
                width: 2.h,
              ),
            ),
            child: task.isCompleted
                ? Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 12.h,
                  )
                : null,
          ),
          SizedBox(width: 12.h),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyleHelper.instance.body14RegularActor.copyWith(
                    decoration:
                        task.isCompleted ? TextDecoration.lineThrough : null,
                    color: task.isCompleted
                        ? appTheme.blue_gray_300
                        : appTheme.black_900,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (task.description.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    task.description,
                    style: TextStyleHelper.instance.body12RegularActor.copyWith(
                      color: appTheme.blue_gray_300,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeTab(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: TimeSlotStore.instance.notifier,
      builder: (context, _, __) {
        final timeSlots = TimeSlotStore.instance.timeSlots;

        return Container(
          margin: EdgeInsets.only(top: 4.h),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.h),
                decoration: BoxDecoration(
                  color: appTheme.whiteCustom,
                  borderRadius: BorderRadius.circular(10.h),
                  boxShadow: [
                    BoxShadow(
                      color: appTheme.blackCustom.withAlpha(26),
                      blurRadius: 4.h,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Time Management',
                      style:
                          TextStyleHelper.instance.title16BoldAlmarai.copyWith(
                height: 1.13,
              ),
            ),
                    SizedBox(height: 8.h),
                    Text(
                      'Schedule and manage your time slots',
                      style:
                          TextStyleHelper.instance.body12RegularActor.copyWith(
                        height: 1.25,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTimeSlotStatCard(
                            'Total',
                            timeSlots.length.toString(),
                            Icons.schedule,
                            const Color(0xFF2E6AFE),
                          ),
                        ),
                        SizedBox(width: 8.h),
                        Expanded(
                          child: _buildTimeSlotStatCard(
                            'Active',
                            timeSlots
                                .where((slot) => slot.status == 'Active')
                                .length
                                .toString(),
                            Icons.check_circle,
                            const Color(0xFF00C48C),
                          ),
                        ),
                        SizedBox(width: 8.h),
                        Expanded(
                          child: _buildTimeSlotStatCard(
                            'Recurring',
                            timeSlots
                                .where((slot) => slot.isRecurring)
                                .length
                                .toString(),
                            Icons.repeat,
                            const Color(0xFFFFA726),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: () {
                        NavigatorService.pushNamed(AppRoutes.timeSlotsPage);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E6AFE),
                        padding: EdgeInsets.symmetric(
                            horizontal: 24.h, vertical: 12.h),
                      ),
            child: Text(
                        'Open Time Slots',
                        style: TextStyleHelper.instance.body14RegularActor
                            .copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (timeSlots.isNotEmpty) ...[
                SizedBox(height: 16.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.h),
                  decoration: BoxDecoration(
                    color: appTheme.whiteCustom,
                    borderRadius: BorderRadius.circular(10.h),
                    boxShadow: [
                      BoxShadow(
                        color: appTheme.blackCustom.withAlpha(26),
                        blurRadius: 4.h,
                        offset: Offset(0, 2.h),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recent Time Slots',
                        style: TextStyleHelper.instance.title16BoldAlmarai
                            .copyWith(
                          height: 1.13,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      ...timeSlots
                          .take(3)
                          .map((slot) => _buildTimeSlotPreview(slot))
                          .toList(),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimeSlotStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.h),
        border: Border.all(color: color.withOpacity(0.3), width: 1.h),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20.h),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
              color: color,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            title,
              style: TextStyleHelper.instance.body12RegularActor.copyWith(
              color: appTheme.blue_gray_300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotPreview(TimeSlotModel slot) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.h),
      decoration: BoxDecoration(
        color: slot.status == 'Active'
            ? const Color(0xFF00C48C).withOpacity(0.1)
            : appTheme.whiteCustom,
        borderRadius: BorderRadius.circular(8.h),
        border: Border.all(
            color: slot.status == 'Active'
                ? const Color(0xFF00C48C).withOpacity(0.3)
                : appTheme.blue_gray_300.withOpacity(0.3),
            width: 1.h),
      ),
      child: Row(
        children: [
          Container(
            width: 20.h,
            height: 20.h,
            decoration: BoxDecoration(
              color: slot.status == 'Active'
                  ? const Color(0xFF00C48C)
                  : appTheme.blue_gray_300,
              borderRadius: BorderRadius.circular(4.h),
            ),
            child: Icon(
              Icons.schedule,
              color: Colors.white,
              size: 12.h,
            ),
          ),
          SizedBox(width: 12.h),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slot.title,
                  style: TextStyleHelper.instance.body14RegularActor.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '${_formatTime(slot.startTime)} - ${_formatTime(slot.endTime)}',
                  style: TextStyleHelper.instance.body12RegularActor.copyWith(
                    color: appTheme.blue_gray_300,
                  ),
                ),
                if (slot.isRecurring) ...[
                  SizedBox(height: 2.h),
                  Text(
                    'Recurring',
                    style: TextStyleHelper.instance.body12RegularActor.copyWith(
                      color: const Color(0xFFFFA726),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Widget _buildNotesTab(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: NoteStore.instance.notifier,
      builder: (context, _, __) {
        final notes = NoteStore.instance.notes;

        return Container(
          margin: EdgeInsets.only(top: 4.h),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(20.h),
                decoration: BoxDecoration(
                  color: appTheme.whiteCustom,
                  borderRadius: BorderRadius.circular(10.h),
                  boxShadow: [
                    BoxShadow(
                      color: appTheme.blackCustom.withAlpha(26),
                      blurRadius: 4.h,
                      offset: Offset(0, 2.h),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notes & Documentation',
                      style:
                          TextStyleHelper.instance.title16BoldAlmarai.copyWith(
                        height: 1.13,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Keep track of important notes and ideas',
                      style:
                          TextStyleHelper.instance.body12RegularActor.copyWith(
                height: 1.25,
              ),
            ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        Expanded(
                          child: _buildNoteStatCard(
                            'Total',
                            notes.length.toString(),
                            Icons.note,
                            const Color(0xFF2E6AFE),
                          ),
                        ),
                        SizedBox(width: 8.h),
                        Expanded(
                          child: _buildNoteStatCard(
                            'Recent',
                            notes
                                .where((note) {
                                  final now = DateTime.now();
                                  final noteDate = note.createdAt;
                                  return now.difference(noteDate).inDays <= 7;
                                })
                                .length
                                .toString(),
                            Icons.schedule,
                            const Color(0xFF00C48C),
                          ),
                        ),
                        SizedBox(width: 8.h),
                        Expanded(
                          child: _buildNoteStatCard(
                            'Categories',
                            notes
                                .map((note) => note.category)
                                .toSet()
                                .length
                                .toString(),
                            Icons.category,
                            const Color(0xFFFFA726),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: () {
                        NavigatorService.pushNamed(AppRoutes.notesPage);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E6AFE),
                        padding: EdgeInsets.symmetric(
                            horizontal: 24.h, vertical: 12.h),
                      ),
                      child: Text(
                        'Open Notes',
                        style: TextStyleHelper.instance.body14RegularActor
                            .copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (notes.isNotEmpty) ...[
                SizedBox(height: 16.h),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20.h),
                  decoration: BoxDecoration(
                    color: appTheme.whiteCustom,
                    borderRadius: BorderRadius.circular(10.h),
                    boxShadow: [
                      BoxShadow(
                        color: appTheme.blackCustom.withAlpha(26),
                        blurRadius: 4.h,
                        offset: Offset(0, 2.h),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Recent Notes',
                        style: TextStyleHelper.instance.title16BoldAlmarai
                            .copyWith(
                          height: 1.13,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      ...notes
                          .take(3)
                          .map((note) => _buildNotePreview(note))
                          .toList(),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildNoteStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(12.h),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.h),
        border: Border.all(color: color.withOpacity(0.3), width: 1.h),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20.h),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
              color: color,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            title,
            style: TextStyleHelper.instance.body12RegularActor.copyWith(
              color: appTheme.blue_gray_300,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotePreview(NoteModel note) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.h),
      decoration: BoxDecoration(
        color: appTheme.whiteCustom,
        borderRadius: BorderRadius.circular(8.h),
        border: Border.all(
            color: appTheme.blue_gray_300.withOpacity(0.3), width: 1.h),
      ),
                child: Row(
                  children: [
          Container(
            width: 20.h,
            height: 20.h,
            decoration: BoxDecoration(
              color: const Color(0xFF2E6AFE),
              borderRadius: BorderRadius.circular(4.h),
            ),
            child: Icon(
              Icons.note,
              color: Colors.white,
              size: 12.h,
            ),
          ),
          SizedBox(width: 12.h),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note.title,
                  style: TextStyleHelper.instance.body14RegularActor.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  note.content.length > 50
                      ? '${note.content.substring(0, 50)}...'
                      : note.content,
                  style: TextStyleHelper.instance.body12RegularActor.copyWith(
                    color: appTheme.blue_gray_300,
                  ),
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Text(
                      note.category,
                      style:
                          TextStyleHelper.instance.body12RegularActor.copyWith(
                        color: const Color(0xFFFFA726),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 8.h),
                    Text(
                      '•',
                      style:
                          TextStyleHelper.instance.body12RegularActor.copyWith(
                        color: appTheme.blue_gray_300,
                      ),
                    ),
                    SizedBox(width: 8.h),
                    Text(
                      _formatDate(note.createdAt),
                      style:
                          TextStyleHelper.instance.body12RegularActor.copyWith(
                        color: appTheme.blue_gray_300,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '$difference days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Widget _buildFilesTab(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 4.h),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20.h),
            decoration: BoxDecoration(
              color: appTheme.whiteCustom,
              borderRadius: BorderRadius.circular(10.h),
              boxShadow: [
                BoxShadow(
                  color: appTheme.blackCustom.withAlpha(26),
                  blurRadius: 4.h,
                  offset: Offset(0, 2.h),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Files & Documents',
                  style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
                    height: 1.13,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Manage your files and documents',
                  style: TextStyleHelper.instance.body12RegularActor.copyWith(
                    height: 1.25,
                  ),
                ),
                SizedBox(height: 16.h),
                ElevatedButton(
                  onPressed: () {
                    NavigatorService.pushNamed(AppRoutes.filesPage);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E6AFE),
                    padding:
                        EdgeInsets.symmetric(horizontal: 24.h, vertical: 12.h),
                  ),
                  child: Text(
                    'Open Files',
                    style: TextStyleHelper.instance.body14RegularActor.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SongSearchBar extends StatefulWidget {
  @override
  _SongSearchBarState createState() => _SongSearchBarState();
}

class _SongSearchBarState extends State<_SongSearchBar> {
  String searchQuery = '';
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.h),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8.h,
                offset: Offset(0, 2.h),
              ),
            ],
          ),
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'Search for worship songs...',
              hintStyle: TextStyleHelper.instance.body14RegularActor.copyWith(
                color: appTheme.blue_gray_300,
              ),
              prefixIcon: Container(
                padding: EdgeInsets.all(12.h),
                child: Icon(
                  Icons.search, 
                  color: const Color(0xFF2E6AFE),
                  size: 20.h,
                ),
              ),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.clear, 
                        color: appTheme.blue_gray_300,
                        size: 20.h,
                      ),
                      onPressed: () {
                        setState(() {
                          searchQuery = '';
                          _controller.clear();
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.h),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.h),
                borderSide: BorderSide(
                  color: const Color(0xFF2E6AFE),
                  width: 2.h,
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.h,
                vertical: 16.h,
              ),
            ),
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
          ),
        ),
        SizedBox(height: 16.h),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: searchQuery.isNotEmpty 
                ? () => _searchSongs(context, searchQuery)
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: searchQuery.isNotEmpty 
                  ? const Color(0xFF2E6AFE)
                  : appTheme.blue_gray_300,
              padding: EdgeInsets.symmetric(horizontal: 32.h, vertical: 16.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.h),
              ),
              elevation: searchQuery.isNotEmpty ? 4 : 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search,
                  color: Colors.white,
                  size: 20.h,
                ),
                SizedBox(width: 8.h),
                Text(
                  'Search Songs',
                  style: TextStyleHelper.instance.body14RegularActor.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _searchSongs(BuildContext context, String query) async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Search for songs using the API
      final searchTerm = query.isEmpty ? 'worship songs' : query;
      final results = await SongSearchService.searchSongs(searchTerm);
      
      // Close loading dialog
      Navigator.of(context).pop();
      
      // Show results
      if (results.isNotEmpty) {
        _showSongResults(context, results);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No songs found')),
        );
      }
    } catch (e) {
      // Close loading dialog if it's open
      Navigator.of(context).pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error searching songs: $e')),
      );
    }
  }

  void _showSongResults(BuildContext context, List<SongResult> songs) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Results'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: songs.length,
            itemBuilder: (context, index) {
              final song = songs[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: song.imageUrl.isNotEmpty 
                      ? NetworkImage(song.imageUrl) 
                      : null,
                  child: song.imageUrl.isEmpty 
                      ? const Icon(Icons.music_note) 
                      : null,
                ),
                title: Text(song.name),
                subtitle: Text(song.artist),
                onTap: () {
                  Navigator.pop(context);
                  _showSongDetails(context, song);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSongDetails(BuildContext context, SongResult song) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(song.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Artist: ${song.artist}'),
            Text('Album: ${song.album}'),
            Text('Duration: ${_formatDuration(song.duration)}'),
            if (song.previewUrl.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Preview available'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int milliseconds) {
    final duration = Duration(milliseconds: milliseconds);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

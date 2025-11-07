import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import '../../core/utils/time_slot_store.dart';

class TimeSlotsPage extends StatefulWidget {
  const TimeSlotsPage({Key? key}) : super(key: key);

  static Widget builder(BuildContext context) {
    return const TimeSlotsPage();
  }

  @override
  State<TimeSlotsPage> createState() => _TimeSlotsPageState();
}

class _TimeSlotsPageState extends State<TimeSlotsPage> {
  @override
  void initState() {
    super.initState();
    TimeSlotStore.instance.initialize();
    TimeSlotStore.instance.notifier.addListener(_onChanged);
  }

  @override
  void dispose() {
    TimeSlotStore.instance.notifier.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
          appBar: CustomProfileAppBar(
            profileImagePath: ImageConstant.imgEllipse1,
      username: ProfileService.instance.userEmail,
            statusText: 'Time Slots',
            actionIconPath: ImageConstant.imgSearch,
            onActionTap: () {
              // Handle search action
            },
            backgroundColor: appTheme.whiteCustom,
          ),
          backgroundColor: appTheme.white_A700,
          body: Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Time Slots Management',
                      style: TextStyleHelper.instance.headline32BoldAlmarai,
                    ),
                    SizedBox(height: 24.h),
                    _buildTimeSlotsList(context),
                  ],
                ),
              ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddTimeSlotDialog(context),
            backgroundColor: const Color(0xFF2E6AFE),
            child: const Icon(Icons.add, color: Colors.white),
          ),
          bottomNavigationBar: _buildBottomBar(context),
        );
  }

  Widget _buildTimeSlotsList(BuildContext context) {
    final list = TimeSlotStore.instance.timeSlots;
    if (list.isEmpty) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.schedule,
                size: 64.h,
                color: appTheme.blue_gray_300,
              ),
              SizedBox(height: 16.h),
              Text(
                'No time slots yet',
                style: TextStyleHelper.instance.title18RegularSFUIText.copyWith(
                  color: appTheme.blue_gray_300,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Tap the + button to create your first time slot',
                style: TextStyleHelper.instance.body14RegularActor.copyWith(
                  color: appTheme.blue_gray_300,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Expanded(
      child: ListView.separated(
        itemCount: list.length,
        separatorBuilder: (context, index) => SizedBox(height: 12.h),
        itemBuilder: (context, index) {
          final timeSlot = list[index];
          return _buildTimeSlotItem(context, timeSlot, index);
        },
      ),
    );
  }

  Widget _buildTimeSlotItem(BuildContext context, TimeSlotModel timeSlot, int index) {
    return Dismissible(
      key: Key('timeslot_${timeSlot.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.symmetric(horizontal: 20.h),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12.h),
        ),
        child: Icon(Icons.delete, color: Colors.white, size: 24.h),
      ),
      onDismissed: (direction) {
        TimeSlotStore.instance.deleteTimeSlot(timeSlot.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Time slot deleted')),
        );
      },
      child: Container(
        padding: EdgeInsets.all(16.h),
        decoration: BoxDecoration(
          color: appTheme.whiteCustom,
          borderRadius: BorderRadius.circular(12.h),
          boxShadow: [
            BoxShadow(
              color: appTheme.black_900.withOpacity(0.05),
              blurRadius: 10.h,
              offset: Offset(0, 4.h),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48.h,
              height: 48.h,
              decoration: BoxDecoration(
                color: const Color(0xFF2E6AFE).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.h),
              ),
              child: Icon(
                Icons.schedule,
                color: const Color(0xFF2E6AFE),
                size: 24.h,
              ),
            ),
            SizedBox(width: 16.h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    timeSlot.title,
                    style: TextStyleHelper.instance.title16BoldAlmarai,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${_formatTime(timeSlot.startTime)} - ${_formatTime(timeSlot.endTime)}',
                    style: TextStyleHelper.instance.body14RegularActor.copyWith(
                      color: const Color(0xFF2E6AFE),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (timeSlot.description.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      timeSlot.description,
                      style: TextStyleHelper.instance.body12RegularActor.copyWith(
                        color: appTheme.blue_gray_300,
                      ),
                    ),
                  ],
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.h, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: _getStatusColor(timeSlot.status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12.h),
                        ),
                        child: Text(
                          timeSlot.status,
                          style: TextStyleHelper.instance.body12RegularActor.copyWith(
                            color: _getStatusColor(timeSlot.status),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.h),
                      if (timeSlot.isRecurring)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 8.h, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C48C).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12.h),
                          ),
                          child: Text(
                            'Recurring',
                            style: TextStyleHelper.instance.body12RegularActor.copyWith(
                              color: const Color(0xFF00C48C),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: appTheme.blue_gray_300,
                size: 20.h,
              ),
              onSelected: (value) {
                if (value == 'edit') {
                  _showEditTimeSlotDialog(context, timeSlot);
                } else if (value == 'delete') {
                  TimeSlotStore.instance.deleteTimeSlot(timeSlot.id);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return const Color(0xFF00C48C);
      case 'inactive':
        return const Color(0xFFFF6B6B);
      case 'pending':
        return const Color(0xFFFFA726);
      default:
        return appTheme.blue_gray_300;
    }
  }

  void _showAddTimeSlotDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    TimeOfDay? startTime;
    TimeOfDay? endTime;
    String selectedStatus = 'Active';
    bool isRecurring = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Time Slot'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Time Slot Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(
                      child: ListTile(
                        leading: const Icon(Icons.schedule),
                        title: Text(startTime == null
                            ? 'Start Time'
                            : _formatTime(startTime!)),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            setState(() {
                              startTime = time;
                            });
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: ListTile(
                        leading: const Icon(Icons.schedule),
                        title: Text(endTime == null
                            ? 'End Time'
                            : _formatTime(endTime!)),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (time != null) {
                            setState(() {
                              endTime = time;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Active', 'Inactive', 'Pending']
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),
                SizedBox(height: 16.h),
                CheckboxListTile(
                  title: const Text('Recurring'),
                  value: isRecurring,
                  onChanged: (value) {
                    setState(() {
                      isRecurring = value!;
                    });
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
                if (titleController.text.trim().isNotEmpty &&
                    startTime != null &&
                    endTime != null) {
                  TimeSlotStore.instance.addTimeSlot(
                    title: titleController.text.trim(),
                    description: descriptionController.text.trim(),
                    startTime: startTime!,
                    endTime: endTime!,
                    status: selectedStatus,
                    isRecurring: isRecurring,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Add Time Slot'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditTimeSlotDialog(BuildContext context, TimeSlotModel timeSlot) {
    final titleController = TextEditingController(text: timeSlot.title);
    final descriptionController = TextEditingController(text: timeSlot.description);
    TimeOfDay? startTime = timeSlot.startTime;
    TimeOfDay? endTime = timeSlot.endTime;
    String selectedStatus = timeSlot.status;
    bool isRecurring = timeSlot.isRecurring;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Time Slot'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Time Slot Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(
                      child: ListTile(
                        leading: const Icon(Icons.schedule),
                        title: Text(_formatTime(startTime!)),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: startTime!,
                          );
                          if (time != null) {
                            setState(() {
                              startTime = time;
                            });
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: ListTile(
                        leading: const Icon(Icons.schedule),
                        title: Text(_formatTime(endTime!)),
                        onTap: () async {
                          final time = await showTimePicker(
                            context: context,
                            initialTime: endTime!,
                          );
                          if (time != null) {
                            setState(() {
                              endTime = time;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Active', 'Inactive', 'Pending']
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),
                SizedBox(height: 16.h),
                CheckboxListTile(
                  title: const Text('Recurring'),
                  value: isRecurring,
                  onChanged: (value) {
                    setState(() {
                      isRecurring = value!;
                    });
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
                if (titleController.text.trim().isNotEmpty &&
                    startTime != null &&
                    endTime != null) {
                  TimeSlotStore.instance.updateTimeSlot(
                    id: timeSlot.id,
                    title: titleController.text.trim(),
                    description: descriptionController.text.trim(),
                    startTime: startTime!,
                    endTime: endTime!,
                    status: selectedStatus,
                    isRecurring: isRecurring,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Update Time Slot'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return CustomBottomNavigationBar(
      bottomBarItems: [
        CustomBottomNavigationItem(
          title: 'Home',
          routeName: AppRoutes.activityOverviewScreenInitialPage,
          activeIconData: Icons.home,
          inactiveIconData: Icons.home_outlined,
        ),
        CustomBottomNavigationItem(
          activeIcon: ImageConstant.imgMenuIconsBlueGray300,
          inactiveIcon: ImageConstant.imgMenuIconsBlueGray300,
          title: 'Calendar',
          routeName: 'calendar_page',
        ),
        CustomBottomNavigationItem(
          activeIcon: ImageConstant.imgMenuIconsBlueGray30032x32,
          inactiveIcon: ImageConstant.imgMenuIconsBlueGray30032x32,
          title: 'Chat',
          routeName: 'chat_page',
        ),
        CustomBottomNavigationItem(
          activeIconData: Icons.settings,
          inactiveIconData: Icons.settings_outlined,
          title: 'Settings',
          routeName: 'settings_page',
        ),
      ],
      selectedIndex: 0, // Time slots page is not in bottom nav, so default to Home
      onChanged: (index) {
        switch (index) {
          case 0:
            NavigatorService.popAndPushNamed(AppRoutes.activityOverviewScreenInitialPage);
            break;
          case 1:
            NavigatorService.popAndPushNamed(AppRoutes.calendarPage);
            break;
          case 2:
            NavigatorService.popAndPushNamed(AppRoutes.chatPage);
            break;
          case 3:
            NavigatorService.popAndPushNamed(AppRoutes.settingsPage);
            break;
        }
      },
      backgroundImage: null,
    );
  }
}

import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import '../../core/utils/task_store.dart';
import '../../core/utils/group_store.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({Key? key}) : super(key: key);

  static Widget builder(BuildContext context) {
    return const TasksPage();
  }

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  @override
  void initState() {
    super.initState();
    // Ensure TaskStore is initialized
    TaskStore.instance.initialize();
    // Listen to task changes
    TaskStore.instance.notifier.addListener(_onTasksChanged);
  }

  @override
  void dispose() {
    TaskStore.instance.notifier.removeListener(_onTasksChanged);
    super.dispose();
  }

  void _onTasksChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
      username: ProfileService.instance.userEmail,
        statusText: 'Tasks',
        actionIconPath: ImageConstant.imgMoreHoriz,
        onActionTap: () {
          NavigatorService.pushNamed(AppRoutes.profilePage);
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
              'Task Management',
              style: TextStyleHelper.instance.headline32BoldAlmarai,
            ),
            SizedBox(height: 24.h),
            _buildTaskStats(context),
            SizedBox(height: 24.h),
            _buildTaskList(context),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        backgroundColor: const Color(0xFF2E6AFE),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildTaskStats(BuildContext context) {
    final stats = TaskStore.instance.getTaskStats();
    final totalTasks = stats['total']!;
    final completedTasks = stats['completed']!;
    final pendingTasks = stats['pending']!;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total',
            totalTasks.toString(),
            Icons.assignment,
            const Color(0xFF2E6AFE),
          ),
        ),
        SizedBox(width: 16.h),
        Expanded(
          child: _buildStatCard(
            'Completed',
            completedTasks.toString(),
            Icons.check_circle,
            const Color(0xFF00C48C),
          ),
        ),
        SizedBox(width: 16.h),
        Expanded(
          child: _buildStatCard(
            'Pending',
            pendingTasks.toString(),
            Icons.pending,
            const Color(0xFFFF6B6B),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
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
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.h),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
              color: color,
            ),
          ),
          SizedBox(height: 4.h),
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

  Widget _buildTaskList(BuildContext context) {
    final currentUser = ProfileService.instance.userEmail;
    final memberGroupCodes = GroupStore.instance.getUserGroupCodes(currentUser);
    final tasks = TaskStore.instance.getVisibleTasks(currentUser, memberGroupCodes);
    print('Building task list with ${tasks.length} tasks');
    
    if (tasks.isEmpty) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.task_alt,
                size: 64.h,
                color: appTheme.blue_gray_300,
              ),
              SizedBox(height: 16.h),
              Text(
                'No tasks yet',
                style: TextStyleHelper.instance.title18RegularSFUIText.copyWith(
                  color: appTheme.blue_gray_300,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Tap the + button to create your first task',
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
        itemCount: tasks.length,
        separatorBuilder: (context, index) => SizedBox(height: 12.h),
        itemBuilder: (context, index) {
          final task = tasks[index];
          return _buildTaskItem(context, task, index);
        },
      ),
    );
  }

  Widget _buildTaskItem(BuildContext context, TaskModel task, int index) {
    return Dismissible(
      key: Key('task_${task.id}'),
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
        TaskStore.instance.deleteTask(task.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted')),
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
            GestureDetector(
              onTap: () {
                TaskStore.instance.toggleTask(task.id);
              },
              child: Container(
                width: 24.h,
                height: 24.h,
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
                        size: 16.h,
                      )
                    : null,
              ),
            ),
            SizedBox(width: 16.h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      color: task.isCompleted
                          ? appTheme.blue_gray_300
                          : appTheme.black_900,
                    ),
                  ),
                  if (task.description.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      task.description,
                      style: TextStyleHelper.instance.body14RegularActor.copyWith(
                        color: appTheme.blue_gray_300,
                      ),
                    ),
                  ],
                  if (task.dueDate != null) ...[
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          size: 16.h,
                          color: appTheme.blue_gray_300,
                        ),
                        SizedBox(width: 4.h),
                        Text(
                          _formatDate(task.dueDate!),
                          style: TextStyleHelper.instance.body12RegularActor.copyWith(
                            color: appTheme.blue_gray_300,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (task.groupCode != null) ...[
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(
                          Icons.group,
                          size: 16.h,
                          color: const Color(0xFF2E6AFE),
                        ),
                        SizedBox(width: 4.h),
                        Text(
                          GroupStore.instance.byCode(task.groupCode!)?.name ?? 'Group',
                          style: TextStyleHelper.instance.body12RegularActor.copyWith(
                            color: const Color(0xFF2E6AFE),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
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
                  _showEditTaskDialog(context, task);
                } else if (value == 'delete') {
                  TaskStore.instance.deleteTask(task.id);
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(date.year, date.month, date.day);
    
    if (taskDate == today) {
      return 'Today';
    } else if (taskDate == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else if (taskDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _showAddTaskDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime? selectedDate;
    final currentUser = ProfileService.instance.userEmail;
    final adminGroups = GroupStore.instance.getUserAdminGroups(currentUser);
    String? selectedGroupCode;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add New Task'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Task Title',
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
                  maxLines: 3,
                ),
                SizedBox(height: 16.h),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(selectedDate == null
                      ? 'Select Due Date (Optional)'
                      : 'Due: ${_formatDate(selectedDate!)}'),
                  trailing: const Icon(Icons.arrow_drop_down),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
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
                if (adminGroups.isNotEmpty) ...[
                  SizedBox(height: 16.h),
                  DropdownButtonFormField<String?>(
                    value: selectedGroupCode,
                    decoration: const InputDecoration(
                      labelText: 'Assign to Group (Optional)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.group),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Personal Task'),
                      ),
                      ...adminGroups.map((group) => DropdownMenuItem<String?>(
                        value: group.code,
                        child: Text(group.name),
                      )),
                    ],
                    onChanged: (value) {
                      setState(() {
                        selectedGroupCode = value;
                      });
                    },
                  ),
                ],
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
                if (titleController.text.trim().isNotEmpty) {
                  TaskStore.instance.addTask(
                    title: titleController.text.trim(),
                    description: descriptionController.text.trim(),
                    dueDate: selectedDate,
                    groupCode: selectedGroupCode,
                    createdBy: currentUser,
                  );
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(selectedGroupCode != null 
                        ? 'Group task created successfully'
                        : 'Personal task created successfully'),
                    ),
                  );
                }
              },
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditTaskDialog(BuildContext context, TaskModel task) {
    final titleController = TextEditingController(text: task.title);
    final descriptionController = TextEditingController(text: task.description);
    DateTime? selectedDate = task.dueDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Task'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Task Title',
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
                  maxLines: 3,
                ),
                SizedBox(height: 16.h),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(selectedDate == null
                      ? 'Select Due Date (Optional)'
                      : 'Due: ${_formatDate(selectedDate!)}'),
                  trailing: const Icon(Icons.arrow_drop_down),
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
                if (titleController.text.trim().isNotEmpty) {
                  TaskStore.instance.updateTask(
                    taskId: task.id,
                    title: titleController.text.trim(),
                    description: descriptionController.text.trim(),
                    dueDate: selectedDate,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Update Task'),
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
      selectedIndex: 0, // Tasks page is not in bottom nav, so default to Home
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

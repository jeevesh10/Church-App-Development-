import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import '../../core/utils/note_store.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({Key? key}) : super(key: key);

  static Widget builder(BuildContext context) {
    return const NotesPage();
  }

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  @override
  void initState() {
    super.initState();
    NoteStore.instance.initialize();
    NoteStore.instance.notifier.addListener(_onChanged);
  }

  @override
  void dispose() {
    NoteStore.instance.notifier.removeListener(_onChanged);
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
        statusText: 'Notes',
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
              'Notes Management',
              style: TextStyleHelper.instance.headline32BoldAlmarai,
                ),
                SizedBox(height: 24.h),
                _buildNotesList(context),
              ],
            ),
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddNoteDialog(context),
        backgroundColor: const Color(0xFF2E6AFE),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildNotesList(BuildContext context) {
    final list = NoteStore.instance.notes;
    if (list.isEmpty) {
      return Expanded(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.note_add,
                size: 64.h,
                color: appTheme.blue_gray_300,
              ),
              SizedBox(height: 16.h),
              Text(
                'No notes yet',
                style: TextStyleHelper.instance.title18RegularSFUIText.copyWith(
                  color: appTheme.blue_gray_300,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Tap the + button to create your first note',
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
          final note = list[index];
          return _buildNoteItem(context, note, index);
        },
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return CustomBottomNavigationBar(
      bottomBarItems: [
        CustomBottomNavigationItem(
          title: 'Home',
          routeName: AppRoutes.activityOverviewScreen,
          activeIconData: Icons.home,
          inactiveIconData: Icons.home_outlined,
        ),
        CustomBottomNavigationItem(
          activeIconData: Icons.calendar_today,
          inactiveIconData: Icons.calendar_today_outlined,
          title: 'Calendar',
          routeName: AppRoutes.calendarPage,
        ),
        CustomBottomNavigationItem(
          activeIconData: Icons.chat,
          inactiveIconData: Icons.chat_outlined,
          title: 'Chat',
          routeName: AppRoutes.chatPage,
        ),
        CustomBottomNavigationItem(
          activeIconData: Icons.settings,
          inactiveIconData: Icons.settings_outlined,
          title: 'Settings',
          routeName: AppRoutes.settingsPage,
        ),
      ],
      selectedIndex: 0, // Default to Home
      onChanged: (index) {
        switch (index) {
          case 0:
            // For home tab, use pushReplacementNamed to reset to initial page
            NavigatorService.navigatorKey.currentState?.pushReplacementNamed(
              AppRoutes.activityOverviewScreenInitialPage
            );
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

  Widget _buildNoteItem(BuildContext context, NoteModel note, int index) {
    return Dismissible(
      key: Key('note_${note.id}'),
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
        NoteStore.instance.deleteNote(note.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Note deleted')),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8.h,
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: _getCategoryColor(note.category),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 8.h),
                Expanded(
                  child: Text(
                    note.title,
                    style: TextStyleHelper.instance.title16BoldAlmarai,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
                      _showEditNoteDialog(context, note);
                    } else if (value == 'delete') {
                      NoteStore.instance.deleteNote(note.id);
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
            SizedBox(height: 8.h),
            Text(
              note.content,
              style: TextStyleHelper.instance.body14RegularActor.copyWith(
                color: appTheme.blue_gray_300,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.h, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(note.category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.h),
                  ),
                  child: Text(
                    note.category,
                    style: TextStyleHelper.instance.body12RegularActor.copyWith(
                      color: _getCategoryColor(note.category),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDate(note.createdAt),
                  style: TextStyleHelper.instance.body12RegularActor.copyWith(
                    color: appTheme.blue_gray_300,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'sermon':
        return const Color(0xFF2E6AFE);
      case 'meeting':
        return const Color(0xFF00C48C);
      case 'personal':
        return const Color(0xFFFF6B6B);
      case 'worship':
        return const Color(0xFFFFA726);
      case 'general':
        return appTheme.blue_gray_300;
      default:
        return appTheme.blue_gray_300;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final noteDate = DateTime(date.year, date.month, date.day);
    
    if (noteDate == today) {
      return 'Today';
    } else if (noteDate == today.add(const Duration(days: 1))) {
      return 'Tomorrow';
    } else if (noteDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _showAddNoteDialog(BuildContext context) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String selectedCategory = 'General';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Note'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Note Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(
                    labelText: 'Note Content',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 5,
                ),
                SizedBox(height: 16.h),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: ['General', 'Sermon', 'Meeting', 'Personal', 'Worship']
                      .map((category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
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
                    contentController.text.trim().isNotEmpty) {
                  NoteStore.instance.addNote(
                    title: titleController.text.trim(),
                    content: contentController.text.trim(),
                    category: selectedCategory,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Add Note'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditNoteDialog(BuildContext context, NoteModel note) {
    final titleController = TextEditingController(text: note.title);
    final contentController = TextEditingController(text: note.content);
    String selectedCategory = note.category;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Note'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Note Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16.h),
                TextField(
                  controller: contentController,
                  decoration: const InputDecoration(
                    labelText: 'Note Content',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 5,
                ),
                SizedBox(height: 16.h),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: ['General', 'Sermon', 'Meeting', 'Personal', 'Worship']
                      .map((category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value!;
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
                    contentController.text.trim().isNotEmpty) {
                  NoteStore.instance.updateNote(
                    id: note.id,
                    title: titleController.text.trim(),
                    content: contentController.text.trim(),
                    category: selectedCategory,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Update Note'),
            ),
          ],
        ),
      ),
    );
  }
}



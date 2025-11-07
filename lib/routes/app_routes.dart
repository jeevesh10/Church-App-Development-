import 'package:flutter/material.dart';
import '../presentation/activity_overview_screen/activity_overview_screen.dart';
import '../presentation/app_navigation_screen/app_navigation_screen.dart';
import '../presentation/calendar_page/calendar_page.dart';
import '../presentation/chat_page/chat_page.dart';
import '../presentation/chat_page/group_chat_page.dart';
import '../presentation/settings_page/settings_page.dart';
import '../presentation/profile_page/profile_page.dart';
import '../presentation/tasks_page/tasks_page.dart';
import '../presentation/files_page/files_page.dart';
import '../presentation/notes_page/notes_page.dart';
import '../presentation/time_slots_page/time_slots_page.dart';
import '../presentation/personal_info_page/personal_info_page.dart';
import '../presentation/notifications_page/notifications_page.dart';
import '../presentation/help_support_page/help_support_page.dart';
import '../presentation/about_page/about_page.dart';

class AppRoutes {
  static const String activityOverviewScreen = '/activity_overview_screen';
  static const String activityOverviewScreenInitialPage =
      '/activity_overview_screen_initial_page';
  static const String calendarPage = '/calendar_page';
  static const String chatPage = '/chat_page';
  static const String settingsPage = '/settings_page';
  static const String profilePage = '/profile_page';
  static const String tasksPage = '/tasks_page';
  static const String filesPage = '/files_page';
  static const String notesPage = '/notes_page';
  static const String timeSlotsPage = '/time_slots_page';
  static const String personalInfoPage = '/personal_info_page';
  static const String notificationsPage = '/notifications_page';
  static const String helpSupportPage = '/help_support_page';
  static const String aboutPage = '/about_page';

  static const String appNavigationScreen = '/app_navigation_screen';
  static const String initialRoute = '/';

  static Map<String, WidgetBuilder> get routes => {
    activityOverviewScreen: ActivityOverviewScreen.builder,
    activityOverviewScreenInitialPage: ActivityOverviewScreen.builder,
    appNavigationScreen: AppNavigationScreen.builder,
    initialRoute: ActivityOverviewScreen.builder,
    calendarPage: (context) => CalendarPage(),
    chatPage: (context) => ChatPage(),
    // Dynamic group chat route handled via onGenerateRoute below
    settingsPage: (context) => SettingsPage(),
    profilePage: (context) => ProfilePage(),
    tasksPage: (context) => TasksPage(),
    filesPage: (context) => FilesPage(),
    notesPage: (context) => NotesPage(),
    timeSlotsPage: (context) => TimeSlotsPage(),
    personalInfoPage: (context) => PersonalInfoPage(),
    notificationsPage: (context) => NotificationsPage(),
    helpSupportPage: (context) => HelpSupportPage(),
    aboutPage: (context) => AboutPage(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? '';
    if (name.startsWith('/group_chat/')) {
      final code = name.split('/').last;
      return MaterialPageRoute(builder: (_) => GroupChatPage(code: code));
    }
    return null;
  }
}

import 'package:flutter/material.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import '../../core/utils/bottom_bar_enum.dart';
import './activity_overview_initial_page.dart';
import './bloc/activity_overview_bloc.dart';
import './models/activity_overview_model.dart';

class ActivityOverviewScreen extends StatelessWidget {
  ActivityOverviewScreen({Key? key}) : super(key: key);

  static Widget builder(BuildContext context) {
    return BlocProvider<ActivityOverviewBloc>(
      create: (context) => ActivityOverviewBloc(
        ActivityOverviewState(
          activityOverviewModelObj: ActivityOverviewModel(),
        ),
      )..add(ActivityOverviewInitialEvent()),
      child: ActivityOverviewScreen(),
    );
  }

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: BlocBuilder<ActivityOverviewBloc, ActivityOverviewState>(
          builder: (context, state) {
            return ActivityOverviewInitialPage.builder(context);
          },
        ),
        bottomNavigationBar: BlocBuilder<ActivityOverviewBloc, ActivityOverviewState>(
          builder: (context, state) {
            return _buildBottomBar(context, state);
          },
        ),
      ),
    );
  }

  /// Section Widget
  Widget _buildBottomBar(BuildContext context, ActivityOverviewState state) {
    return CustomBottomNavigationBar(
      bottomBarItems: [
        CustomBottomNavigationItem(
          title: 'Home',
          routeName: AppRoutes.activityOverviewScreenInitialPage,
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
          activeIconData: Icons.smart_toy,
          inactiveIconData: Icons.smart_toy_outlined,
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
      selectedIndex: state.selectedBottomNavIndex,
      onChanged: (index) {
        context.read<ActivityOverviewBloc>().add(
          BottomNavChangedEvent(navIndex: index),
        );
        
        var bottomBarItems = [
          AppRoutes.activityOverviewScreenInitialPage,
          AppRoutes.calendarPage,
          AppRoutes.chatPage,
          AppRoutes.settingsPage,
        ];
        // Use popAndPushNamed for proper tab navigation
        NavigatorService.popAndPushNamed(bottomBarItems[index]);
      },
      backgroundImage: null,
    );
  }

  String getCurrentRoute(BottomBarEnum type) {
    switch (type) {
      case BottomBarEnum.Home:
        return AppRoutes.activityOverviewScreen;
      case BottomBarEnum.Calendar:
        return AppRoutes.activityOverviewScreen;
      case BottomBarEnum.Chat:
        return AppRoutes.activityOverviewScreen;
      case BottomBarEnum.Profile:
        return AppRoutes.activityOverviewScreen;
      default:
        return AppRoutes.activityOverviewScreen;
    }
  }

  Widget getCurrentPage(BuildContext context, String currentRoute) {
    switch (currentRoute) {
      case AppRoutes.activityOverviewScreenInitialPage:
        return ActivityOverviewInitialPage.builder(context);
      default:
        return ActivityOverviewInitialPage.builder(context);
    }
  }
}
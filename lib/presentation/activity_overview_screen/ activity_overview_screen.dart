import 'package:flutter/material.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import './activity_overview_initial_page.dart';
import './bloc/activity_overview_bloc.dart';
import './models/activity_overview_model.dart';

class ActivityOverviewScreen extends StatelessWidget {
  ActivityOverviewScreen({Key? key}) : super(key: key);

  static Widget builder(BuildContext context) {
    return BlocProvider<ActivityOverviewBloc>(
      create:
          (context) => ActivityOverviewBloc(
            ActivityOverviewState(
              activityOverviewModelObj: ActivityOverviewModel(),
            ),
          )..add(ActivityOverviewInitialEvent()),
      child: ActivityOverviewScreen(),
    );
  }

  GlobalKey<NavigatorState> navigatorKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Navigator(
          key: navigatorKey,
          initialRoute: AppRoutes.activityOverviewScreenInitialPage,
          onGenerateRoute:
              (routeSetting) => PageRouteBuilder(
                pageBuilder:
                    (ctx, a1, a2) =>
                        getCurrentPage(context, routeSetting.name!),
                transitionDuration: Duration(seconds: 0),
              ),
        ),
        bottomNavigationBar: SizedBox(
          width: double.maxFinite,
          child: _buildBottomNavigation(context),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    return CustomBottomNavigationBar(
      bottomBarItems: [
        CustomBottomNavigationItem(
          activeIcon: ImageConstant.imgMenuIcons,
          inactiveIcon: ImageConstant.imgMenuIcons,
          title: 'Home',
          routeName: AppRoutes.activityOverviewScreenInitialPage,
        ),
        CustomBottomNavigationItem(
          activeIcon: ImageConstant.imgMenuIconsBlueGray300,
          inactiveIcon: ImageConstant.imgMenuIconsBlueGray300,
          title: 'Meets',
          routeName: AppRoutes.activityOverviewScreenInitialPage,
        ),
        CustomBottomNavigationItem(
          activeIcon: ImageConstant.imgMenuIconsBlueGray30032x32,
          inactiveIcon: ImageConstant.imgMenuIconsBlueGray30032x32,
          title: 'List',
          routeName: AppRoutes.activityOverviewScreenInitialPage,
        ),
        CustomBottomNavigationItem(
          activeIcon: ImageConstant.imgMenuIcons32x32,
          inactiveIcon: ImageConstant.imgMenuIcons32x32,
          title: 'More',
          routeName: AppRoutes.activityOverviewScreenInitialPage,
        ),
      ],
      selectedIndex: 0,
      onChanged: (index) {
        var bottomBarItems = [
          AppRoutes.activityOverviewScreenInitialPage,
          AppRoutes.activityOverviewScreenInitialPage,
          AppRoutes.activityOverviewScreenInitialPage,
          AppRoutes.activityOverviewScreenInitialPage,
        ];
        navigatorKey.currentState?.pushNamed(bottomBarItems[index]);
      },
      backgroundImage: ImageConstant.imgPointer,
    );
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

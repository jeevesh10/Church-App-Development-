import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  _NotificationsPageState createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _smsNotifications = false;
  bool _eventReminders = true;
  bool _taskReminders = true;
  bool _prayerRequests = true;
  bool _weeklyDigest = true;
  bool _communityUpdates = false;
  bool _donationReminders = false;
  bool _volunteerOpportunities = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
      username: ProfileService.instance.userEmail,
        statusText: 'Notifications',
        actionIconPath: ImageConstant.imgMoreHoriz,
        onActionTap: () {
          NavigatorService.pushNamed(AppRoutes.profilePage);
        },
        backgroundColor: appTheme.whiteCustom,
      ),
      backgroundColor: appTheme.white_A700,
      body: SingleChildScrollView(
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.h),
          child: Column(
            children: [
              _buildNotificationSection(
                'General Notifications',
                [
                  _buildNotificationTile(
                    'Push Notifications',
                    'Receive push notifications on your device',
                    _pushNotifications,
                    (value) => setState(() => _pushNotifications = value),
                  ),
                  _buildNotificationTile(
                    'Email Notifications',
                    'Receive notifications via email',
                    _emailNotifications,
                    (value) => setState(() => _emailNotifications = value),
                  ),
                  _buildNotificationTile(
                    'SMS Notifications',
                    'Receive notifications via text message',
                    _smsNotifications,
                    (value) => setState(() => _smsNotifications = value),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              _buildNotificationSection(
                'Event & Task Reminders',
                [
                  _buildNotificationTile(
                    'Event Reminders',
                    'Get reminded about upcoming events',
                    _eventReminders,
                    (value) => setState(() => _eventReminders = value),
                  ),
                  _buildNotificationTile(
                    'Task Reminders',
                    'Get reminded about pending tasks',
                    _taskReminders,
                    (value) => setState(() => _taskReminders = value),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              _buildNotificationSection(
                'Community & Spiritual',
                [
                  _buildNotificationTile(
                    'Prayer Requests',
                    'Get notified about prayer requests',
                    _prayerRequests,
                    (value) => setState(() => _prayerRequests = value),
                  ),
                  _buildNotificationTile(
                    'Community Updates',
                    'Get updates about church community',
                    _communityUpdates,
                    (value) => setState(() => _communityUpdates = value),
                  ),
                  _buildNotificationTile(
                    'Volunteer Opportunities',
                    'Get notified about volunteer opportunities',
                    _volunteerOpportunities,
                    (value) => setState(() => _volunteerOpportunities = value),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              _buildNotificationSection(
                'News & Updates',
                [
                  _buildNotificationTile(
                    'Weekly Digest',
                    'Receive weekly summary of church activities',
                    _weeklyDigest,
                    (value) => setState(() => _weeklyDigest = value),
                  ),
                  _buildNotificationTile(
                    'Donation Reminders',
                    'Get reminders about donations',
                    _donationReminders,
                    (value) => setState(() => _donationReminders = value),
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildNotificationSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyleHelper.instance.title18RegularSFUIText.copyWith(
            fontWeight: FontWeight.w700,
            color: Color(0xFF2E6AFE),
          ),
        ),
        SizedBox(height: 16.h),
        Container(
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
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildNotificationTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.h),
      title: Text(
        title,
        style: TextStyleHelper.instance.title16BoldAlmarai,
      ),
      subtitle: Text(
        subtitle,
        style: TextStyleHelper.instance.body12RegularActor.copyWith(
          color: appTheme.blue_gray_300,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Color(0xFF2E6AFE),
        inactiveThumbColor: appTheme.blue_gray_300,
        inactiveTrackColor: appTheme.blue_gray_300.withOpacity(0.3),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveNotificationSettings,
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF2E6AFE),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.h),
          ),
          padding: EdgeInsets.symmetric(vertical: 16.h),
        ),
        child: Text(
          'Save Notification Settings',
          style: TextStyleHelper.instance.body12BoldAlmarai.copyWith(
            fontSize: 14.fSize,
            color: appTheme.whiteCustom,
          ),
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
      selectedIndex: 0,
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

  void _saveNotificationSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Notification settings saved successfully!'),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
  }
}

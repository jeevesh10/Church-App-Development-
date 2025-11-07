import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? _profileImagePath;
  String _userName = 'John Doe';
  String _userHandle = 'john.doe@example.com';

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
        username: ProfileService.instance.userEmail,
        statusText: 'Profile',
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
              _buildProfileHeader(context),
              SizedBox(height: 24.h),
              _buildProfileMenu(context),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 100.h,
          width: 100.h,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Color(0xFF2E6AFE),
              width: 2.h,
            ),
          ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(50.h),
          child: _profileImagePath != null
              ? Image.file(
                  File(_profileImagePath!),
                  fit: BoxFit.cover,
                )
              : Image.asset(
                  ImageConstant.imgEllipse1,
                  fit: BoxFit.cover,
                ),
        ),
        ),
        SizedBox(height: 16.h),
        Text(
          _userName,
          style: TextStyleHelper.instance.headline32BoldAlmarai.copyWith(fontSize: 24),
        ),
        SizedBox(height: 4.h),
        Text(
          _userHandle,
          style: TextStyleHelper.instance.body14RegularActor.copyWith(
            color: appTheme.blue_gray_300,
          ),
        ),
        SizedBox(height: 16.h),
        // Removed stats row (Tasks, Teams, Events) from profile header
      ],
    );
  }

  Widget _buildProfileMenu(BuildContext context) {
    final menuItems = [
      {
        'icon': Icons.person_outline,
        'title': 'Personal Information',
        'subtitle': 'Update your personal details',
        'onTap': () => _navigateToPersonalInfo(context),
      },
      {
        'icon': Icons.notifications_none,
        'title': 'Notifications',
        'subtitle': 'Manage your notification preferences',
        'onTap': () => _navigateToNotifications(context),
      },
      {
        'icon': Icons.help_outline,
        'title': 'Help & Support',
        'subtitle': 'Get help or contact support',
        'onTap': () => _navigateToHelpSupport(context),
      },
      {
        'icon': Icons.info_outline,
        'title': 'About',
        'subtitle': 'Learn more about the app',
        'onTap': () => _navigateToAbout(context),
      },
      {
        'icon': Icons.logout,
        'title': 'Logout',
        'subtitle': 'Sign out from your account',
        'isLogout': true,
        'onTap': () => _showLogoutDialog(context),
      },
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: menuItems.length,
      separatorBuilder: (context, index) => Divider(
        color: appTheme.blue_gray_300,
        height: 1,
      ),
      itemBuilder: (context, index) {
        final item = menuItems[index];
        final isLogout = item['isLogout'] == true;
        
        return ListTile(
          contentPadding: EdgeInsets.symmetric(vertical: 8.h),
          leading: Container(
            height: 40.h,
            width: 40.h,
            decoration: BoxDecoration(
              color: isLogout 
                ? Color(0xFFFF4842).withOpacity(0.1)
                : Color(0xFF2E6AFE).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item['icon'] as IconData,
              color: isLogout ? Color(0xFFFF4842) : Color(0xFF2E6AFE),
            ),
          ),
          title: Text(
            item['title'] as String,
            style: TextStyleHelper.instance.title16BoldAlmarai.copyWith(
              color: isLogout ? Color(0xFFFF4842) : appTheme.black_900,
            ),
          ),
          subtitle: Text(
            item['subtitle'] as String,
            style: TextStyleHelper.instance.body12RegularActor.copyWith(
              color: appTheme.blue_gray_300,
            ),
          ),
          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 16.h,
            color: appTheme.blue_gray_300,
          ),
          onTap: item['onTap'] as Function()? ?? () {},
        );
      },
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
      selectedIndex: 0, // Profile page is not in bottom nav, so default to Home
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

  // Navigation methods
  void _navigateToPersonalInfo(BuildContext context) {
    NavigatorService.pushNamed(AppRoutes.personalInfoPage);
  }

  void _navigateToNotifications(BuildContext context) {
    NavigatorService.pushNamed(AppRoutes.notificationsPage);
  }

  void _navigateToHelpSupport(BuildContext context) {
    NavigatorService.pushNamed(AppRoutes.helpSupportPage);
  }

  void _navigateToAbout(BuildContext context) {
    NavigatorService.pushNamed(AppRoutes.aboutPage);
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Logout',
            style: TextStyleHelper.instance.title18RegularSFUIText.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyleHelper.instance.body14RegularActor,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: TextStyleHelper.instance.body14RegularActor.copyWith(
                  color: appTheme.blue_gray_300,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _performLogout(context);
              },
              child: Text(
                'Logout',
                style: TextStyleHelper.instance.body12BoldAlmarai.copyWith(
                  fontSize: 14.fSize,
                  color: Color(0xFFFF4842),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _performLogout(BuildContext context) {
    // Clear user data and navigate to login/splash screen
    ProfileService.instance.clearProfileData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Logged out successfully',
          style: TextStyleHelper.instance.body14RegularActor.copyWith(
            color: appTheme.whiteCustom,
          ),
        ),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
    
    // Navigate back to home screen
    NavigatorService.popAndPushNamed(AppRoutes.activityOverviewScreenInitialPage);
  }

  Future<void> _loadProfileData() async {
    try {
      await ProfileService.instance.loadProfileData();
      setState(() {
        _profileImagePath = ProfileService.instance.profileImagePath;
        _userName = ProfileService.instance.userName;
        _userHandle = ProfileService.instance.userHandle;
      });
    } catch (e) {
      print('Error loading profile data: $e');
    }
  }
}

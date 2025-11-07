import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
      username: ProfileService.instance.userEmail,
        statusText: 'About',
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
              _buildAppInfoSection(),
              SizedBox(height: 24.h),
              _buildVersionInfoSection(),
              SizedBox(height: 24.h),
              _buildTeamSection(),
              SizedBox(height: 24.h),
              _buildLegalSection(context),
              SizedBox(height: 24.h),
              _buildSocialSection(context),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildAppInfoSection() {
    return Container(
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
      child: Padding(
        padding: EdgeInsets.all(24.h),
        child: Column(
          children: [
            Container(
              height: 80.h,
              width: 80.h,
              decoration: BoxDecoration(
                color: Color(0xFF2E6AFE),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.church,
                color: appTheme.whiteCustom,
                size: 40.h,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'Church Management App',
              style: TextStyleHelper.instance.headline32BoldAlmarai.copyWith(
                fontSize: 24.fSize,
                color: Color(0xFF2E6AFE),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'A comprehensive solution for managing church activities, events, and community engagement.',
              textAlign: TextAlign.center,
              style: TextStyleHelper.instance.body14RegularActor.copyWith(
                color: appTheme.blue_gray_300,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVersionInfoSection() {
    return Container(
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
          _buildInfoTile(
            'Version',
            '1.0.0',
            Icons.info_outline,
          ),
          Divider(height: 1),
          _buildInfoTile(
            'Build Number',
            '2024.01.001',
            Icons.build_outlined,
          ),
          Divider(height: 1),
          _buildInfoTile(
            'Release Date',
            'January 2024',
            Icons.calendar_today_outlined,
          ),
          Divider(height: 1),
          _buildInfoTile(
            'Platform',
            'Flutter Cross-Platform',
            Icons.phone_android_outlined,
          ),
        ],
      ),
    );
  }

  Widget _buildTeamSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Development Team',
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
          child: Column(
            children: [
              _buildTeamMember(
                'Lead Developer',
                'Jeevesh Kumar Attri',
                'jeeveshchoudhary101@gmail.com',
                Icons.person_outline,
              ),
              Divider(height: 1),
              _buildTeamMember(
                'UI/UX Designer',
                'Sreejal Shukla',
                'sreejal2003@gmail.com',
                Icons.design_services_outlined,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegalSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Legal Information',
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
          child: Column(
            children: [
              _buildLegalTile(
                'Privacy Policy',
                'View our privacy policy',
                Icons.privacy_tip_outlined,
                () => _openPrivacyPolicy(context),
              ),
              Divider(height: 1),
              _buildLegalTile(
                'Terms of Service',
                'View terms and conditions',
                Icons.description_outlined,
                () => _openTermsOfService(context),
              ),
              Divider(height: 1),
              _buildLegalTile(
                'Open Source Licenses',
                'View third-party licenses',
                Icons.code_outlined,
                () => _openLicenses(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocialSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Connect With Us',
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
          child: Column(
            children: [
              _buildSocialTile(
                'Website',
                'www.churchapp.com',
                Icons.language_outlined,
                () => _openWebsite(context),
              ),
              Divider(height: 1),
              _buildSocialTile(
                'Email Support',
                'support@churchapp.com',
                Icons.email_outlined,
                () => _openEmail(context),
              ),
              Divider(height: 1),
              _buildSocialTile(
                'Rate App',
                'Rate us on the app store',
                Icons.star_outline,
                () => _rateApp(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile(String title, String value, IconData icon) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.h),
      leading: Icon(
        icon,
        color: Color(0xFF2E6AFE),
        size: 24.h,
      ),
      title: Text(
        title,
        style: TextStyleHelper.instance.title16BoldAlmarai,
      ),
      trailing: Text(
        value,
        style: TextStyleHelper.instance.body14RegularActor.copyWith(
          color: appTheme.blue_gray_300,
        ),
      ),
    );
  }

  Widget _buildTeamMember(
      String role, String name, String email, IconData icon) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.h),
      leading: Icon(
        icon,
        color: Color(0xFF2E6AFE),
        size: 24.h,
      ),
      title: Text(
        name,
        style: TextStyleHelper.instance.title16BoldAlmarai,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            role,
            style: TextStyleHelper.instance.body12RegularActor.copyWith(
              color: appTheme.blue_gray_300,
            ),
          ),
          Text(
            email,
            style: TextStyleHelper.instance.body12RegularActor.copyWith(
              color: Color(0xFF2E6AFE),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalTile(
      String title, String subtitle, IconData icon, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.h),
      leading: Icon(
        icon,
        color: Color(0xFF2E6AFE),
        size: 24.h,
      ),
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
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16.h,
        color: appTheme.blue_gray_300,
      ),
      onTap: onTap,
    );
  }

  Widget _buildSocialTile(
      String title, String subtitle, IconData icon, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.h),
      leading: Icon(
        icon,
        color: Color(0xFF2E6AFE),
        size: 24.h,
      ),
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
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16.h,
        color: appTheme.blue_gray_300,
      ),
      onTap: onTap,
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
            NavigatorService.popAndPushNamed(
                AppRoutes.activityOverviewScreenInitialPage);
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

  void _openPrivacyPolicy(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening Privacy Policy...'),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
  }

  void _openTermsOfService(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening Terms of Service...'),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
  }

  void _openLicenses(BuildContext context) {
    showLicensePage(context: context);
  }

  void _openWebsite(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening website...'),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
  }

  void _openEmail(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening email client...'),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
  }

  void _rateApp(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening app store rating...'),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
  }
}

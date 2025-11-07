import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';

class HelpSupportPage extends StatefulWidget {
  const HelpSupportPage({Key? key}) : super(key: key);

  @override
  _HelpSupportPageState createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends State<HelpSupportPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();
  String _selectedCategory = 'General';

  final List<Map<String, dynamic>> _faqItems = [
    {
      'question': 'How do I create a new event?',
      'answer': 'To create a new event, go to the Calendar page and tap the "+" button. Fill in the event details including title, date, time, and description.',
      'category': 'Events',
    },
    {
      'question': 'How can I join a group chat?',
      'answer': 'You can join group chats by going to the Chat page and selecting "Join Group". Enter the group code provided by your church administrator.',
      'category': 'Chat',
    },
    {
      'question': 'How do I update my profile information?',
      'answer': 'Go to your Profile page and tap on "Personal Information". You can edit your details and save the changes.',
      'category': 'Profile',
    },
    {
      'question': 'How do I manage my notifications?',
      'answer': 'Go to your Profile page and select "Notifications". You can toggle different types of notifications on or off.',
      'category': 'Notifications',
    },
    {
      'question': 'How do I reset my password?',
      'answer': 'If you forget your password, contact your church administrator or use the "Forgot Password" option on the login screen.',
      'category': 'Account',
    },
    {
      'question': 'How do I sync my calendar?',
      'answer': 'Go to Settings and enable "Auto Sync". This will automatically sync your church calendar with your device calendar.',
      'category': 'Calendar',
    },
  ];

  final List<String> _categories = ['All', 'General', 'Events', 'Chat', 'Profile', 'Notifications', 'Account', 'Calendar'];

  @override
  void dispose() {
    _searchController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
      username: ProfileService.instance.userEmail,
        statusText: 'Help & Support',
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
              _buildSearchSection(),
              SizedBox(height: 24.h),
              _buildCategoryFilter(),
              SizedBox(height: 24.h),
              _buildFAQSection(),
              SizedBox(height: 24.h),
              _buildContactSection(),
              SizedBox(height: 24.h),
              _buildFeedbackSection(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildSearchSection() {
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
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search for help...',
          hintStyle: TextStyleHelper.instance.body14RegularActor.copyWith(
            color: appTheme.blue_gray_300,
          ),
          prefixIcon: Icon(
            Icons.search,
            color: Color(0xFF2E6AFE),
            size: 20.h,
          ),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.h,
            vertical: 12.h,
          ),
        ),
        onChanged: (value) {
          setState(() {});
        },
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Categories',
          style: TextStyleHelper.instance.title18RegularSFUIText.copyWith(
            fontWeight: FontWeight.w700,
            color: Color(0xFF2E6AFE),
          ),
        ),
        SizedBox(height: 12.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.map((category) {
              final isSelected = _selectedCategory == category;
              return Padding(
                padding: EdgeInsets.only(right: 8.h),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: isSelected ? Color(0xFF2E6AFE) : appTheme.whiteCustom,
                      borderRadius: BorderRadius.circular(20.h),
                      border: Border.all(
                        color: isSelected ? Color(0xFF2E6AFE) : appTheme.blue_gray_300.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      category,
                      style: TextStyleHelper.instance.body12BoldAlmarai.copyWith(
                        color: isSelected ? appTheme.whiteCustom : appTheme.black_900,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFAQSection() {
    final filteredFAQs = _faqItems.where((faq) {
      final matchesCategory = _selectedCategory == 'All' || faq['category'] == _selectedCategory;
      final matchesSearch = _searchController.text.isEmpty || 
          faq['question'].toLowerCase().contains(_searchController.text.toLowerCase()) ||
          faq['answer'].toLowerCase().contains(_searchController.text.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Frequently Asked Questions',
          style: TextStyleHelper.instance.title18RegularSFUIText.copyWith(
            fontWeight: FontWeight.w700,
            color: Color(0xFF2E6AFE),
          ),
        ),
        SizedBox(height: 16.h),
        ...filteredFAQs.map((faq) => _buildFAQItem(faq)).toList(),
      ],
    );
  }

  Widget _buildFAQItem(Map<String, dynamic> faq) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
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
      child: ExpansionTile(
        title: Text(
          faq['question'],
          style: TextStyleHelper.instance.title16BoldAlmarai,
        ),
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.h, 0, 16.h, 16.h),
            child: Text(
              faq['answer'],
              style: TextStyleHelper.instance.body14RegularActor.copyWith(
                color: appTheme.blue_gray_300,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contact Support',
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
              _buildContactTile(
                'Email Support',
                'support@churchapp.com',
                Icons.email_outlined,
                () => _contactEmail(),
              ),
              Divider(height: 1),
              _buildContactTile(
                'Phone Support',
                '+1 (555) 123-4567',
                Icons.phone_outlined,
                () => _contactPhone(),
              ),
              Divider(height: 1),
              _buildContactTile(
                'Live Chat',
                'Available 9 AM - 5 PM',
                Icons.chat_outlined,
                () => _openLiveChat(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactTile(String title, String subtitle, IconData icon, VoidCallback onTap) {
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

  Widget _buildFeedbackSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Send Feedback',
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
          child: Padding(
            padding: EdgeInsets.all(16.h),
            child: Column(
              children: [
                TextField(
                  controller: _feedbackController,
                  decoration: InputDecoration(
                    hintText: 'Share your feedback or suggestions...',
                    hintStyle: TextStyleHelper.instance.body14RegularActor.copyWith(
                      color: appTheme.blue_gray_300,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.h),
                      borderSide: BorderSide(color: appTheme.blue_gray_300.withOpacity(0.3)),
                    ),
                  ),
                  maxLines: 4,
                ),
                SizedBox(height: 16.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _sendFeedback,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF2E6AFE),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.h),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                    child: Text(
                      'Send Feedback',
                      style: TextStyleHelper.instance.body12BoldAlmarai.copyWith(
                        fontSize: 14.fSize,
                        color: appTheme.whiteCustom,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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

  void _contactEmail() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening email client...'),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
  }

  void _contactPhone() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening phone dialer...'),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
  }

  void _openLiveChat() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening live chat...'),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
  }

  void _sendFeedback() {
    if (_feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter your feedback'),
          backgroundColor: Color(0xFFFF4842),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Feedback sent successfully! Thank you.'),
        backgroundColor: Color(0xFF2E6AFE),
      ),
    );
    _feedbackController.clear();
  }
}

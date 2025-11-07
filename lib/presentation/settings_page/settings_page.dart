import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../core/utils/theme_controller.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import '../../core/utils/time_settings_store.dart';

class SettingsPage extends StatefulWidget {
  @override
  _SettingsPageState createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _autoSyncEnabled = true;
  String _selectedLanguage = 'English';
  String _selectedTheme = 'Light';
  String _selectedCountry = 'Device time';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
      username: ProfileService.instance.userEmail,
        statusText: 'Settings',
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: TextStyleHelper.instance.headline32BoldAlmarai,
              ),
              SizedBox(height: 24.h),
              _buildSettingsSection('General', [
                _buildSettingsTile(
                  icon: Icons.language,
                  title: 'Language',
                  subtitle: _selectedLanguage,
                  onTap: () => _showLanguageDialog(),
                ),
                _buildSettingsTile(
                  icon: Icons.palette,
                  title: 'Theme',
                  subtitle: _getThemeDisplayName(),
                  onTap: () => _showThemeDialog(),
                ),
                _buildSettingsTile(
                  icon: Icons.access_time,
                  title: 'Date & Time',
                  subtitle: _selectedCountry,
                  onTap: () => _showDateTimeDialog(),
                ),
                _buildSettingsTile(
                  icon: Icons.sync,
                  title: 'Auto Sync',
                  subtitle: 'Automatically sync data',
                  trailing: Switch(
                    value: _autoSyncEnabled,
                    onChanged: (value) {
                      setState(() {
                        _autoSyncEnabled = value;
                      });
                    },
                    activeColor: const Color(0xFF2E6AFE),
                  ),
                ),
              ]),
              SizedBox(height: 24.h),
              _buildSettingsSection('Notifications', [
                _buildSettingsTile(
                  icon: Icons.notifications,
                  title: 'Push Notifications',
                  subtitle: 'Receive notifications',
                  trailing: Switch(
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() {
                        _notificationsEnabled = value;
                      });
                    },
                    activeColor: const Color(0xFF2E6AFE),
                  ),
                ),
              ]),
              SizedBox(height: 24.h),
              _buildSettingsSection('Privacy & Security', [
                _buildSettingsTile(
                  icon: Icons.privacy_tip,
                  title: 'Privacy Policy',
                  subtitle: 'View our privacy policy',
                  onTap: () => _showPrivacyPolicy(),
                ),
                _buildSettingsTile(
                  icon: Icons.security,
                  title: 'Security Settings',
                  subtitle: 'Manage your security',
                  onTap: () => _showSecuritySettings(),
                ),
                _buildSettingsTile(
                  icon: Icons.data_usage,
                  title: 'Data Usage',
                  subtitle: 'Manage your data',
                  onTap: () => _showDataUsage(),
                ),
              ]),
              SizedBox(height: 24.h),
              _buildSettingsSection('Support', [
                _buildSettingsTile(
                  icon: Icons.help,
                  title: 'Help Center',
                  subtitle: 'Get help and support',
                  onTap: () => _showHelpCenter(),
                ),
                _buildSettingsTile(
                  icon: Icons.feedback,
                  title: 'Send Feedback',
                  subtitle: 'Share your feedback',
                  onTap: () => _showFeedbackDialog(),
                ),
                _buildSettingsTile(
                  icon: Icons.info,
                  title: 'About',
                  subtitle: 'App version 1.0.0',
                  onTap: () => _showAboutDialog(),
                ),
              ]),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyleHelper.instance.title18RegularSFUIText.copyWith(
            color: const Color(0xFF2E6AFE),
            fontWeight: FontWeight.w600,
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

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 8.h),
      leading: Container(
        width: 40.h,
        height: 40.h,
        decoration: BoxDecoration(
          color: const Color(0xFF2E6AFE).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8.h),
        ),
        child: Icon(
          icon,
          color: const Color(0xFF2E6AFE),
          size: 20.h,
        ),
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
      trailing: trailing ?? Icon(
        Icons.arrow_forward_ios,
        size: 16.h,
        color: appTheme.blue_gray_300,
      ),
      onTap: onTap,
    );
  }

  void _showLanguageDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['English', 'Spanish', 'French', 'German']
              .map((language) => ListTile(
                    title: Text(language),
                    trailing: _selectedLanguage == language
                        ? Icon(Icons.check, color: const Color(0xFF2E6AFE))
                        : null,
                    onTap: () {
                      setState(() {
                        _selectedLanguage = language;
                      });
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  String _getThemeDisplayName() {
    switch (ThemeController.instance.mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Light'),
              trailing: ThemeController.instance.mode == ThemeMode.light
                  ? Icon(Icons.check, color: const Color(0xFF2E6AFE))
                  : null,
              onTap: () async {
                await ThemeController.instance.setMode(ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Dark'),
              trailing: ThemeController.instance.mode == ThemeMode.dark
                  ? Icon(Icons.check, color: const Color(0xFF2E6AFE))
                  : null,
              onTap: () async {
                await ThemeController.instance.setMode(ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('System'),
              trailing: ThemeController.instance.mode == ThemeMode.system
                  ? Icon(Icons.check, color: const Color(0xFF2E6AFE))
                  : null,
              onTap: () async {
                await ThemeController.instance.setMode(ThemeMode.system);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDateTimeDialog() async {
    final store = TimeSettingsStore.instance;
    final now = store.now();
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Date & Time Settings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.public),
                title: const Text('Country / Timezone'),
                subtitle: Text(_selectedCountry),
                onTap: () async {
                  final sel = await _pickCountry(context);
                  if (sel != null) {
                    setState(() => _selectedCountry = sel.label);
                    await store.setCountryAndOffset(label: sel.label, offsetMinutes: sel.offsetMinutes);
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Date'),
                subtitle: Text('${now.day}/${now.month}/${now.year}'),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) await store.setDate(picked);
                  setState(() {});
                },
              ),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Time'),
                subtitle: Text(TimeSettingsStore.instance.formattedTimeRange()),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(hour: now.hour, minute: now.minute),
                  );
                  if (picked != null) await store.setTime(picked);
                  setState(() {});
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ],
        ),
      ),
    );
    setState(() {});
  }

  Future<_TzChoice?> _pickCountry(BuildContext context) async {
    final choices = <_TzChoice>[
      _TzChoice('Device time', 0),
      _TzChoice('United Kingdom (UTC+0)', 0),
      _TzChoice('South Africa (UTC+2)', 120),
      _TzChoice('India (UTC+5:30)', 330),
      _TzChoice('United States EST (UTC-5)', -300),
      _TzChoice('United States PST (UTC-8)', -480),
    ];
    return showDialog<_TzChoice>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Select Country / Timezone'),
        children: choices
            .map((c) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(context, c),
                  child: Text(c.label),
                ))
            .toList(),
      ),
    );
  }

  void _showPrivacyPolicy() {
    NavigatorService.pushNamed(AppRoutes.helpSupportPage);
  }

  void _showSecuritySettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Security Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Change Password'),
              subtitle: const Text('Update your account password'),
              onTap: () {
                Navigator.pop(context);
                _showChangePasswordDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.fingerprint),
              title: const Text('Biometric Authentication'),
              subtitle: const Text('Use fingerprint or face ID'),
              trailing: Switch(
                value: false, // This would be stored in preferences
                onChanged: (value) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Biometric authentication ${value ? 'enabled' : 'disabled'}')),
                  );
                },
                activeColor: const Color(0xFF2E6AFE),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.device_hub),
              title: const Text('Active Sessions'),
              subtitle: const Text('Manage your active sessions'),
              onTap: () {
                Navigator.pop(context);
                _showActiveSessionsDialog();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showDataUsage() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Data Usage'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('Storage Used'),
              subtitle: const Text('15.2 MB'),
              trailing: const Icon(Icons.info_outline),
            ),
            ListTile(
              leading: const Icon(Icons.cloud_download),
              title: const Text('Data Sync'),
              subtitle: const Text('Manage data synchronization'),
              trailing: Switch(
                value: _autoSyncEnabled,
                onChanged: (value) {
                  setState(() {
                    _autoSyncEnabled = value;
                  });
                },
                activeColor: const Color(0xFF2E6AFE),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.delete_forever),
              title: const Text('Clear Cache'),
              subtitle: const Text('Free up storage space'),
              onTap: () {
                Navigator.pop(context);
                _showClearCacheDialog();
              },
            ),
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Export Data'),
              subtitle: const Text('Download your data'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data export started...')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPasswordController,
              decoration: const InputDecoration(labelText: 'Old Password'),
              obscureText: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: newPasswordController,
              decoration: const InputDecoration(labelText: 'New Password'),
              obscureText: true,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: confirmPasswordController,
              decoration: const InputDecoration(labelText: 'Confirm New Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (newPasswordController.text == confirmPasswordController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password changed successfully!')),
                );
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Passwords do not match!')),
                );
              }
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  void _showActiveSessionsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Active Sessions'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('Current Device'),
              subtitle: const Text('Active now'),
              trailing: const Chip(label: Text('This device')),
            ),
            ListTile(
              leading: const Icon(Icons.computer),
              title: const Text('Desktop - Chrome'),
              subtitle: const Text('Last active 2 hours ago'),
              trailing: IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Session terminated')),
                  );
                },
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout All Sessions'),
                  content: const Text('Are you sure you want to logout from all devices?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('All sessions terminated')),
                        );
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('Logout All'),
                    ),
                  ],
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout All'),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('Are you sure you want to clear all cached data? This will free up storage space but may slow down the app temporarily.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared successfully!')),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E6AFE)),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showHelpCenter() {
    NavigatorService.pushNamed(AppRoutes.helpSupportPage);
  }

  void _showFeedbackDialog() {
    final feedbackController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: TextField(
          controller: feedbackController,
          decoration: const InputDecoration(
            hintText: 'Enter your feedback...',
            border: OutlineInputBorder(),
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Feedback sent successfully!')),
              );
              Navigator.pop(context);
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'Church App',
      applicationVersion: '1.0.0',
      applicationIcon: Icon(
        Icons.church,
        size: 48.h,
        color: const Color(0xFF2E6AFE),
      ),
      children: [
        const Text('A comprehensive church management application.'),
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
      selectedIndex: 3, // Settings tab is selected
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

class _TzChoice {
  _TzChoice(this.label, this.offsetMinutes);
  final String label;
  final int offsetMinutes;
}
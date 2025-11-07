import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart' show Contact;
import '../../core/app_export.dart';
import '../../core/services/profile_service.dart';
import '../../core/services/contact_service.dart';
import '../../widgets/custom_profile_app_bar.dart';
import '../../widgets/custom_bottom_navigation_bar.dart';
import '../../core/utils/group_store.dart';

class ChatPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomProfileAppBar(
        profileImagePath: ImageConstant.imgEllipse1,
        username: ProfileService.instance.userEmail,
        statusText: 'Chat',
        actionIconPath: ImageConstant.imgMoreHoriz,
        onActionTap: () {
          NavigatorService.pushNamed(AppRoutes.profilePage);
        },
        backgroundColor: appTheme.whiteCustom,
      ),
      backgroundColor: appTheme.white_A700,
      body: ValueListenableBuilder<int>(
        valueListenable: GroupStore.instance.notifier,
        builder: (context, _, __) {
          final groups = GroupStore.instance.groups;
          return Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Groups',
                      style: TextStyleHelper.instance.headline32BoldAlmarai,
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showCreateGroup(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Create'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E6AFE),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                ElevatedButton(
                  onPressed: () => _showJoinDialog(context),
                  child: const Text('Join with Code'),
                ),
                SizedBox(height: 16.h),
                Expanded(
                  child: groups.isEmpty
                      ? Center(
                          child: Text(
                            'No groups yet. Create or join one.',
                            style: TextStyleHelper.instance.body14RegularActor
                                .copyWith(color: appTheme.blue_gray_300),
                          ),
                        )
                      : ListView.separated(
                          itemCount: groups.length,
                          separatorBuilder: (context, index) => SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            final g = groups[index];
                            return _groupTile(context, g);
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _groupTile(BuildContext context, Group g) {
    final currentUser = ProfileService.instance.userEmail;
    final isAdmin = g.admin == currentUser;
    
    return GestureDetector(
      onTap: () {
        NavigatorService.pushNamed('/group_chat/${g.code}');
      },
      onLongPress: () {
        // Show delete/leave options on long press
        _showGroupOptions(context, g, isAdmin);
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
            Container(
              width: 40.h,
              height: 40.h,
              decoration: BoxDecoration(
                color: const Color(0xFF2E6AFE).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8.h),
              ),
              child: Icon(Icons.group, color: const Color(0xFF2E6AFE), size: 20.h),
            ),
            SizedBox(width: 12.h),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          g.name,
                          style: TextStyleHelper.instance.title16BoldAlmarai,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.h, vertical: 2.h),
                        decoration: BoxDecoration(
                          color: g.isPrivate ? const Color(0xFFFF6B6B) : const Color(0xFF00C48C),
                          borderRadius: BorderRadius.circular(10.h),
                        ),
                        child: Text(
                          g.isPrivate ? 'Private' : 'Public',
                          style: TextStyleHelper.instance.label10MediumAlimamaFangYuanTiVF
                              .copyWith(color: Colors.white, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Code: ${g.code} • Members: ${g.members.length}',
                    style: TextStyleHelper.instance.body12RegularActor
                        .copyWith(color: appTheme.blue_gray_300),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                if (value == 'delete' && isAdmin) {
                  _confirmDeleteGroup(context, g);
                } else if (value == 'leave' && !isAdmin) {
                  _confirmLeaveGroup(context, g);
                }
              },
              itemBuilder: (context) => [
                if (isAdmin)
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete Group', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  )
                else
                  const PopupMenuItem(
                    value: 'leave',
                    child: Row(
                      children: [
                        Icon(Icons.exit_to_app, color: Colors.orange),
                        SizedBox(width: 8),
                        Text('Leave Group', style: TextStyle(color: Colors.orange)),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateGroup(BuildContext context) async {
    final nameController = TextEditingController();
    bool isPrivate = true;
    List<Contact> selectedContacts = [];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create Group'),
          content: SizedBox(
            width: double.maxFinite,
            height: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Group name'),
                ),
                SwitchListTile(
                  value: isPrivate,
                  onChanged: (v) => setState(() => isPrivate = v),
                  title: const Text('Private group'),
                  subtitle: const Text('If off, group is public'),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Add Members',
                      style: TextStyleHelper.instance.title16BoldAlmarai,
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final contacts = await ContactService.instance.showContactPicker(
                          context,
                          title: 'Select Members',
                          multiSelect: true,
                        );
                        if (contacts != null) {
                          setState(() {
                            selectedContacts = contacts;
                          });
                        }
                      },
                      icon: const Icon(Icons.contacts),
                      label: const Text('Add Contacts'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E6AFE),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (selectedContacts.isNotEmpty)
                  Expanded(
                    child: ListView.builder(
                      itemCount: selectedContacts.length,
                      itemBuilder: (context, index) {
                        final contact = selectedContacts[index];
                        return ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text(ContactService.instance.getContactDisplayName(contact)),
                          subtitle: Text(ContactService.instance.getContactPhoneNumber(contact) ?? 'No phone'),
                          trailing: IconButton(
                            icon: const Icon(Icons.remove_circle),
                            onPressed: () {
                              setState(() {
                                selectedContacts.removeAt(index);
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E6AFE)),
              onPressed: () {
                final name = nameController.text.trim();
                if (name.isEmpty) return;
                
                // Create group with current user as admin
                final currentUser = ProfileService.instance.userHandle;
                final group = GroupStore.instance.createGroup(
                  name: name,
                  isPrivate: isPrivate,
                  admin: currentUser,
                );
                
                // Add selected contacts as members (simulate adding them)
                for (final contact in selectedContacts) {
                  final phoneNumber = ContactService.instance.getContactPhoneNumber(contact);
                  if (phoneNumber != null) {
                    // In a real app, you would send invitations to these contacts
                    // For now, we'll just add them to the group
                    GroupStore.instance.addMember(code: group.code, user: phoneNumber);
                  }
                }
                
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Group created with ${selectedContacts.length} members. Join code: ${group.code}'),
                  ),
                );
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _showJoinDialog(BuildContext context) {
    final codeController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Join Group'),
        content: TextField(
          controller: codeController,
          decoration: const InputDecoration(labelText: 'Enter code'),
          textCapitalization: TextCapitalization.characters,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final code = codeController.text.trim().toUpperCase();
              final currentUser = ProfileService.instance.userHandle;
              final group = GroupStore.instance.joinByCode(code: code, user: currentUser);
              Navigator.pop(context);
              if (group == null) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Invalid code')));
              } else {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text('Joined ${group.name}')));
              }
            },
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteGroup(BuildContext context, Group g) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Group'),
        content: Text('Are you sure you want to delete "${g.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              final success = GroupStore.instance.deleteGroup(
                code: g.code,
                requester: ProfileService.instance.userEmail,
              );
              Navigator.pop(context);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('"${g.name}" deleted successfully')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to delete group')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _confirmLeaveGroup(BuildContext context, Group g) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Group'),
        content: Text('Are you sure you want to leave "${g.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () {
              final success = GroupStore.instance.leaveGroup(
                code: g.code,
                user: ProfileService.instance.userEmail,
              );
              Navigator.pop(context);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Left "${g.name}" successfully')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to leave group')),
                );
              }
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }

  void _showGroupOptions(BuildContext context, Group g, bool isAdmin) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isAdmin)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Delete Group', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDeleteGroup(context, g);
                },
              )
            else
              ListTile(
                leading: const Icon(Icons.exit_to_app, color: Colors.orange),
                title: const Text('Leave Group', style: TextStyle(color: Colors.orange)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmLeaveGroup(context, g);
                },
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
      selectedIndex: 2, // Chat tab is selected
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
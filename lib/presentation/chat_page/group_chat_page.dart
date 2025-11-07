import 'package:flutter/material.dart';
import '../../core/app_export.dart';
import '../../core/utils/group_store.dart';
import '../../core/utils/file_store.dart';
import '../../core/services/contact_service.dart';
import '../../core/services/profile_service.dart';

class GroupChatPage extends StatelessWidget {
  const GroupChatPage({super.key, required this.code});
  final String code;

  @override
  Widget build(BuildContext context) {
    final store = GroupStore.instance;
    final group = store.byCode(code);
    if (group == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Group not found')),
        body: const Center(child: Text('Invalid code')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.black),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(group.name, style: const TextStyle(color: Colors.black)),
          Text('Code: ${group.code} • ${group.members.length} members',
              style: const TextStyle(color: Colors.black54, fontSize: 12)),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt),
            onPressed: () => _addFromContacts(context, group),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showMembers(context, group),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'delete' && group.admin == ProfileService.instance.userEmail) {
                _confirmDeleteGroup(context, group);
              } else if (value == 'leave' && group.admin != ProfileService.instance.userEmail) {
                _confirmLeaveGroup(context, group);
              }
            },
            itemBuilder: (context) => [
              if (group.admin == ProfileService.instance.userEmail)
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
      body: ValueListenableBuilder<int>(
        valueListenable: store.notifier,
        builder: (context, _, __) {
          final current = store.byCode(code)!;
          final msgs = current.messages.reversed.toList();
          return Column(children: [
            Expanded(
              child: ListView.separated(
                reverse: true,
                padding: EdgeInsets.all(12.h),
                itemCount: msgs.length,
                separatorBuilder: (_, __) => SizedBox(height: 8.h),
                itemBuilder: (context, i) => _messageTile(msgs[i]),
              ),
            ),
            _composer(context),
          ]);
        },
      ),
    );
  }

  Widget _messageTile(GroupMessage m) {
    final isMedia = m.mediaPath != null;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.all(12.h),
        decoration: BoxDecoration(
          color: isMedia ? const Color(0xFF2E6AFE).withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(8.h),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 4.h, offset: Offset(0,2.h)),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m.sender, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          SizedBox(height: 4.h),
          if (m.text != null) Text(m.text!),
          if (isMedia) Text('Attachment: ${m.mediaType}', style: const TextStyle(color: Colors.black54)),
        ]),
      ),
    );
  }

  Widget _composer(BuildContext context) {
    final controller = TextEditingController();
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.h, vertical: 6.h),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.black12))),
        child: Row(children: [
          IconButton(
            icon: const Icon(Icons.attach_file),
            onPressed: () => FileStore.instance.pickAndAdd(context, allowed: FileTypeGroup.any).then((_) {
              final last = FileStore.instance.recentFiles().firstOrNull;
              if (last != null) {
                GroupStore.instance.addMediaMessage(
                  code: code,
                  sender: ProfileService.instance.userEmail,
                  path: last.path,
                  mediaType: last.typeLabel,
                );
              }
            }),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'Message', border: InputBorder.none),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Color(0xFF2E6AFE)),
            onPressed: () {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              GroupStore.instance.addTextMessage(code: code, sender: ProfileService.instance.userEmail, text: text);
              controller.clear();
            },
          ),
        ]),
      ),
    );
  }

  void _showMembers(BuildContext context, Group g) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.all(16.h),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('${g.members.length} members', style: TextStyleHelper.instance.title18RegularSFUIText),
          SizedBox(height: 12.h),
          ...g.members.map((m) => ListTile(
                leading: const Icon(Icons.person),
                title: Text('$m ${m == g.admin ? '(admin)' : '(member)'}'),
                trailing: g.admin == ProfileService.instance.userEmail && m != g.admin
                    ? IconButton(
                        icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                        onPressed: () {
                          GroupStore.instance.removeMember(code: g.code, requester: ProfileService.instance.userEmail, target: m);
                          Navigator.pop(context);
                          _showMembers(context, GroupStore.instance.byCode(g.code)!);
                        },
                      )
                    : null,
              )),
          SizedBox(height: 12.h),
          SelectableText('Group code: ${g.code}', style: TextStyleHelper.instance.body12RegularActor.copyWith(color: appTheme.blue_gray_300)),
        ]),
      ),
    );
  }

  void _addFromContacts(BuildContext context, Group g) async {
    // Use ContactService to pick contacts
    final contacts = await ContactService.instance.showContactPicker(
      context,
      title: 'Add Members',
      multiSelect: true,
    );
    
    if (contacts == null || contacts.isEmpty) return;
    
    if (g.admin == ProfileService.instance.userEmail) {
      for (final contact in contacts) {
        final phoneNumber = ContactService.instance.getContactPhoneNumber(contact);
        if (phoneNumber != null) {
          GroupStore.instance.addMember(code: g.code, user: phoneNumber);
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added ${contacts.length} member(s)')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only admin can add members')),
      );
    }
  }

  void _confirmDeleteGroup(BuildContext context, Group g) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Group'),
        content: Text('Are you sure you want to delete "${g.name}"? This action cannot be undone and all messages will be lost.'),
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
              Navigator.pop(context); // Close dialog
              if (success) {
                Navigator.pop(context); // Exit group chat page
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
        content: Text('Are you sure you want to leave "${g.name}"? You will need the group code to rejoin.'),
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
              Navigator.pop(context); // Close dialog
              if (success) {
                Navigator.pop(context); // Exit group chat page
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Left "${g.name}" successfully')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to leave group. Admins cannot leave, they must delete the group.')),
                );
              }
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }
}

extension<E> on List<E> {
  E? get firstOrNull => isEmpty ? null : this[0];
}


